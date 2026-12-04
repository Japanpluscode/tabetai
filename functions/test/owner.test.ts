import { test, beforeEach, describe } from 'node:test';
import assert from 'node:assert/strict';
import { Timestamp } from 'firebase-admin/firestore';
import * as owner from '../src/handlers/owner';
import * as scan from '../src/handlers/scan';
import { Env, bill, clearAll, code, db, makeEnv, nearTower, seedRestaurant, seedUser, start } from './helpers';

let env: Env;
const ALL_DAYS = [0, 1, 2, 3, 4, 5, 6];
beforeEach(async () => {
  await clearAll();
  env = makeEnv();
  await seedUser('u1');
  await seedUser('owner1');
  await seedRestaurant('r1', { discountDays: ALL_DAYS });
});

/** One approved visit; advances the clock one day each time so F1 never blocks. */
let n = 0;
async function approved(amount = 2000) {
  env.clock.advance(86_400_000);
  env.reader.total(amount);
  const v = await start(env);
  await bill(env, v.visitId, amount, `p${n++}`);
  return v.visitId;
}
const notifs = async (uid: string) => (await db.collection(`users/${uid}/notifications`).get()).docs.map((d) => d.data());

describe('editVisitAmount', () => {
  test('recalculates, marks edited, writes the audit log, tells the customer why', async () => {
    const id = await approved(2000);
    const r = await owner.editVisitAmount(env.deps, 'owner1', { visitId: id, newAmount: 3000, reason: 'missed a dish' });
    assert.equal(r.status, 'edited');
    const v = (await db.doc(`visits/${id}`).get()).data()!;
    assert.equal(v.billTotal, 3000);
    assert.equal(v.discountAmount, 600);
    assert.equal(v.payable, 2400);
    const audit = (await db.collection(`visits/${id}/audit`).get()).docs.map((d) => d.data()).find((a) => a.action === 'edit')!;
    assert.equal(audit.actor, 'owner1');
    assert.equal(audit.reason, 'missed a dish');
    assert.equal(audit.old.billTotal, 2000);
    assert.equal(audit.new.billTotal, 3000);
    const n9 = (await notifs('u1')).find((x) => x.type === 'N9')!;
    assert.match(n9.body, /¥3000/);
    assert.match(n9.body, /missed a dish/);
    assert.equal(n9.link, `/receipt/${id}`);
  });
  test('only the owner or a manager; staff cannot; strangers cannot', async () => {
    const id = await approved();
    await db.doc('restaurants/r1/staff/m1').set({ role: 'manager' });
    await db.doc('restaurants/r1/staff/s1').set({ role: 'staff' });
    for (const uid of ['s1', 'u1', 'nobody']) {
      assert.equal((await code(owner.editVisitAmount(env.deps, uid, { visitId: id, newAmount: 2500, reason: 'x' }))).code, 'FORBIDDEN', uid);
    }
    await owner.editVisitAmount(env.deps, 'm1', { visitId: id, newAmount: 2500, reason: 'x' });
  });
  test('needs a reason, a new amount inside 300..200000, an editable visit', async () => {
    const id = await approved();
    const e = (o: object) => code(owner.editVisitAmount(env.deps, 'owner1', { visitId: id, newAmount: 2500, reason: 'x', ...o } as any));
    assert.equal((await e({ reason: '  ' })).code, 'INVALID_ARGUMENT');
    assert.equal((await e({ reason: 'x'.repeat(201) })).code, 'INVALID_ARGUMENT');
    assert.equal((await e({ newAmount: 2000 })).code, 'INVALID_ARGUMENT');
    assert.equal((await e({ newAmount: 299 })).code, 'AMOUNT_INVALID');
    assert.equal((await e({ newAmount: 200001 })).code, 'AMOUNT_INVALID');
    assert.equal((await e({ newAmount: 1.5 })).code, 'AMOUNT_INVALID');
    assert.equal((await code(owner.editVisitAmount(env.deps, 'owner1', { visitId: 'nope', newAmount: 2500, reason: 'x' }))).code, 'NOT_FOUND');
    await owner.cancelVisit(env.deps, 'owner1', { visitId: id, reason: 'x' });
    assert.equal((await e({})).code, 'INVALID_ARGUMENT');
  });
  test('T25 edited below the minimum: discount and stamp removed, customer told', async () => {
    const id = await approved(2000);
    assert.equal((await db.doc(`stamps/u1_r1_202612`).get()).get('count'), 1);
    await owner.editVisitAmount(env.deps, 'owner1', { visitId: id, newAmount: 700, reason: 'wrong amount' });
    const v = (await db.doc(`visits/${id}`).get()).data()!;
    assert.equal(v.discountAmount, 0);
    assert.equal(v.payable, 700);
    assert.equal(v.stamped, false);
    assert.equal((await db.doc('stamps/u1_r1_202612').get()).get('count'), 0);
    assert.match((await notifs('u1')).find((x) => x.type === 'N9')!.body, /below the minimum/);
  });
  test('removing the 4th stamp revokes the coupon it created while unused', async () => {
    const ids = [];
    for (let i = 0; i < 4; i++) ids.push(await approved(2000));
    assert.equal((await db.collection('coupons').get()).size, 1);
    await owner.editVisitAmount(env.deps, 'owner1', { visitId: ids[3], newAmount: 600, reason: 'typo' });
    assert.equal((await db.collection('coupons').get()).docs[0].get('status'), 'revoked');
    assert.equal((await db.doc('stamps/u1_r1_202612').get()).get('count'), 3);
  });
  test('a coupon that was already used is not revoked', async () => {
    const ids = [];
    for (let i = 0; i < 4; i++) ids.push(await approved(2000));
    const c = (await db.collection('coupons').get()).docs[0];
    await c.ref.update({ status: 'used' });
    await owner.cancelVisit(env.deps, 'owner1', { visitId: ids[3], reason: 'void' });
    assert.equal((await c.ref.get()).get('status'), 'used');
  });
});

describe('cancelVisit', () => {
  test('voids the visit, removes the stamp, tells the customer, frees the day', async () => {
    const id = await approved(2000);
    await owner.cancelVisit(env.deps, 'owner1', { visitId: id, reason: 'wrong table' });
    assert.equal((await db.doc(`visits/${id}`).get()).get('status'), 'cancelled');
    assert.equal((await db.doc('stamps/u1_r1_202612').get()).get('count'), 0);
    const n10 = (await notifs('u1')).find((x) => x.type === 'N10')!;
    assert.match(n10.body, /wrong table/);
    // the customer may scan again the same day
    const again = await scan.checkScanEligibility(env.deps, 'u1', { rid: 'r1', ...nearTower } as any) as any;
    assert.equal(again.ok, true);
  });
  test('needs a reason and permission; cannot cancel twice', async () => {
    const id = await approved();
    assert.equal((await code(owner.cancelVisit(env.deps, 'owner1', { visitId: id, reason: '' }))).code, 'INVALID_ARGUMENT');
    assert.equal((await code(owner.cancelVisit(env.deps, 'u1', { visitId: id, reason: 'x' }))).code, 'FORBIDDEN');
    await owner.cancelVisit(env.deps, 'owner1', { visitId: id, reason: 'x' });
    assert.equal((await code(owner.cancelVisit(env.deps, 'owner1', { visitId: id, reason: 'x' }))).code, 'INVALID_ARGUMENT');
    assert.equal((await db.doc('stamps/u1_r1_202612').get()).get('count'), 0, 'stamp removed once only');
  });
});

describe('confirmVisit', () => {
  test('clears the review mark and the flags, keeps the amount, writes history', async () => {
    const id = await approved(2000);
    await db.doc(`visits/${id}`).update({ flags: ['manual_amount'], needsReview: true });
    await owner.confirmVisit(env.deps, 'owner1', { visitId: id });
    const v = (await db.doc(`visits/${id}`).get()).data()!;
    assert.deepEqual(v.flags, []);
    assert.equal(v.needsReview, false);
    assert.equal(v.billTotal, 2000);
    assert.equal((await db.collection(`visits/${id}/audit`).get()).docs.some((d) => d.get('action') === 'confirm'), true);
    assert.equal((await code(owner.confirmVisit(env.deps, 'u1', { visitId: id }))).code, 'FORBIDDEN');
  });
});

describe('scheduleDiscountChange (B3)', () => {
  const sched = (o: object = {}, uid = 'owner1') => owner.scheduleDiscountChange(env.deps, uid, { rid: 'r1', percent: 25, days: [1, 4], minPurchase: 500, ...o } as any);

  test('starts on the 1st of next month and stores the pending change', async () => {
    const r = await sched();
    assert.equal(r.effectiveOn, '2027-01-01');
    const d = (await db.doc('restaurants/r1').get()).data()!;
    assert.deepEqual(d.pendingChange, { percent: 25, dayPercents: { '1': 25, '4': 25 }, days: [1, 4], minPurchase: 500, effectiveOn: '2027-01-01' });
    assert.equal(d.percent, 20, 'customers keep the old value until the 1st');
    assert.deepEqual(d.discountDays, ALL_DAYS);
  });
  test('a closed day cannot get a discount', async () => {
    await db.doc('restaurants/r1').update({ hours: { '1': [{ open: '10:00', close: '20:00' }], '4': [{ open: '10:00', close: '20:00' }] } });
    assert.equal((await code(sched({ days: [1, 5] }))).code, 'DAY_CLOSED');
    await sched({ days: [1, 4] });
  });
  test('each day can have its own percent', async () => {
    await sched({ percent: undefined, dayPercents: { '1': 15, '4': 22 } });
    const d = (await db.doc('restaurants/r1').get()).data()!;
    assert.deepEqual(d.pendingChange.dayPercents, { '1': 15, '4': 22 });
    assert.equal(d.pendingChange.percent, 22);
  });
  test('a change can be edited while it is waiting, and keeps its start date', async () => {
    await sched();
    const r = await sched({ percent: 18 });
    assert.equal(r.effectiveOn, '2027-01-01');
    assert.equal((await db.doc('restaurants/r1').get()).get('pendingChange.percent'), 18);
  });
  test('after a change starts the next one waits 2 months (starts on the 1st after the lock)', async () => {
    await seedRestaurant('r1', { lastDiscountChangeAt: Timestamp.fromDate(new Date('2026-10-01T00:00:00+09:00')) });
    // now is in December 2026: the next 1st is Jan 1, the lock ends Dec 1, so Jan 1 it is
    assert.equal((await sched()).effectiveOn, '2027-01-01');
    await seedRestaurant('r1', { lastDiscountChangeAt: Timestamp.fromDate(new Date('2026-12-01T00:00:00+09:00')) });
    assert.equal((await sched({ percent: 18 })).effectiveOn, '2027-02-01');
  });
  test('cancel removes the waiting change and brings the lock back', async () => {
    const last = Timestamp.fromDate(new Date('2026-12-01T00:00:00+09:00'));
    await seedRestaurant('r1', { lastDiscountChangeAt: last });
    await sched();
    await owner.cancelDiscountChange(env.deps, 'owner1', { rid: 'r1' });
    const d = (await db.doc('restaurants/r1').get()).data()!;
    assert.equal(d.pendingChange, undefined);
    assert.equal(d.lastDiscountChangeAt.toMillis(), last.toMillis());
    assert.equal((await code(owner.cancelDiscountChange(env.deps, 'owner1', { rid: 'r1' }))).code, 'INVALID_ARGUMENT');
    assert.equal((await code(owner.cancelDiscountChange(env.deps, 'u1', { rid: 'r1' }))).code, 'FORBIDDEN');
  });
  test('validation: percent, exactly two different days, minimum 500 or 1000', async () => {
    for (const bad of [{ percent: 19 }, { days: [1] }, { days: [1, 2, 3] }, { days: [2, 2] }, { days: [1, 7] }, { minPurchase: 700 }, { percent: 'x' }]) {
      assert.equal((await code(sched(bad))).code, 'INVALID_ARGUMENT', JSON.stringify(bad));
    }
    assert.equal((await db.doc('restaurants/r1').get()).get('pendingChange'), undefined);
  });
  test('only the owner (not a manager, not a customer)', async () => {
    await db.doc('restaurants/r1/staff/m1').set({ role: 'manager' });
    assert.equal((await code(sched({}, 'm1'))).code, 'FORBIDDEN');
    assert.equal((await code(sched({}, 'u1'))).code, 'FORBIDDEN');
    assert.equal((await code(owner.scheduleDiscountChange(env.deps, 'owner1', { rid: 'nope', percent: 20, days: [1, 2] } as any))).code, 'NOT_FOUND');
  });
  test('a change that changes nothing is refused', async () => {
    await seedRestaurant('r1', { discountDays: [1, 4], percent: 20, minPurchase: 1000 });
    assert.equal((await code(sched({ percent: 20, days: [4, 1], minPurchase: 1000 }))).code, 'INVALID_ARGUMENT');
  });
  test('minPurchase defaults to the current one', async () => {
    await sched({ minPurchase: undefined });
    assert.equal((await db.doc('restaurants/r1').get()).get('pendingChange.minPurchase'), 1000);
  });
});

test('unused import guard', () => assert.ok(Timestamp));
