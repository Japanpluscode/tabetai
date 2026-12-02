import { test, beforeEach, describe } from 'node:test';
import assert from 'node:assert/strict';
import * as jobs from '../src/handlers/jobs';
import * as owner from '../src/handlers/owner';
import { Env, bill, clearAll, db, makeEnv, seedRestaurant, seedUser, start, ts } from './helpers';

let env: Env;
beforeEach(async () => {
  await clearAll();
  env = makeEnv();
  await seedUser('u1');
  await seedUser('owner1');
  await seedRestaurant('r1', { discountDays: [0, 1, 2, 3, 4, 5, 6] });
});
let n = 0;
async function approved(amount = 2000) {
  env.clock.advance(86_400_000);
  env.reader.total(amount);
  const v = await start(env);
  await bill(env, v.visitId, amount, `j${n++}`);
  return v.visitId;
}
const types = async (uid: string) => (await db.collection(`users/${uid}/notifications`).get()).docs.map((d) => d.get('type') as string).sort();
const day = 86_400_000;

test('expireStartedVisits: only started visits past their time', async () => {
  const a = await start(env);
  assert.equal(await jobs.expireStartedVisits(env.deps), 0);
  env.clock.advance(16 * 60_000);
  assert.equal(await jobs.expireStartedVisits(env.deps), 1);
  assert.equal((await db.doc(`visits/${a.visitId}`).get()).get('status'), 'expired');
  assert.equal(await jobs.expireStartedVisits(env.deps), 0);
});

describe('coupons', () => {
  const coupon = (id: string, daysLeft: number) => db.doc(`coupons/${id}`).set({ uid: 'u1', rid: 'r1', restaurantName: 'Tower', status: 'available', percent: 25, expiresAt: ts(new Date(env.clock.t.getTime() + daysLeft * day)) });
  test('warns once 3 days before the end (N4), expires on the day (N5)', async () => {
    await coupon('soon', 2.5); await coupon('later', 10); await coupon('gone', -0.1);
    assert.deepEqual(await jobs.couponJobs(env.deps), { expired: 1, warned: 1 });
    assert.deepEqual(await types('u1'), ['N4', 'N5']);
    assert.equal((await db.doc('coupons/gone').get()).get('status'), 'expired');
    assert.equal((await db.doc('coupons/soon').get()).get('status'), 'available');
    assert.equal((await db.doc('coupons/later').get()).get('status'), 'available');
    assert.deepEqual(await jobs.couponJobs(env.deps), { expired: 0, warned: 0 }, 'warning is sent only once');
  });
  test('used coupons are left alone', async () => {
    await db.doc('coupons/u').set({ uid: 'u1', rid: 'r1', status: 'used', expiresAt: ts(new Date(env.clock.t.getTime() - day)) });
    assert.deepEqual(await jobs.couponJobs(env.deps), { expired: 0, warned: 0 });
  });
});

describe('discount changes', () => {
  test('the 1st applies the pending change; later dates wait', async () => {
    await owner.scheduleDiscountChange(env.deps, 'owner1', { rid: 'r1', percent: 25, days: [1, 4], minPurchase: 500 });
    env.clock.set('2026-12-31T14:00:00Z'); // 23:00 on 31 Dec JST
    assert.equal(await jobs.applyPendingChanges(env.deps), 0);
    env.clock.set('2026-12-31T15:05:00Z'); // 00:05 on 1 Jan JST
    assert.equal(await jobs.applyPendingChanges(env.deps), 1);
    const r = (await db.doc('restaurants/r1').get()).data()!;
    assert.equal(r.percent, 25);
    assert.deepEqual(r.discountDays, [1, 4]);
    assert.equal(r.minPurchase, 500);
    assert.equal(r.pendingChange, null);
    assert.equal(await jobs.applyPendingChanges(env.deps), 0);
  });
  test('customers hear 7 days before (in-app), the owner the day before', async () => {
    await approved();
    await seedUser('stranger');
    await owner.scheduleDiscountChange(env.deps, 'owner1', { rid: 'r1', percent: 25, days: [1, 4] });
    const eff = '2027-01-01';
    env.clock.set('2026-12-25T01:00:00Z'); // 7 days before 1 Jan, 10:00 JST
    assert.deepEqual(await jobs.discountChangeNotices(env.deps), { customers: 1, owners: 0 });
    const n12 = (await db.collection('users/u1/notifications').get()).docs.find((d) => d.get('type') === 'N12')!.data();
    assert.match(n12.body, /25%/);
    assert.match(n12.body, new RegExp(eff));
    assert.equal(env.pusher.sent.filter((p) => p.title === 'Discount changing').length, 0, 'in-app only');
    assert.ok(!(await types('stranger')).includes('N12'));
    env.clock.set('2026-12-31T01:00:00Z');
    assert.deepEqual(await jobs.discountChangeNotices(env.deps), { customers: 0, owners: 1 });
    assert.ok((await types('owner1')).includes('R5'));
  });
});

describe('reminders', () => {
  test('N7 the day after a visit, once, not if already rated', async () => {
    const a = await approved();
    env.clock.advance(day * 1.2);
    assert.equal((await jobs.reminderJobs(env.deps)).n7, 1);
    assert.equal((await jobs.reminderJobs(env.deps)).n7, 0, 'only once');
    assert.ok((await types('u1')).includes('N7'));
    await db.doc(`visits/${a}`).update({ n7: false, ratedAt: ts(env.clock.t) });
    assert.equal((await jobs.reminderJobs(env.deps)).n7, 0);
  });
  test('N7 skips cancelled visits', async () => {
    const a = await approved();
    await owner.cancelVisit(env.deps, 'owner1', { visitId: a, reason: 'x' });
    env.clock.advance(day * 1.2);
    assert.equal((await jobs.reminderJobs(env.deps)).n7, 0);
  });
  test('N8 two days before the rating window closes (in-app only)', async () => {
    await approved();
    env.clock.advance(day * 12.5);
    assert.equal((await jobs.reminderJobs(env.deps)).n8, 1);
    assert.ok((await types('u1')).includes('N8'));
    assert.equal(env.pusher.sent.filter((p) => p.title === 'Last chance to rate').length, 0);
  });
  test('at most one reminder push per user per day; in-app messages still written', async () => {
    await seedRestaurant('r2', { discountDays: [0, 1, 2, 3, 4, 5, 6], nameEn: 'Second' });
    await approved();
    env.clock.advance(day * 1.2);
    // a second visit made yesterday elsewhere so two N7 are due the same morning
    env.clock.advance(-day * 0.1);
    const v = await start(env, 'u1', 'r2');
    await bill(env, v.visitId, 2000, 'second');
    await db.doc(`visits/${v.visitId}`).update({ createdAt: ts(new Date(env.clock.t.getTime() - day * 1.1)) });
    const before = env.pusher.sent.length;
    const r = await jobs.reminderJobs(env.deps);
    assert.equal(r.n7, 2);
    assert.equal(env.pusher.sent.length - before, 1, 'one push');
    assert.equal((await types('u1')).filter((t) => t === 'N7').length, 2, 'two in-app');
  });
  test('push respects the user\'s toggle; in-app is still written', async () => {
    await seedUser('u1', { notifPrefs: { reminders: false } });
    await approved();
    env.clock.advance(day * 1.2);
    const before = env.pusher.sent.length;
    await jobs.reminderJobs(env.deps);
    assert.ok((await types('u1')).includes('N7'));
    assert.equal(env.pusher.sent.length, before);
  });
  test('N11 discount day at a favourite restaurant (2+ visits), once a day', async () => {
    await approved(); await approved();
    env.clock.advance(day);
    const r = await jobs.reminderJobs(env.deps);
    assert.equal(r.n11, 1);
    assert.equal((await jobs.reminderJobs(env.deps)).n11, 0);
    assert.ok((await types('u1')).includes('N11'));
  });
  test('N11 not for a single visit or a wrong day', async () => {
    await approved();
    env.clock.advance(day);
    assert.equal((await jobs.reminderJobs(env.deps)).n11, 0);
    await approved();
    await db.doc('restaurants/r1').update({ discountDays: [] });
    env.clock.advance(day);
    assert.equal((await jobs.reminderJobs(env.deps)).n11, 0);
  });
});

test('N6 on the 28th for 1-3 stamps only', async () => {
  await approved();
  await db.doc('stamps/u1_r2_202612').set({ uid: 'u1', rid: 'r2', restaurantName: 'Full', month: '202612', count: 4 });
  env.clock.set('2026-12-28T01:00:00Z');
  assert.equal(await jobs.stampReminders(env.deps), 1);
  assert.equal((await db.collection('users/u1/notifications').get()).docs.filter((d) => d.get('type') === 'N6').length, 1);
});

test('bill photos older than 13 months are deleted, newer kept', async () => {
  const old = await approved();
  await db.doc(`visits/${old}`).update({ createdAt: ts(new Date(env.clock.t.getTime() - 14 * 31 * day)) });
  const fresh = await approved();
  assert.equal(await jobs.deleteOldBillPhotos(env.deps), 1);
  assert.equal((await db.doc(`visits/${old}`).get()).get('billPath'), null);
  assert.ok((await db.doc(`visits/${fresh}`).get()).get('billPath'));
  assert.ok(env.bills.deleted.includes(`visits/${old}/bill.jpg`));
  assert.equal((await db.doc(`visits/${old}`).get()).get('billTotal'), 2000, 'record stays');
});
