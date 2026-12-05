import { test, beforeEach, describe } from 'node:test';
import assert from 'node:assert/strict';
import { Timestamp } from 'firebase-admin/firestore';
import * as account from '../src/handlers/account';
import * as billing from '../src/handlers/billing';
import * as owner from '../src/handlers/owner';
import { Env, bill, clearAll, code, db, makeEnv, seedRestaurant, seedUser, start, ts } from './helpers';

let env: Env;
beforeEach(async () => {
  await clearAll();
  env = makeEnv();
  await seedUser('u1');
  await seedUser('owner1');
  await seedRestaurant('r1');
});
let n = 0;
async function approved(amount = 2000) {
  env.clock.advance(86_400_000);
  env.reader.total(amount);
  await db.doc('restaurants/r1').update({ discountDays: [0, 1, 2, 3, 4, 5, 6] });
  const v = await start(env);
  await bill(env, v.visitId, amount, `a${n++}`);
  return v.visitId;
}

describe('submitRating (B9)', () => {
  test('rates once, updates the restaurant average, tells the owner', async () => {
    const id = await approved();
    await db.doc('restaurants/r1').update({ ratingAvg: 4, ratingCount: 1 });
    await account.submitRating(env.deps, 'u1', { visitId: id, stars: 5, comment: ' great ' });
    const r = (await db.doc(`ratings/${id}`).get()).data()!;
    assert.equal(r.stars, 5);
    assert.equal(r.comment, 'great');
    assert.equal(r.hidden, false);
    const rest = (await db.doc('restaurants/r1').get()).data()!;
    assert.equal(rest.ratingCount, 2);
    assert.equal(rest.ratingAvg, 4.5);
    assert.ok((await db.doc(`visits/${id}`).get()).get('ratedAt'));
    assert.ok((await db.collection('users/owner1/notifications').get()).docs.some((d) => d.get('type') === 'R3'));
  });
  test('T18 rating twice is refused', async () => {
    const id = await approved();
    await account.submitRating(env.deps, 'u1', { visitId: id, stars: 4 });
    assert.equal((await code(account.submitRating(env.deps, 'u1', { visitId: id, stars: 1 }))).code, 'ALREADY_RATED');
    assert.equal((await db.doc('restaurants/r1').get()).get('ratingCount'), 1);
  });
  test('T17 after 14 days is refused; day 13 is fine', async () => {
    const id = await approved();
    const created = ((await db.doc(`visits/${id}`).get()).get('createdAt') as Timestamp).toMillis();
    env.clock.t = new Date(created + 13 * 86_400_000);
    await account.submitRating(env.deps, 'u1', { visitId: id, stars: 3 });
    const id2 = await approved();
    const created2 = ((await db.doc(`visits/${id2}`).get()).get('createdAt') as Timestamp).toMillis();
    env.clock.t = new Date(created2 + 15 * 86_400_000);
    assert.equal((await code(account.submitRating(env.deps, 'u1', { visitId: id2, stars: 3 }))).code, 'RATING_CLOSED');
  });
  test('validation, ownership, only real visits', async () => {
    const id = await approved();
    for (const stars of [0, 6, 2.5]) assert.equal((await code(account.submitRating(env.deps, 'u1', { visitId: id, stars }))).code, 'INVALID_ARGUMENT');
    assert.equal((await code(account.submitRating(env.deps, 'u1', { visitId: id, stars: 3, comment: 'x'.repeat(301) }))).code, 'INVALID_ARGUMENT');
    assert.equal((await code(account.submitRating(env.deps, 'u2', { visitId: id, stars: 3 }))).code, 'NOT_FOUND');
    await owner.cancelVisit(env.deps, 'owner1', { visitId: id, reason: 'x' });
    assert.equal((await code(account.submitRating(env.deps, 'u1', { visitId: id, stars: 3 }))).code, 'INVALID_ARGUMENT');
  });
});

describe('submitReport', () => {
  test('numbers reports in order and tells the restaurant when a visit is involved', async () => {
    const id = await approved();
    const a = await account.submitReport(env.deps, 'u1', { visitId: id, category: 'wrong_amount', text: 'charged twice' });
    const b = await account.submitReport(env.deps, 'u1', { category: 'other', text: 'hello' });
    assert.equal(a.refNumber, 'R000001');
    assert.equal(b.refNumber, 'R000002');
    const rep = (await db.collection('reports').where('refNumber', '==', 'R000001').get()).docs[0].data();
    assert.equal(rep.rid, 'r1');
    assert.equal(rep.status, 'open');
    assert.equal((await db.collection('users/owner1/notifications').get()).docs.filter((d) => d.get('type') === 'R6').length, 1);
  });
  test('validation and ownership', async () => {
    const id = await approved();
    const r = (o: object) => code(account.submitReport(env.deps, 'u1', { category: 'bill', text: 'x', ...o } as any));
    assert.equal((await r({ category: 'nope' })).code, 'INVALID_ARGUMENT');
    assert.equal((await r({ text: '  ' })).code, 'INVALID_ARGUMENT');
    assert.equal((await r({ text: 'x'.repeat(501) })).code, 'INVALID_ARGUMENT');
    assert.equal((await r({ photoPath: 'reports/someone-else/a.jpg' })).code, 'INVALID_ARGUMENT');
    assert.equal((await code(account.submitReport(env.deps, 'u2', { visitId: id, category: 'bill', text: 'x' }))).code, 'NOT_FOUND');
  });
});

describe('exportMyData', () => {
  test('returns the user\'s own data with ISO dates, never push tokens or other users', async () => {
    const id = await approved();
    await seedUser('u2');
    await db.doc('users/u1/devices/d1').set({ fcmToken: 'SECRET-TOKEN' });
    await db.doc('stamps/other').set({ uid: 'u2', rid: 'r1', count: 1 });
    const out = await account.exportMyData(env.deps, 'u1') as any;
    assert.equal(out.visits.length, 1);
    assert.equal(out.visits[0].id, id);
    assert.equal(typeof out.visits[0].createdAt, 'string');
    assert.equal(out.profile.name, 'Hana');
    assert.equal(out.stamps.length, 1);
    assert.ok(!JSON.stringify(out).includes('SECRET-TOKEN'));
    assert.ok(!JSON.stringify(out).includes('"uid":"u2"'));
    JSON.stringify(out);
  });
});

describe('deleteAccount (blueprint 13)', () => {
  test('needs a sign-in from the last 5 minutes', async () => {
    const now = env.clock.t.getTime() / 1000;
    assert.equal((await code(account.deleteAccount(env.deps, 'u1', undefined))).code, 'REAUTH_REQUIRED');
    assert.equal((await code(account.deleteAccount(env.deps, 'u1', now - 301))).code, 'REAUTH_REQUIRED');
    assert.equal((await db.doc('users/u1').get()).get('name'), 'Hana');
    assert.deepEqual(env.authDeleted, []);
  });
  test('deletes everything: profile, visits, bill photos, ratings, stamps, coupons', async () => {
    const id = await approved();
    await account.submitRating(env.deps, 'u1', { visitId: id, stars: 4, comment: 'tasty' });
    await db.doc('users/u1/devices/d1').set({ fcmToken: 't' });
    await db.doc('coupons/c1').set({ uid: 'u1', rid: 'r1', status: 'available' });
    await account.deleteAccount(env.deps, 'u1', env.clock.t.getTime() / 1000 - 10);
    assert.equal((await db.doc('users/u1').get()).exists, false);
    assert.equal((await db.collection('users/u1/devices').get()).size, 0);
    assert.equal((await db.collection('users/u1/notifications').get()).size, 0);
    assert.equal((await db.collection('stamps').where('uid', '==', 'u1').get()).size, 0);
    assert.equal((await db.collection('coupons').where('uid', '==', 'u1').get()).size, 0);
    assert.equal((await db.doc(`visits/${id}`).get()).exists, false);
    assert.ok(env.bills.deleted.includes(`visits/${id}/bill.jpg`));
    assert.equal((await db.doc(`ratings/${id}`).get()).exists, false);
    assert.deepEqual(env.authDeleted, ['u1']);
  });
  test('a restaurant account also removes its restaurant, menu and records', async () => {
    await seedUser('own1', { phone: '' });
    await db.doc('restaurants/rx').set({ ownerUid: 'own1', status: 'approved' });
    await db.doc('restaurants/rx/dishes/d1').set({ name: 'Ramen' });
    await db.doc('visits/vx').set({ uid: 'someone', rid: 'rx', status: 'approved' });
    await account.deleteAccount(env.deps, 'own1', undefined);
    assert.equal((await db.doc('restaurants/rx').get()).exists, false);
    assert.equal((await db.collection('restaurants/rx/dishes').get()).size, 0);
    assert.equal((await db.doc('visits/vx').get()).exists, false);
    assert.equal((await db.doc('users/own1').get()).exists, false);
  });
  test('an account that never verified a phone can be deleted without a fresh SMS', async () => {
    await seedUser('anon', { phone: '' });
    await account.deleteAccount(env.deps, 'anon', undefined);
    assert.equal((await db.doc('users/anon').get()).exists, false);
    assert.deepEqual(env.authDeleted, ['anon']);
  });
  test('unknown user', async () => {
    assert.equal((await code(account.deleteAccount(env.deps, 'ghost', env.clock.t.getTime() / 1000))).code, 'NOT_REGISTERED');
  });
});

describe('subscriptions (P7, P9)', () => {
  const purchase = { store: 'app_store', productId: 'tabetai_monthly', receipt: 'r' };
  const verified = () => ({ status: 'active' as const, plan: 'monthly' as const, expiresAt: new Date('2027-01-02T00:00:00Z'), originalTransactionId: 'tx1' });

  test('restaurant Premium: a verified purchase flips the owner\'s restaurant, and a store event can end it', async () => {
    await db.doc('restaurants/rp').set({ ownerUid: 'own1', status: 'approved', plan: 'free' });
    env.verifier.result = verified();
    const buy = { store: 'app_store', productId: 'tabetai_restaurant_monthly', receipt: 'r' };
    assert.equal((await code(billing.verifyRestaurantPurchase(env.deps, 'nobody', buy))).code, 'NOT_FOUND');
    assert.equal((await code(billing.verifyRestaurantPurchase(env.deps, 'own1', { ...buy, productId: 'tabetai_monthly' }))).code, 'INVALID_ARGUMENT');
    await billing.verifyRestaurantPurchase(env.deps, 'own1', buy);
    assert.equal((await db.doc('restaurants/rp').get()).get('plan'), 'premium');
    assert.equal((await db.doc('restaurants/rp').get()).get('premium.plan'), 'monthly');
    await db.doc('restaurants/other').set({ ownerUid: 'own2', status: 'approved', plan: 'free' });
    assert.equal((await code(billing.verifyRestaurantPurchase(env.deps, 'own2', buy))).code, 'FORBIDDEN');
    await billing.applyStoreEvent(env.deps, { originalTransactionId: 'tx1', status: 'expired', expiresAt: new Date('2027-01-02T00:00:00Z') });
    assert.equal((await db.doc('restaurants/rp').get()).get('plan'), 'free');
  });
  test('customer verification refuses restaurant products', async () => {
    env.verifier.result = verified();
    assert.equal((await code(billing.verifyPurchase(env.deps, 'u1', { store: 'app_store', productId: 'tabetai_restaurant_yearly', receipt: 'r' }))).code, 'INVALID_ARGUMENT');
  });
  test('unconfigured stores refuse everything (no accidental access)', async () => {
    assert.equal((await code(billing.verifyPurchase(env.deps, 'u1', purchase))).code, 'NOT_CONFIGURED');
    assert.deepEqual((await db.doc('users/u1').get()).get('subscription'), { status: 'active' });
    await seedUser('u3', { subscription: { status: 'none' } });
    await code(billing.verifyPurchase(env.deps, 'u3', purchase));
    assert.equal((await db.doc('users/u3').get()).get('subscription.status'), 'none');
  });
  test('a verified purchase writes the subscription field', async () => {
    await seedUser('u3', { subscription: { status: 'none' } });
    env.verifier.result = verified();
    const r = await billing.verifyPurchase(env.deps, 'u3', purchase);
    assert.equal(r.status, 'active');
    const s = (await db.doc('users/u3').get()).get('subscription');
    assert.equal(s.status, 'active');
    assert.equal(s.plan, 'monthly');
    assert.equal(s.store, 'app_store');
    assert.equal((s.expiresAt as Timestamp).toDate().toISOString(), '2027-01-02T00:00:00.000Z');
    assert.equal((await db.doc('subscriptions/tx1').get()).get('uid'), 'u3');
  });
  test('one store subscription cannot be shared between accounts', async () => {
    await seedUser('u3', { subscription: { status: 'none' } });
    env.verifier.result = verified();
    await billing.verifyPurchase(env.deps, 'u3', purchase);
    assert.equal((await code(billing.verifyPurchase(env.deps, 'u1', purchase))).code, 'FORBIDDEN');
    await billing.verifyPurchase(env.deps, 'u3', purchase); // same user again (restore) is fine
  });
  test('paid before verifying: the subscription moves to the existing verified account (no double payment)', async () => {
    await seedUser('anon', { phone: '', subscription: { status: 'none' } });
    await seedUser('existing', { phone: '+819011112222', subscription: { status: 'none' } });
    env.verifier.result = verified();
    await billing.verifyPurchase(env.deps, 'anon', purchase); // paid on the new anonymous account
    assert.equal((await db.doc('users/anon').get()).get('subscription.status'), 'active');
    await billing.verifyPurchase(env.deps, 'existing', purchase); // restore after signing in to the old account
    assert.equal((await db.doc('users/existing').get()).get('subscription.status'), 'active');
    assert.equal((await db.doc('users/anon').get()).get('subscription.status'), 'none');
    assert.equal((await db.doc('subscriptions/tx1').get()).get('uid'), 'existing');
  });
  test('a subscription of a VERIFIED account never moves to someone else', async () => {
    await seedUser('a', { phone: '+819011112222', subscription: { status: 'none' } });
    await seedUser('b', { phone: '+819033334444', subscription: { status: 'none' } });
    env.verifier.result = verified();
    await billing.verifyPurchase(env.deps, 'a', purchase);
    assert.equal((await code(billing.verifyPurchase(env.deps, 'b', purchase))).code, 'FORBIDDEN');
    assert.equal((await db.doc('users/a').get()).get('subscription.status'), 'active');
  });
  test('moving a subscription needs the receiving account to be verified', async () => {
    await seedUser('anon1', { phone: '', subscription: { status: 'none' } });
    await seedUser('anon2', { phone: '', subscription: { status: 'none' } });
    env.verifier.result = verified();
    await billing.verifyPurchase(env.deps, 'anon1', purchase);
    assert.equal((await code(billing.verifyPurchase(env.deps, 'anon2', purchase))).code, 'PHONE_REQUIRED');
    assert.equal((await db.doc('users/anon1').get()).get('subscription.status'), 'active');
  });
  test('bad input', async () => {
    assert.equal((await code(billing.verifyPurchase(env.deps, 'u1', { store: 'x', productId: 'p', receipt: '' }))).code, 'INVALID_ARGUMENT');
  });
  test('store notifications: grace tells the user, expired ends access', async () => {
    await seedUser('u3', { subscription: { status: 'none' } });
    env.verifier.result = verified();
    await billing.verifyPurchase(env.deps, 'u3', purchase);
    const later = new Date('2027-01-10T00:00:00Z');
    assert.deepEqual(await billing.applyStoreEvent(env.deps, { originalTransactionId: 'tx1', status: 'grace', expiresAt: later }), { applied: true });
    assert.equal((await db.doc('users/u3').get()).get('subscription.status'), 'grace');
    assert.equal((await db.doc('users/u3').get()).get('subscription.plan'), 'monthly', 'other fields kept');
    await billing.applyStoreEvent(env.deps, { originalTransactionId: 'tx1', status: 'expired', expiresAt: later });
    assert.equal((await db.doc('users/u3').get()).get('subscription.status'), 'expired');
    const types = (await db.collection('users/u3/notifications').get()).docs.map((d) => d.get('type')).sort();
    assert.deepEqual(types.filter((t) => t !== 'N19'), ['N15', 'N16']);
    assert.deepEqual(await billing.applyStoreEvent(env.deps, { originalTransactionId: 'unknown', status: 'expired', expiresAt: later }), { applied: false });
  });
});

test('timestamp helper used', () => assert.ok(ts(new Date())));
