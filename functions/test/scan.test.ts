import { test, beforeEach, describe } from 'node:test';
import assert from 'node:assert/strict';
import { Timestamp } from 'firebase-admin/firestore';
import * as scan from '../src/handlers/scan';
import { makeQrToken } from '../src/lib/qr';
import { Env, SECRET, TOWER, bill, clearAll, code, db, makeEnv, nearTower, qrFor, seedRestaurant, seedUser, start, ts } from './helpers';

let env: Env;
beforeEach(async () => {
  await clearAll();
  env = makeEnv();
  await seedUser('u1');
  await seedRestaurant('r1');
});

const elig = (over: Record<string, unknown> = {}, uid = 'u1', rid = 'r1') =>
  scan.checkScanEligibility(env.deps, uid, { rid, ...nearTower, ...over } as any) as Promise<any>;

describe('eligibility (blueprint 3.1)', () => {
  test('T1 good position on a discount day', async () => {
    const r = await elig();
    assert.equal(r.ok, true);
    assert.equal(r.percent, 20);
    assert.deepEqual(r.discountDays, [3, 5]);
    assert.equal(r.minPurchase, 1000);
  });
  test('T2 wrong day: refused, names both days', async () => {
    await seedRestaurant('r1', { discountDays: [1, 4] });
    const r = await elig();
    assert.equal(r.ok, false);
    assert.equal(r.code, 'WRONG_DAY');
    assert.deepEqual(r.days, [1, 4]);
    assert.equal(r.name, 'Tower Diner');
  });
  test('T3 wrong day with a valid coupon: eligible as coupon', async () => {
    await seedRestaurant('r1', { discountDays: [1, 4] });
    await db.doc('coupons/c1').set({ uid: 'u1', rid: 'r1', status: 'available', percent: 25, expiresAt: ts(new Date(env.clock.t.getTime() + 86400000)) });
    const r = await elig({ couponId: 'c1' });
    assert.equal(r.ok, true);
    assert.equal(r.kind, 'coupon');
    assert.equal(r.percent, 25);
  });
  test('coupon: wrong owner, other restaurant, used or expired are refused', async () => {
    const future = ts(new Date(env.clock.t.getTime() + 86400000)), past = ts(new Date(env.clock.t.getTime() - 1000));
    await db.doc('coupons/other').set({ uid: 'u2', rid: 'r1', status: 'available', percent: 25, expiresAt: future });
    await db.doc('coupons/elsewhere').set({ uid: 'u1', rid: 'r9', status: 'available', percent: 25, expiresAt: future });
    await db.doc('coupons/used').set({ uid: 'u1', rid: 'r1', status: 'used', percent: 25, expiresAt: future });
    await db.doc('coupons/old').set({ uid: 'u1', rid: 'r1', status: 'available', percent: 25, expiresAt: past });
    for (const id of ['other', 'elsewhere', 'used', 'old', 'missing']) assert.equal((await elig({ couponId: id })).code, 'COUPON_INVALID', id);
  });
  test('T4 300 m away is TOO_FAR', async () => {
    const r = await elig({ lat: TOWER.lat + 300 / 111_320 });
    assert.equal(r.code, 'TOO_FAR');
    assert.ok(r.distance >= 299 && r.distance <= 301);
  });
  test('per-restaurant radius is honoured (50-150 m)', async () => {
    await seedRestaurant('r1', { radiusM: 150 });
    assert.equal((await elig({ lat: TOWER.lat + 120 / 111_320 })).ok, true);
    await seedRestaurant('r1', { radiusM: 20 }); // clamped up to 50
    assert.equal((await elig({ lat: TOWER.lat + 40 / 111_320 })).ok, true);
    assert.equal((await elig({ lat: TOWER.lat + 60 / 111_320 })).code, 'TOO_FAR');
  });
  test('T5 mock location', async () => assert.equal((await elig({ mocked: true })).code, 'MOCK_LOCATION'));
  test('weak GPS and stale fix', async () => {
    assert.equal((await elig({ accuracy: 80 })).code, 'WEAK_GPS');
    assert.equal((await elig({ fixAt: env.clock.t.getTime() - 61_000 })).code, 'WEAK_GPS');
    assert.equal((await elig({ fixAt: env.clock.t.getTime() - 30_000 })).ok, true);
  });
  test('garbage coordinates are rejected', async () => {
    assert.equal((await code(scan.checkScanEligibility(env.deps, 'u1', { rid: 'r1', lat: 'x', lng: 1, accuracy: 5, deviceId: 'dev1' } as any))).code, 'INVALID_ARGUMENT');
  });
  test('restaurant paused, pending or suspended reads as closed', async () => {
    for (const status of ['paused', 'pending', 'suspended']) {
      await seedRestaurant('r1', { status });
      assert.equal((await elig()).code, 'CLOSED', status);
    }
  });
  test('opening hours, including past midnight', async () => {
    await seedRestaurant('r1', { hours: { '3': [{ open: '13:00', close: '22:00' }] } }); // Wed, now 12:00
    assert.equal((await elig()).code, 'CLOSED');
    await seedRestaurant('r1', { hours: { '3': [{ open: '11:00', close: '22:00' }] } });
    assert.equal((await elig()).ok, true);
    await seedRestaurant('r1', { hours: { '3': [{ open: '18:00', close: '02:00' }] } });
    assert.equal((await elig()).code, 'CLOSED');
    env.clock.set('2026-12-02T16:00:00Z'); // Thu 01:00 JST, still Wednesday night's range
    await seedRestaurant('r1', { discountDays: [4], hours: { '3': [{ open: '18:00', close: '02:00' }] } });
    assert.equal((await elig()).ok, true);
  });
  test('suspended account', async () => {
    await seedUser('u1', { suspendedUntil: ts(new Date(env.clock.t.getTime() + 86400000)) });
    assert.equal((await elig()).code, 'SUSPENDED');
    await seedUser('u1', { suspendedUntil: ts(new Date(env.clock.t.getTime() - 1000)) });
    assert.equal((await elig()).ok, true);
  });
  test('T14 only paying users can scan: unpaid users are sent to the paywall', async () => {
    await seedUser('u1', { subscription: { status: 'none' }, freeViews: 0 });
    assert.equal((await elig()).code, 'SUBSCRIPTION_REQUIRED');
    assert.equal((await code(start(env))).code, 'SUBSCRIPTION_REQUIRED');
    await seedUser('u1', { subscription: { status: 'expired' }, freeViews: 9 });
    assert.equal((await elig()).code, 'SUBSCRIPTION_REQUIRED');
    for (const status of ['active', 'grace']) {
      await seedUser('u1', { subscription: { status }, freeViews: 9 });
      assert.equal((await elig()).ok, true, status);
    }
    assert.equal((await db.collection('visits').get()).size, 0);
  });
  test('config scanNeedsSubscription=false lets the free views scan (old behaviour)', async () => {
    await db.doc('config/app').set({ scanNeedsSubscription: false });
    await seedUser('u1', { subscription: { status: 'none' }, freeViews: 5 });
    assert.equal((await elig()).ok, true);
    await seedUser('u1', { subscription: { status: 'none' }, freeViews: 6 });
    assert.equal((await elig()).code, 'SUBSCRIPTION_REQUIRED');
  });
  test('an unpaid user without a phone is sent to the paywall first, not asked for a phone', async () => {
    await seedUser('u1', { subscription: { status: 'none' }, phone: '' });
    assert.equal((await elig()).code, 'SUBSCRIPTION_REQUIRED');
  });
  test('F16 owner cannot scan their own restaurant', async () => {
    await seedUser('owner1');
    assert.equal((await elig({}, 'owner1')).code, 'SELF_SCAN');
  });
  test('a profile without a verified phone cannot scan (PHONE_REQUIRED), even when subscribed', async () => {
    await seedUser('u1', { phone: '' });
    assert.equal((await elig()).code, 'PHONE_REQUIRED');
    assert.equal((await code(start(env))).code, 'PHONE_REQUIRED');
    assert.equal((await db.collection('visits').get()).size, 0);
  });
  test('unknown user and unknown restaurant', async () => {
    assert.equal((await elig({}, 'ghost')).code, 'NOT_REGISTERED');
    assert.equal((await elig({}, 'u1', 'nope')).code, 'NOT_FOUND');
  });
});

describe('startVisit', () => {
  test('T1 creates a started visit that expires in 15 minutes', async () => {
    const r = await start(env);
    assert.equal(r.percent, 20);
    assert.equal(r.expiresAt, env.clock.t.getTime() + 15 * 60_000);
    const v = (await db.doc(`visits/${r.visitId}`).get()).data()!;
    assert.equal(v.status, 'started');
    assert.equal(v.uid, 'u1');
    assert.equal(v.restaurantName, 'Tower Diner');
    assert.equal(v.lat, 35.6586); // rounded to 4 decimals
  });
  test('stores the location rounded to 4 decimals only', async () => {
    const r = await scan.startVisit(env.deps, 'u1', { rid: 'r1', lat: 35.658612345, lng: 139.745412345, accuracy: 9.6, qrToken: qrFor(env), deviceId: 'dev1' });
    const v = (await db.doc(`visits/${r.visitId}`).get()).data()!;
    assert.equal(v.lat, 35.6586);
    assert.equal(v.lng, 139.7454);
  });
  test('the QR is permanent: a printed code works on any day, at any time', async () => {
    const token = qrFor(env);
    env.clock.advance(30 * 86_400_000);
    await seedRestaurant('r1', { discountDays: [0, 1, 2, 3, 4, 5, 6] });
    const r = await scan.startVisit(env.deps, 'u1', { rid: 'r1', ...nearTower, qrToken: token } as any);
    assert.ok(r.visitId);
  });
  test('a replaced QR: the old printout is refused as out of date, the new one works', async () => {
    const old = qrFor(env);
    await db.doc('restaurants/r1').update({ qrVersion: 2 });
    const c = await code(scan.startVisit(env.deps, 'u1', { rid: 'r1', ...nearTower, qrToken: old } as any));
    assert.equal(c.code, 'QR_EXPIRED');
    assert.equal((await db.collection('visits').get()).size, 0);
    const fresh = makeQrToken(SECRET, 'r1', 2);
    assert.ok((await scan.startVisit(env.deps, 'u1', { rid: 'r1', ...nearTower, qrToken: fresh } as any)).visitId);
  });
  test('a photographed QR is useless away from the restaurant (location is the real check)', async () => {
    const c = await code(scan.startVisit(env.deps, 'u1', { rid: 'r1', lat: TOWER.lat + 0.01, lng: TOWER.lng, accuracy: 5, deviceId: 'dev1', qrToken: qrFor(env) } as any));
    assert.equal(c.code, 'TOO_FAR');
    assert.equal((await db.collection('visits').get()).size, 0);
  });
  test('QR from another restaurant or forged is QR_INVALID', async () => {
    await seedRestaurant('r2');
    const other = makeQrToken(SECRET, 'r2', 1);
    assert.equal((await code(scan.startVisit(env.deps, 'u1', { rid: 'r1', ...nearTower, qrToken: other, deviceId: 'dev1' }))).code, 'QR_INVALID');
    assert.equal((await code(scan.startVisit(env.deps, 'u1', { rid: 'r1', ...nearTower, qrToken: 'forged.token', deviceId: 'dev1' }))).code, 'QR_INVALID');
  });
  test('rule failures come back as stable codes (wrong day)', async () => {
    await seedRestaurant('r1', { discountDays: [1] });
    const c = await code(start(env));
    assert.equal(c.code, 'WRONG_DAY');
    assert.deepEqual(c.details.days, [1]);
  });
  test('T22 retrying after a lost connection returns the same visit (no duplicate)', async () => {
    const a = await start(env), b = await start(env);
    assert.equal(a.visitId, b.visitId);
    assert.equal((await db.collection('visits').get()).size, 1);
  });
  test('F3 one open visit at a time across restaurants', async () => {
    await seedRestaurant('r2');
    await start(env, 'u1', 'r1');
    assert.equal((await code(start(env, 'u1', 'r2'))).code, 'VISIT_OPEN');
  });
  test('an expired started visit frees the user', async () => {
    await seedRestaurant('r2');
    await start(env, 'u1', 'r1');
    env.clock.advance(16 * 60_000);
    assert.ok((await start(env, 'u1', 'r2')).visitId);
  });
  test('T8 / F1 second visit at the same restaurant the same day', async () => {
    const a = await start(env);
    await bill(env, a.visitId, 2000);
    assert.equal((await code(start(env))).code, 'ALREADY_USED_TODAY');
  });
  test('F1 resets the next day (JST)', async () => {
    const a = await start(env);
    await bill(env, a.visitId, 2000);
    await seedRestaurant('r1', { discountDays: [3, 4] });
    env.clock.set('2026-12-03T03:00:00Z'); // Thursday noon JST
    assert.ok((await start(env)).visitId);
  });
  test('F2 at most 3 visits per day across restaurants', async () => {
    for (let n = 0; n < 3; n++) {
      await db.collection('visits').add({ uid: 'u1', rid: `x${n}`, status: 'approved', createdAt: ts(new Date(env.clock.t.getTime() - 3_600_000 * (n + 1))), lat: TOWER.lat, lng: TOWER.lng });
    }
    assert.equal((await code(start(env))).code, 'DAILY_LIMIT');
  });
  test('F15 rate limit: 10 starts per hour', async () => {
    for (let n = 0; n < 10; n++) {
      await db.collection('visits').add({ uid: 'u1', rid: `x${n}`, status: 'expired', createdAt: ts(new Date(env.clock.t.getTime() - 60_000 * (n + 1))), lat: 0, lng: 0 });
    }
    assert.equal((await code(start(env))).code, 'RATE_LIMITED');
  });
  test('F6 impossible travel flags the visit and it is held at billing', async () => {
    await seedRestaurant('r2', { lat: TOWER.lat + 0.05, lng: TOWER.lng }); // ~5.5 km away
    const a = await start(env, 'u1', 'r1');
    await bill(env, a.visitId, 2000);
    env.clock.advance(10 * 60_000);
    const r2 = await scan.startVisit(env.deps, 'u1', { rid: 'r2', lat: TOWER.lat + 0.05, lng: TOWER.lng, accuracy: 5, qrToken: makeQrToken(SECRET, 'r2', 1), deviceId: 'dev1' });
    assert.deepEqual((await db.doc(`visits/${r2.visitId}`).get()).get('flags'), ['impossible_travel']);
    const res = await bill(env, r2.visitId, 2000);
    assert.equal(res.status, 'held');
    assert.equal(res.stampCount, 0);
  });
  test('cancelStartedVisit marks it expired; others cannot cancel it', async () => {
    const a = await start(env);
    assert.equal((await code(scan.cancelStartedVisit(env.deps, 'u2', a.visitId))).code, 'NOT_FOUND');
    await scan.cancelStartedVisit(env.deps, 'u1', a.visitId);
    assert.equal((await db.doc(`visits/${a.visitId}`).get()).get('status'), 'expired');
    await scan.cancelStartedVisit(env.deps, 'u1', a.visitId); // idempotent
  });
});

describe('submitBill', () => {
  test('approves: floor discount, stamp, hash, notifications, restaurant alert', async () => {
    const a = await start(env);
    env.reader.total(2380);
    const r = await bill(env, a.visitId, 2380);
    assert.equal(r.status, 'approved');
    assert.equal(r.discountAmount, 476);
    assert.equal(r.payable, 1904);
    assert.equal(r.stampCount, 1);
    assert.equal(r.couponCreated, false);
    assert.equal(r.flagged, false);
    const v = (await db.doc(`visits/${a.visitId}`).get()).data()!;
    assert.equal(v.status, 'approved');
    assert.equal(v.ocrTotal, 2380);
    assert.equal((await db.collection('billHashes').get()).size, 1);
    const st = (await db.doc('stamps/u1_r1_202612').get()).data()!;
    assert.equal(st.count, 1);
    assert.equal(st.restaurantName, 'Tower Diner');
    const n = (await db.collection('users/u1/notifications').get()).docs.map((d) => d.get('type')).sort();
    assert.deepEqual(n, ['N1', 'N2']);
    assert.equal(env.pusher.sent.find((p) => p.uid === 'u1')!.body, 'You saved ¥476 at Tower Diner.');
    assert.equal((await db.collection('users/owner1/notifications').get()).docs[0].get('type'), 'R1');
  });
  test('no bill: typed total accepted, marked needs review, no photo or hash', async () => {
    const a = await start(env);
    const r = await scan.submitBill(env.deps, 'u1', { visitId: a.visitId, amount: 2000, billPath: '', noBill: true });
    assert.equal(r.status, 'approved');
    assert.equal(r.discountAmount, 400);
    const v = (await db.doc(`visits/${a.visitId}`).get()).data()!;
    assert.equal(v.needsReview, true);
    assert.ok((v.flags as string[]).includes('no_bill'));
    assert.equal((await db.collection('billHashes').get()).size, 0);
    assert.equal((await db.doc('stamps/u1_r1_202612').get()).get('count'), 1);
  });
  test('no bill below the minimum is refused', async () => {
    const a = await start(env);
    assert.equal((await code(scan.submitBill(env.deps, 'u1', { visitId: a.visitId, amount: 500, billPath: '', noBill: true }))).code, 'BELOW_MINIMUM');
  });
  test('no bill above 10,000 is refused; 10,000 is allowed', async () => {
    const a = await start(env);
    assert.equal((await code(scan.submitBill(env.deps, 'u1', { visitId: a.visitId, amount: 10001, billPath: '', noBill: true }))).code, 'NO_BILL_TOO_HIGH');
    const r = await scan.submitBill(env.deps, 'u1', { visitId: a.visitId, amount: 10000, billPath: '', noBill: true });
    assert.equal(r.status, 'approved');
  });
  test('push language follows the user', async () => {
    await seedUser('u1', { lang: 'ja' });
    const a = await start(env);
    await bill(env, a.visitId, 2000);
    assert.match(env.pusher.sent.find((p) => p.uid === 'u1')!.body, /お得になりました/);
  });
  test('safe retry returns the stored result and adds no second stamp', async () => {
    const a = await start(env);
    const r1 = await bill(env, a.visitId, 2000);
    const r2 = await scan.submitBill(env.deps, 'u1', { visitId: a.visitId, amount: 2000, billPath: `visits/${a.visitId}/bill.jpg` });
    assert.equal(r2.discountAmount, r1.discountAmount);
    assert.equal(r2.stampCount, 1);
    assert.equal((await db.doc('stamps/u1_r1_202612').get()).get('count'), 1);
  });
  test('only the owner of the visit; only the right path; amounts', async () => {
    const a = await start(env);
    env.bills.files.set(`visits/${a.visitId}/bill.jpg`, Buffer.from('x'));
    assert.equal((await code(scan.submitBill(env.deps, 'u2', { visitId: a.visitId, amount: 2000, billPath: `visits/${a.visitId}/bill.jpg` }))).code, 'NOT_FOUND');
    assert.equal((await code(scan.submitBill(env.deps, 'u1', { visitId: a.visitId, amount: 2000, billPath: 'visits/other/bill.jpg' }))).code, 'INVALID_ARGUMENT');
    assert.equal((await code(scan.submitBill(env.deps, 'u1', { visitId: a.visitId, amount: 299, billPath: `visits/${a.visitId}/bill.jpg` }))).code, 'AMOUNT_INVALID');
    assert.equal((await code(scan.submitBill(env.deps, 'u1', { visitId: a.visitId, amount: 1000.5, billPath: `visits/${a.visitId}/bill.jpg` }))).code, 'AMOUNT_INVALID');
  });
  test('missing photo and expired visit', async () => {
    const a = await start(env);
    assert.equal((await code(scan.submitBill(env.deps, 'u1', { visitId: a.visitId, amount: 2000, billPath: `visits/${a.visitId}/bill.jpg` }))).code, 'BILL_INVALID');
    env.clock.advance(16 * 60_000);
    assert.equal((await code(bill(env, a.visitId, 2000))).code, 'VISIT_EXPIRED');
  });
  test('stale EXIF time is refused and the photo is removed for a retake', async () => {
    const a = await start(env);
    env.exifAt.t = new Date(env.clock.t.getTime() - 10 * 60_000);
    assert.equal((await code(bill(env, a.visitId, 2000))).code, 'BILL_INVALID');
    assert.ok(env.bills.deleted.includes(`visits/${a.visitId}/bill.jpg`));
  });
  test('missing EXIF is allowed but noted', async () => {
    const a = await start(env);
    env.exifAt.t = null;
    const r = await bill(env, a.visitId, 2000);
    assert.equal(r.status, 'approved');
    assert.equal(r.flagged, false);
    assert.ok(((await db.doc(`visits/${a.visitId}`).get()).get('flags') as string[]).includes('no_exif'));
  });
  test('T6 the same photo twice is refused and counts as a strike', async () => {
    const a = await start(env);
    await bill(env, a.visitId, 2000, 'SAME-PHOTO');
    await seedRestaurant('r2');
    const b = await start(env, 'u1', 'r2');
    assert.equal((await code(bill(env, b.visitId, 2000, 'SAME-PHOTO'))).code, 'BILL_DUPLICATE');
    assert.equal((await db.doc('users/u1').get()).get('strikes'), 1);
  });
  test('F8 three strikes suspend scanning for 7 days and tell the user', async () => {
    const a = await start(env);
    await bill(env, a.visitId, 2000, 'DUP');
    for (let n = 0; n < 3; n++) {
      await seedRestaurant(`s${n}`);
      env.clock.advance(60_000);
      // each attempt needs its own started visit
      const v = await start(env, 'u1', `s${n}`);
      assert.equal((await code(bill(env, v.visitId, 2000, 'DUP'))).code, 'BILL_DUPLICATE');
      await scan.cancelStartedVisit(env.deps, 'u1', v.visitId);
    }
    const u = (await db.doc('users/u1').get()).data()!;
    assert.equal(u.strikes, 3);
    assert.ok((u.suspendedUntil as Timestamp).toDate().getTime() > env.clock.t.getTime() + 6 * 86400000);
    assert.equal((await elig({}, 'u1', 'r1')).code, 'SUSPENDED');
    assert.ok((await db.collection('users/u1/notifications').get()).docs.some((d) => d.get('type') === 'N18'));
  });
  test('typed amount far from the reading is flagged but the typed amount is used', async () => {
    const a = await start(env);
    env.reader.total(2000);
    const r = await bill(env, a.visitId, 2500);
    assert.equal(r.status, 'approved');
    assert.equal(r.billTotal, 2500);
    assert.equal(r.flagged, true);
    assert.ok(((await db.doc(`visits/${a.visitId}`).get()).get('flags') as string[]).includes('ocr_mismatch'));
    assert.ok((await db.collection('users/owner1/notifications').get()).docs.some((d) => d.get('type') === 'R2'));
  });
  test('within 5% is not flagged', async () => {
    const a = await start(env);
    env.reader.total(2000);
    assert.equal((await bill(env, a.visitId, 2090)).flagged, false);
  });
  test('over 200,000 yen is held: no stamp, restaurant must confirm', async () => {
    const a = await start(env);
    env.reader.total(250000);
    const r = await bill(env, a.visitId, 250000);
    assert.equal(r.status, 'held');
    assert.equal(r.held, true);
    assert.equal(r.stampCount, 0);
    assert.equal((await db.collection('stamps').get()).size, 0);
    const flags = (await db.doc(`visits/${a.visitId}`).get()).get('flags') as string[];
    assert.ok(flags.includes('over_limit'));
  });
  test('unreadable bill: first retake, then typed amount accepted and flagged', async () => {
    const a = await start(env);
    env.reader.queue = [null];
    const c = await code(bill(env, a.visitId, 2000, 'p1'));
    assert.equal(c.code, 'BILL_UNREADABLE');
    assert.equal(c.details.retakesLeft, 1);
    assert.ok(env.bills.deleted.length === 1);
    const r = await bill(env, a.visitId, 2000, 'p2');
    assert.equal(r.status, 'approved');
    assert.equal(r.flagged, true);
    const flags = (await db.doc(`visits/${a.visitId}`).get()).get('flags') as string[];
    assert.ok(flags.includes('ocr_failed') && flags.includes('manual_amount'));
  });
});

describe('minimum purchase (B13)', () => {
  test('T23 ¥800 at a ¥1,000 restaurant: BELOW_MINIMUM, nothing applied, visit not consumed', async () => {
    const a = await start(env);
    env.reader.total(800);
    const c = await code(bill(env, a.visitId, 800));
    assert.equal(c.code, 'BELOW_MINIMUM');
    assert.equal(c.details.billTotal, 800);
    assert.equal(c.details.minPurchase, 1000);
    assert.equal(c.details.retakesLeft, 1);
    const v = (await db.doc(`visits/${a.visitId}`).get()).data()!;
    assert.equal(v.status, 'started');
    assert.equal((await db.collection('stamps').get()).size, 0);
    assert.equal((await db.collection('billHashes').get()).size, 0);
    assert.ok(env.bills.deleted.length === 1, 'photo removed so the customer can retake');
    assert.equal((await db.collection('users/u1/notifications').get()).size, 0);
  });
  test('T24 retake with a correct ¥1,200 photo the same day is approved', async () => {
    const a = await start(env);
    env.reader.total(800);
    await code(bill(env, a.visitId, 800, 'low'));
    env.reader.total(1200);
    const r = await bill(env, a.visitId, 1200, 'good');
    assert.equal(r.status, 'approved');
    assert.equal(r.discountAmount, 240);
    assert.equal(r.stampCount, 1);
  });
  test('a ¥500 minimum accepts ¥600', async () => {
    await seedRestaurant('r1', { minPurchase: 500 });
    const a = await start(env);
    env.reader.total(600);
    assert.equal((await bill(env, a.visitId, 600)).status, 'approved');
  });
  test('exactly at the minimum passes', async () => {
    const a = await start(env);
    env.reader.total(1000);
    assert.equal((await bill(env, a.visitId, 1000)).status, 'approved');
  });
  test('decision follows the reading, even if the customer types a higher amount', async () => {
    const a = await start(env);
    env.reader.total(700);
    assert.equal((await code(bill(env, a.visitId, 5000))).code, 'BELOW_MINIMUM');
  });
  test('after 2 retakes the typed amount decides (reader keeps misreading)', async () => {
    const a = await start(env);
    env.reader.total(700);
    assert.equal((await code(bill(env, a.visitId, 5000, 'a'))).code, 'BELOW_MINIMUM');
    assert.equal((await code(bill(env, a.visitId, 5000, 'b'))).code, 'BELOW_MINIMUM');
    const r = await bill(env, a.visitId, 5000, 'c');
    assert.equal(r.status, 'approved');
    assert.equal(r.flagged, true);
  });
  test('after 2 retakes a typed amount below the minimum is still refused, no retakes left', async () => {
    const a = await start(env);
    env.reader.total(700);
    await code(bill(env, a.visitId, 700, 'a'));
    await code(bill(env, a.visitId, 700, 'b'));
    const c = await code(bill(env, a.visitId, 700, 'c'));
    assert.equal(c.code, 'BELOW_MINIMUM');
    assert.equal(c.details.retakesLeft, 0);
  });
  test('5 below-minimum results in one day flag the user', async () => {
    await seedRestaurant('r2');
    for (let n = 0; n < 5; n++) {
      const rid = n % 2 === 0 ? 'r1' : 'r2';
      env.clock.advance(60_000);
      const v = await start(env, 'u1', rid);
      env.reader.total(500);
      await code(bill(env, v.visitId, 500, `p${n}`));
      await scan.cancelStartedVisit(env.deps, 'u1', v.visitId);
    }
    assert.ok((await db.doc('users/u1').get()).get('flaggedAt'));
  });
  test('below-minimum visits do not use up the day (F1 / F2)', async () => {
    const a = await start(env);
    env.reader.total(500);
    await code(bill(env, a.visitId, 500));
    await scan.cancelStartedVisit(env.deps, 'u1', a.visitId);
    assert.equal((await elig()).ok, true);
  });
});

describe('stamps and coupons (B4-B6)', () => {
  async function visitOn(iso: string, n: number) {
    env.clock.set(iso);
    const v = await start(env);
    env.reader.total(2000);
    return bill(env, v.visitId, 2000, `photo-${n}`);
  }
  test('T9 the 4th stamp in a month creates a 25% coupon valid 30 days', async () => {
    await seedRestaurant('r1', { discountDays: [0, 1, 2, 3, 4, 5, 6] });
    const results = [];
    for (let d = 1; d <= 4; d++) results.push(await visitOn(`2026-12-0${d}T03:00:00Z`, d));
    assert.deepEqual(results.map((r) => r.stampCount), [1, 2, 3, 4]);
    assert.equal(results[3].couponCreated, true);
    assert.equal(results.slice(0, 3).some((r) => r.couponCreated), false);
    const coupons = await db.collection('coupons').get();
    assert.equal(coupons.size, 1);
    const c = coupons.docs[0].data();
    assert.equal(c.percent, 25);
    assert.equal(c.status, 'available');
    assert.equal(c.uid, 'u1');
    assert.equal((c.expiresAt as Timestamp).toMillis() - (c.createdAt as Timestamp).toMillis(), 30 * 86400000);
    assert.ok((await db.collection('users/u1/notifications').get()).docs.some((d) => d.get('type') === 'N3'));
  });
  test('a 5th stamp does not create a second coupon', async () => {
    await seedRestaurant('r1', { discountDays: [0, 1, 2, 3, 4, 5, 6] });
    for (let d = 1; d <= 5; d++) await visitOn(`2026-12-0${d}T03:00:00Z`, d);
    assert.equal((await db.collection('coupons').get()).size, 1);
  });
  test('T10 stamps reset on the 1st: 4th stamp on the last day, next on the 1st starts at 1', async () => {
    await seedRestaurant('r1', { discountDays: [0, 1, 2, 3, 4, 5, 6] });
    for (const [i, day] of ['27', '28', '29', '30'].entries()) await visitOn(`2026-11-${day}T03:00:00Z`, i);
    assert.equal((await db.doc('stamps/u1_r1_202611').get()).get('count'), 4);
    const next = await visitOn('2026-12-01T03:00:00Z', 9);
    assert.equal(next.stampCount, 1);
    assert.equal((await db.doc('stamps/u1_r1_202612').get()).get('count'), 1);
  });
  test('the month rolls over at midnight Japan time, not UTC', async () => {
    await seedRestaurant('r1', { discountDays: [0, 1, 2, 3, 4, 5, 6] });
    const r = await visitOn('2026-11-30T15:30:00Z', 1); // 00:30 on 1 Dec in Japan
    assert.equal(r.stampCount, 1);
    assert.ok((await db.doc('stamps/u1_r1_202612').get()).exists);
  });
  test('stamps are per restaurant', async () => {
    await seedRestaurant('r2');
    const a = await start(env, 'u1', 'r1');
    await bill(env, a.visitId, 2000, 'x');
    const b = await start(env, 'u1', 'r2');
    assert.equal((await bill(env, b.visitId, 2000, 'y')).stampCount, 1);
  });
  test('T3/T11 coupon visit: 25%, no stamp, coupon consumed', async () => {
    await seedRestaurant('r1', { discountDays: [1] }); // not a discount day
    await db.doc('coupons/c1').set({ uid: 'u1', rid: 'r1', status: 'available', percent: 25, expiresAt: ts(new Date(env.clock.t.getTime() + 86400000)) });
    const a = await start(env, 'u1', 'r1', 'c1');
    assert.equal(a.percent, 25);
    const r = await bill(env, a.visitId, 2000);
    assert.equal(r.discountAmount, 500);
    assert.equal(r.stampCount, 0);
    assert.equal((await db.doc('coupons/c1').get()).get('status'), 'used');
    assert.equal((await db.doc('coupons/c1').get()).get('usedVisitId'), a.visitId);
    assert.equal((await db.collection('stamps').get()).size, 0);
  });
  test('coupon cannot be combined with the day\'s discount', async () => {
    const a = await start(env);
    await bill(env, a.visitId, 2000, 'd');
    await db.doc('coupons/c1').set({ uid: 'u1', rid: 'r1', status: 'available', percent: 25, expiresAt: ts(new Date(env.clock.t.getTime() + 86400000)) });
    assert.equal((await code(start(env, 'u1', 'r1', 'c1'))).code, 'ALREADY_USED_TODAY');
  });
  test('T26 coupon on a bill below the minimum is refused and the coupon stays available', async () => {
    await db.doc('coupons/c1').set({ uid: 'u1', rid: 'r1', status: 'available', percent: 25, expiresAt: ts(new Date(env.clock.t.getTime() + 86400000)) });
    const a = await start(env, 'u1', 'r1', 'c1');
    env.reader.total(900);
    assert.equal((await code(bill(env, a.visitId, 900))).code, 'BELOW_MINIMUM');
    assert.equal((await db.doc('coupons/c1').get()).get('status'), 'available');
  });
  test('a coupon cannot be spent twice (two visits racing on one coupon)', async () => {
    await seedRestaurant('r2');
    await db.doc('coupons/c1').set({ uid: 'u1', rid: 'r1', status: 'available', percent: 25, expiresAt: ts(new Date(env.clock.t.getTime() + 86400000)) });
    const a = await start(env, 'u1', 'r1', 'c1');
    await bill(env, a.visitId, 2000, 'one');
    // forge a second started visit pointing at the used coupon
    const ref = await db.collection('visits').add({ uid: 'u1', rid: 'r1', kind: 'coupon', couponId: 'c1', status: 'started', percent: 25, minPurchase: 1000, restaurantName: 'T', flags: [], retakes: 0, ocrFails: 0, createdAt: ts(env.clock.t), expiresAt: ts(new Date(env.clock.t.getTime() + 600000)), lat: 0, lng: 0 });
    assert.equal((await code(bill(env, ref.id, 2000, 'two'))).code, 'COUPON_INVALID');
  });
});
