import { test, beforeEach, describe } from 'node:test';
import assert from 'node:assert/strict';
import * as admin from '../src/handlers/admin';
import * as rest from '../src/handlers/restaurant';
import * as user from '../src/handlers/user';
import * as account from '../src/handlers/account';
import { Env, TOWER, bill, clearAll, code, db, makeEnv, seedRestaurant, seedUser, start } from './helpers';

let env: Env;
beforeEach(async () => {
  await clearAll();
  env = makeEnv();
  await seedUser('u1');
  await seedUser('own');
});

const input = (o: object = {}) => ({ nameJa: 'すし店', nameEn: 'Sushi', category: 'sushi', address: 'Tokyo 1-1', phone: '03-0000-0000', ...TOWER, percent: 20, days: [1, 4], minPurchase: 500, hours: { '1': [{ open: '11:00', close: '22:00' }], '4': [{ open: '11:00', close: '22:00' }] }, ...o });

describe('registerRestaurant', () => {
  test('creates a pending restaurant and makes the user an owner', async () => {
    const { rid } = await rest.registerRestaurant(env.deps, 'own', input());
    const r = (await db.doc(`restaurants/${rid}`).get()).data()!;
    assert.equal(r.status, 'pending');
    assert.equal(r.ownerUid, 'own');
    assert.equal(r.plan, 'free');
    assert.equal(r.minPurchase, 500);
    assert.deepEqual(r.discountDays, [1, 4]);
    assert.equal(r.radiusM, 50);
    assert.equal((await db.doc('users/own').get()).get('role'), 'owner');
  });
  test('the radius cannot be chosen', async () => {
    const { rid } = await rest.registerRestaurant(env.deps, 'own', input({ radiusM: 500 }));
    assert.equal((await db.doc(`restaurants/${rid}`).get()).get('radiusM'), 50);
  });
  test('defaults: minimum ¥1,000', async () => {
    const { rid } = await rest.registerRestaurant(env.deps, 'own', input({ minPurchase: undefined }));
    assert.equal((await db.doc(`restaurants/${rid}`).get()).get('minPurchase'), 1000);
  });
  test('a pending restaurant is hidden from customers (cannot be scanned)', async () => {
    const { rid } = await rest.registerRestaurant(env.deps, 'own', input());
    const { checkScanEligibility } = await import('../src/handlers/scan');
    const r = await checkScanEligibility(env.deps, 'u1', { rid, ...TOWER, accuracy: 5, deviceId: 'dev1' } as any) as any;
    assert.equal(r.code, 'CLOSED');
  });
  test('validation', async () => {
    for (const bad of [{ nameJa: ' ' }, { category: '' }, { address: '' }, { percent: 19 }, { days: [1] }, { days: [1, 1] }, { minPurchase: 0 },
      { lat: 0, lng: 0 }, { hours: { '9': [] } }, { hours: { '1': [{ open: '25:00', close: '22:00' }] } }, { hours: { '1': [{ open: '10:00', close: '10:00' }] } }, { nameJa: 'x'.repeat(61) }]) {
      assert.equal((await code(rest.registerRestaurant(env.deps, 'own', input(bad)))).code, 'INVALID_ARGUMENT', JSON.stringify(bad));
    }
    assert.equal((await db.collection('restaurants').get()).size, 0);
    assert.equal((await db.doc('users/own').get()).get('role'), 'customer');
  });
  test('the owner must have a verified phone', async () => {
    await seedUser('nophone', { phone: '' });
    assert.equal((await code(rest.registerRestaurant(env.deps, 'nophone', input()))).code, 'PHONE_REQUIRED');
    assert.equal((await db.collection('restaurants').get()).size, 0);
  });
  test('one restaurant per owner; unknown user', async () => {
    await rest.registerRestaurant(env.deps, 'own', input());
    assert.equal((await code(rest.registerRestaurant(env.deps, 'own', input()))).code, 'ALREADY_REGISTERED');
    assert.equal((await code(rest.registerRestaurant(env.deps, 'ghost', input()))).code, 'NOT_REGISTERED');
  });
  test('a discount day must be an open day', async () => {
    assert.equal((await code(rest.registerRestaurant(env.deps, 'own', input({ days: [1, 5] })))).code, 'DAY_CLOSED');
    assert.equal((await code(rest.registerRestaurant(env.deps, 'own', input({ hours: { '1': [{ open: '11:00', close: '22:00' }], '4': [] } })))).code, 'DAY_CLOSED');
    assert.equal((await db.collection('restaurants').get()).size, 0);
  });
  test('overnight hours are accepted', async () => {
    await rest.registerRestaurant(env.deps, 'own', input({ days: [1, 5], hours: { '1': [{ open: '11:00', close: '22:00' }], '5': [{ open: '18:00', close: '02:00' }] } }));
  });
});

describe('admin approval', () => {
  test('only admins; approve makes it live and tells the owner', async () => {
    const { rid } = await rest.registerRestaurant(env.deps, 'own', input());
    assert.equal((await code(admin.approveRestaurant(env.deps, false, rid))).code, 'FORBIDDEN');
    await admin.approveRestaurant(env.deps, true, rid);
    assert.equal((await db.doc(`restaurants/${rid}`).get()).get('status'), 'approved');
    assert.equal((await db.collection('users/own/notifications').get()).docs.find((d) => d.get('type') === 'R4')!.get('body'), 'Your restaurant is live.');
    assert.equal((await code(admin.approveRestaurant(env.deps, true, rid))).code, 'INVALID_ARGUMENT');
  });
  test('pending list shows the ownership details and only to admins', async () => {
    const { rid } = await rest.registerRestaurant(env.deps, 'own', input());
    await db.doc(`restaurants/${rid}`).update({ ownerRole: 'manager', businessName: 'Sushi KK', corporateNumber: '1234567890123', licensePath: `restaurant-private/${rid}/license.jpg` });
    assert.equal((await code(admin.listPendingRestaurants(env.deps, false))).code, 'FORBIDDEN');
    const { items } = await admin.listPendingRestaurants(env.deps, true);
    assert.equal(items.length, 1);
    assert.equal(items[0].ownerRole, 'manager');
    assert.equal(items[0].businessName, 'Sushi KK');
    assert.equal(items[0].corporateNumber, '1234567890123');
    await admin.approveRestaurant(env.deps, true, rid);
    assert.equal((await admin.listPendingRestaurants(env.deps, true)).items.length, 0);
  });
  test('reject keeps it hidden and gives the reason', async () => {
    const { rid } = await rest.registerRestaurant(env.deps, 'own', input());
    assert.equal((await code(admin.rejectRestaurant(env.deps, true, { rid, reason: ' ' }))).code, 'INVALID_ARGUMENT');
    await admin.rejectRestaurant(env.deps, true, { rid, reason: 'Pin is wrong' });
    const r = (await db.doc(`restaurants/${rid}`).get()).data()!;
    assert.equal(r.status, 'rejected');
    assert.equal(r.rejectReason, 'Pin is wrong');
    assert.match((await db.collection('users/own/notifications').get()).docs.find((d) => d.get('type') === 'R4')!.get('body'), /Pin is wrong/);
  });
  test('suspend and restore', async () => {
    await seedRestaurant('r1');
    await admin.setRestaurantSuspended(env.deps, true, { rid: 'r1', suspended: true });
    assert.equal((await db.doc('restaurants/r1').get()).get('status'), 'suspended');
    await admin.setRestaurantSuspended(env.deps, true, { rid: 'r1', suspended: false });
    assert.equal((await db.doc('restaurants/r1').get()).get('status'), 'approved');
    assert.equal((await code(admin.setRestaurantSuspended(env.deps, false, { rid: 'r1', suspended: true }))).code, 'FORBIDDEN');
  });
});

describe('pause', () => {
  test('owner and manager pause and resume; customers cannot; pending cannot be changed', async () => {
    await seedRestaurant('r1', { ownerUid: 'own' });
    await db.doc('restaurants/r1/staff/m1').set({ role: 'manager' });
    await db.doc('restaurants/r1/staff/s1').set({ role: 'staff' });
    assert.deepEqual(await rest.setRestaurantPaused(env.deps, 'own', { rid: 'r1', paused: true }), { status: 'paused' });
    assert.equal((await db.doc('restaurants/r1').get()).get('status'), 'paused');
    await rest.setRestaurantPaused(env.deps, 'm1', { rid: 'r1', paused: false });
    assert.equal((await db.doc('restaurants/r1').get()).get('status'), 'approved');
    for (const uid of ['s1', 'u1']) assert.equal((await code(rest.setRestaurantPaused(env.deps, uid, { rid: 'r1', paused: true }))).code, 'FORBIDDEN');
    await seedRestaurant('r2', { ownerUid: 'own', status: 'pending' });
    assert.equal((await code(rest.setRestaurantPaused(env.deps, 'own', { rid: 'r2', paused: false }))).code, 'INVALID_ARGUMENT');
  });
  test('a paused restaurant refuses scans as closed', async () => {
    await seedRestaurant('r1', { discountDays: [0, 1, 2, 3, 4, 5, 6] });
    await rest.setRestaurantPaused(env.deps, 'owner1', { rid: 'r1', paused: true });
    const { checkScanEligibility } = await import('../src/handlers/scan');
    assert.equal(((await checkScanEligibility(env.deps, 'u1', { rid: 'r1', ...TOWER, accuracy: 5, deviceId: 'dev1' } as any)) as any).code, 'CLOSED');
  });
});

describe('staff (7.9)', () => {
  beforeEach(async () => { await seedRestaurant('r1', { ownerUid: 'own' }); });
  test('invite an existing user: added at once', async () => {
    await seedUser('s1', { phone: '+819011112222', name: 'Ken' });
    assert.deepEqual(await rest.inviteStaff(env.deps, 'own', { rid: 'r1', phone: '090-1111-2222'.replace(/^0/, '+81').replace(/-/g, ''), role: 'manager' }), { status: 'added' });
    const s = (await db.doc('restaurants/r1/staff/s1').get()).data()!;
    assert.deepEqual(s, { role: 'manager', name: 'Ken', phoneLast4: '2222' });
  });
  test('invite someone not signed up: waits, then applies at sign-up', async () => {
    assert.deepEqual(await rest.inviteStaff(env.deps, 'own', { rid: 'r1', phone: '+819033334444', role: 'staff' }), { status: 'invited' });
    assert.equal((await db.collection('restaurants/r1/staff').get()).size, 0);
    await user.registerUser(env.deps, 'new1', '+819033334444', { name: 'Mika' });
    assert.equal((await db.doc('restaurants/r1/staff/new1').get()).get('role'), 'staff');
    assert.equal((await db.collection('staffInvites').get()).size, 0);
  });
  test('invite by email: existing account is added; others wait for a verified sign-up', async () => {
    await seedUser('s2', { email: 'ken@x.jp', name: 'Ken' });
    assert.deepEqual(await rest.inviteStaff(env.deps, 'own', { rid: 'r1', email: ' Ken@X.jp ', role: 'manager' }), { status: 'added' });
    assert.equal((await db.doc('restaurants/r1/staff/s2').get()).get('role'), 'manager');
    assert.deepEqual(await rest.inviteStaff(env.deps, 'own', { rid: 'r1', email: 'mika@x.jp', role: 'staff' }), { status: 'invited' });
    await user.registerUser(env.deps, 'n1', undefined, { name: 'Mika', email: 'mika@x.jp' });
    assert.equal((await db.doc('restaurants/r1/staff/n1').get()).exists, false, 'unverified email does not get access');
    await user.registerUser(env.deps, 'n2', undefined, { name: 'Mika', email: 'mika@x.jp' }, 'mika@x.jp');
    assert.equal((await db.doc('restaurants/r1/staff/n2').get()).get('role'), 'staff');
    assert.equal((await code(rest.inviteStaff(env.deps, 'own', { rid: 'r1', email: 'nope', role: 'staff' }))).code, 'INVALID_ARGUMENT');
  });
  test('max 5 (staff and pending invites together)', async () => {
    for (let n = 0; n < 5; n++) await rest.inviteStaff(env.deps, 'own', { rid: 'r1', phone: `+81900000000${n}`, role: 'staff' });
    assert.equal((await code(rest.inviteStaff(env.deps, 'own', { rid: 'r1', phone: '+819099999999', role: 'staff' }))).code, 'STAFF_LIMIT');
  });
  test('only the owner; valid phone and role; not yourself', async () => {
    await db.doc('restaurants/r1/staff/m1').set({ role: 'manager' });
    assert.equal((await code(rest.inviteStaff(env.deps, 'm1', { rid: 'r1', phone: '+819011112222', role: 'staff' }))).code, 'FORBIDDEN');
    assert.equal((await code(rest.inviteStaff(env.deps, 'own', { rid: 'r1', phone: 'abc', role: 'staff' }))).code, 'INVALID_ARGUMENT');
    assert.equal((await code(rest.inviteStaff(env.deps, 'own', { rid: 'r1', phone: '+819011112222', role: 'boss' }))).code, 'INVALID_ARGUMENT');
    await seedUser('own', { phone: '+819055556666' });
    assert.equal((await code(rest.inviteStaff(env.deps, 'own', { rid: 'r1', phone: '+819055556666', role: 'staff' }))).code, 'INVALID_ARGUMENT');
  });
  test('remove staff and cancel a pending invite', async () => {
    await db.doc('restaurants/r1/staff/s1').set({ role: 'staff' });
    await rest.inviteStaff(env.deps, 'own', { rid: 'r1', phone: '+819033334444', role: 'staff' });
    await rest.removeStaff(env.deps, 'own', { rid: 'r1', staffUid: 's1', phone: '+819033334444' });
    assert.equal((await db.collection('restaurants/r1/staff').get()).size, 0);
    assert.equal((await db.collection('staffInvites').get()).size, 0);
    assert.equal((await code(rest.removeStaff(env.deps, 'u1', { rid: 'r1', staffUid: 's1' }))).code, 'FORBIDDEN');
  });
});

describe('reviews', () => {
  async function rated() {
    await seedRestaurant('r1', { discountDays: [0, 1, 2, 3, 4, 5, 6] });
    env.reader.total(2000);
    const v = await start(env);
    await bill(env, v.visitId, 2000);
    await account.submitRating(env.deps, 'u1', { visitId: v.visitId, stars: 2, comment: 'meh' });
    return v.visitId;
  }
  test('owner replies once (200 chars)', async () => {
    const id = await rated();
    await rest.replyToReview(env.deps, 'owner1', { visitId: id, text: 'Sorry about that' });
    assert.equal((await db.doc(`ratings/${id}`).get()).get('ownerReply'), 'Sorry about that');
    assert.equal((await code(rest.replyToReview(env.deps, 'owner1', { visitId: id, text: 'again' }))).code, 'ALREADY_REPLIED');
  });
  test('reply validation and permission', async () => {
    const id = await rated();
    assert.equal((await code(rest.replyToReview(env.deps, 'owner1', { visitId: id, text: '' }))).code, 'INVALID_ARGUMENT');
    assert.equal((await code(rest.replyToReview(env.deps, 'owner1', { visitId: id, text: 'x'.repeat(201) }))).code, 'INVALID_ARGUMENT');
    assert.equal((await code(rest.replyToReview(env.deps, 'u1', { visitId: id, text: 'hi' }))).code, 'FORBIDDEN');
    assert.equal((await code(rest.replyToReview(env.deps, 'owner1', { visitId: 'nope', text: 'hi' }))).code, 'NOT_FOUND');
  });
  test('owner reports a review; admin can hide it; owner cannot', async () => {
    const id = await rated();
    await rest.reportReview(env.deps, 'owner1', { visitId: id, reason: 'abusive' });
    const rep = (await db.collection('reports').get()).docs[0].data();
    assert.equal(rep.category, 'review');
    assert.equal(rep.visitId, id);
    assert.equal((await code(admin.hideRating(env.deps, false, { visitId: id, hidden: true }))).code, 'FORBIDDEN');
    await admin.hideRating(env.deps, true, { visitId: id, hidden: true });
    assert.equal((await db.doc(`ratings/${id}`).get()).get('hidden'), true);
  });
  test('admin answers a report: the customer is told', async () => {
    const id = await rated();
    const { refNumber } = await account.submitReport(env.deps, 'u1', { visitId: id, category: 'wrong_amount', text: 'x' });
    const rid = (await db.collection('reports').where('refNumber', '==', refNumber).get()).docs[0].id;
    assert.equal((await code(admin.resolveReport(env.deps, false, { reportId: rid, reply: 'ok' }))).code, 'FORBIDDEN');
    await admin.resolveReport(env.deps, true, { reportId: rid, reply: 'Refunded' });
    assert.equal((await db.doc(`reports/${rid}`).get()).get('status'), 'resolved');
    assert.match((await db.collection('users/u1/notifications').get()).docs.find((d) => d.get('type') === 'N17')!.get('body'), new RegExp(refNumber));
  });
});

describe('held visits', () => {
  async function held() {
    await seedRestaurant('r1', { discountDays: [0, 1, 2, 3, 4, 5, 6] });
    env.reader.total(250000);
    const v = await start(env);
    await bill(env, v.visitId, 250000);
    return v.visitId;
  }
  test('admin approves: discount counts, stamp added, customer told', async () => {
    const id = await held();
    assert.equal((await db.collection('stamps').get()).size, 0);
    assert.equal((await code(admin.reviewHeldVisit(env.deps, false, { visitId: id, approve: true }))).code, 'FORBIDDEN');
    await admin.reviewHeldVisit(env.deps, true, { visitId: id, approve: true });
    const v = (await db.doc(`visits/${id}`).get()).data()!;
    assert.equal(v.status, 'approved');
    assert.equal(v.stamped, true);
    assert.ok(!(v.flags as string[]).includes('over_limit'));
    assert.equal((await db.doc('stamps/u1_r1_202612').get()).get('count'), 1);
    assert.ok((await db.collection('users/u1/notifications').get()).docs.some((d) => d.get('type') === 'N1'));
    assert.equal((await code(admin.reviewHeldVisit(env.deps, true, { visitId: id, approve: true }))).code, 'INVALID_ARGUMENT');
  });
  test('admin rejects: visit voided, no stamp, day freed', async () => {
    const id = await held();
    await admin.reviewHeldVisit(env.deps, true, { visitId: id, approve: false });
    assert.equal((await db.doc(`visits/${id}`).get()).get('status'), 'cancelled');
    assert.equal((await db.collection('stamps').get()).size, 0);
  });
});
