import { test, beforeEach, describe } from 'node:test';
import assert from 'node:assert/strict';
import * as user from '../src/handlers/user';
import * as rest from '../src/handlers/restaurant';
import { verifyQrToken } from '../src/lib/qr';
import { Env, SECRET, clearAll, code, db, makeEnv, seedRestaurant, seedUser } from './helpers';

let env: Env;
beforeEach(async () => {
  await clearAll();
  env = makeEnv();
});

describe('registerUser / hasProfile', () => {
  test('creates the profile with safe defaults and a welcome notification', async () => {
    assert.deepEqual(await user.hasProfile(env.deps, 'u1'), { exists: false });
    const r = await user.registerUser(env.deps, 'u1', '+819012345678', { name: ' Hana ', email: 'h@x.com', lang: 'ja' });
    assert.equal(r.name, 'Hana');
    const u = (await db.doc('users/u1').get()).data()!;
    assert.equal(u.role, 'customer');
    assert.equal(u.freeViews, 0);
    assert.equal(u.strikes, 0);
    assert.deepEqual(u.subscription, { status: 'none' });
    assert.equal(u.lang, 'ja');
    assert.equal(u.phone, '+819012345678');
    assert.deepEqual(await user.hasProfile(env.deps, 'u1'), { exists: true });
    const n = (await db.collection('users/u1/notifications').get()).docs[0].data();
    assert.equal(n.type, 'N19');
    assert.equal(n.title, 'Tabetaiへようこそ');
  });
  test('T21 a second sign-up on the same account is refused', async () => {
    await user.registerUser(env.deps, 'u1', '+819012345678', { name: 'A' });
    assert.equal((await code(user.registerUser(env.deps, 'u1', '+819012345678', { name: 'B' }))).code, 'ALREADY_REGISTERED');
    assert.equal((await db.doc('users/u1').get()).get('name'), 'A');
  });
  test('sign-up needs no phone: the profile starts without one', async () => {
    await user.registerUser(env.deps, 'anon1', undefined, { name: 'Ken' });
    const u = (await db.doc('users/anon1').get()).data()!;
    assert.equal(u.phone, '');
    assert.equal(u.name, 'Ken');
    assert.deepEqual(u.subscription, { status: 'none' });
  });
  test('a name and a sane email are still required', async () => {
    assert.equal((await code(user.registerUser(env.deps, 'u1', '+81', { name: '  ' }))).code, 'INVALID_ARGUMENT');
    assert.equal((await code(user.registerUser(env.deps, 'u1', '+81', { name: 'x'.repeat(51) }))).code, 'INVALID_ARGUMENT');
    assert.equal((await code(user.registerUser(env.deps, 'u1', '+81', { name: 'A', email: 'nope' }))).code, 'INVALID_ARGUMENT');
    assert.equal((await db.doc('users/u1').get()).exists, false);
  });
  test('unknown language falls back to English; client cannot choose a role', async () => {
    await user.registerUser(env.deps, 'u1', '+81', { name: 'A', lang: 'de', role: 'owner' } as any);
    const u = (await db.doc('users/u1').get()).data()!;
    assert.equal(u.lang, 'en');
    assert.equal(u.role, 'customer');
  });
});

describe('completePhone (after payment)', () => {
  test('stores the verified phone and applies waiting staff invites', async () => {
    await seedRestaurant('r1', { ownerUid: 'own' });
    await seedUser('own');
    await rest.inviteStaff(env.deps, 'own', { rid: 'r1', phone: '+819077778888', role: 'staff' });
    await user.registerUser(env.deps, 'anon1', undefined, { name: 'Mika' });
    assert.equal((await db.collection('restaurants/r1/staff').get()).size, 0, 'no phone yet, so no staff access yet');
    assert.deepEqual(await user.completePhone(env.deps, 'anon1', '+819077778888'), { ok: true });
    assert.equal((await db.doc('users/anon1').get()).get('phone'), '+819077778888');
    assert.equal((await db.doc('restaurants/r1/staff/anon1').get()).get('role'), 'staff');
  });
  test('needs the phone from the sign-in token; unknown user', async () => {
    await user.registerUser(env.deps, 'anon1', undefined, { name: 'Mika' });
    assert.equal((await code(user.completePhone(env.deps, 'anon1', undefined))).code, 'PHONE_REQUIRED');
    assert.equal((await code(user.completePhone(env.deps, 'ghost', '+8190'))).code, 'NOT_REGISTERED');
    assert.equal((await db.doc('users/anon1').get()).get('phone'), '');
  });
  test('one phone, one account: a number already on another profile is refused', async () => {
    await seedUser('old', { phone: '+819011112222' });
    await user.registerUser(env.deps, 'anon1', undefined, { name: 'Mika' });
    assert.equal((await code(user.completePhone(env.deps, 'anon1', '+819011112222'))).code, 'PHONE_IN_USE');
    assert.equal((await db.doc('users/anon1').get()).get('phone'), '');
  });
  test('a deleted account does not block its number', async () => {
    await seedUser('gone', { phone: '+819011112222', deleted: true });
    await user.registerUser(env.deps, 'anon1', undefined, { name: 'Mika' });
    await user.completePhone(env.deps, 'anon1', '+819011112222');
  });
  test('calling it again with the same phone is fine', async () => {
    await user.registerUser(env.deps, 'anon1', undefined, { name: 'Mika' });
    await user.completePhone(env.deps, 'anon1', '+819011112222');
    await user.completePhone(env.deps, 'anon1', '+819011112222');
  });
});

describe('registerFreeView (paywall counter)', () => {
  test('T12 the 6th detail open requires the wall; re-opening counts again', async () => {
    await seedUser('u1', { subscription: { status: 'none' } });
    const seen = [];
    for (let n = 0; n < 6; n++) seen.push(await user.registerFreeView(env.deps, 'u1', 'r1')); // same restaurant every time
    assert.deepEqual(seen.map((s) => s.count), [1, 2, 3, 4, 5, 6]);
    assert.deepEqual(seen.map((s) => s.wallRequired), [false, false, false, false, false, true]);
    assert.equal((await db.doc('users/u1').get()).get('freeViews'), 6);
  });
  test('subscribers never see the wall', async () => {
    await seedUser('u1', { freeViews: 40, subscription: { status: 'active' } });
    assert.equal((await user.registerFreeView(env.deps, 'u1', 'r1')).wallRequired, false);
  });
  test('the limit comes from config/app', async () => {
    await db.doc('config/app').set({ freeViewLimit: 2 });
    await seedUser('u1', { subscription: { status: 'none' } });
    await user.registerFreeView(env.deps, 'u1', 'r1');
    await user.registerFreeView(env.deps, 'u1', 'r1');
    assert.equal((await user.registerFreeView(env.deps, 'u1', 'r1')).wallRequired, true);
  });
  test('concurrent opens are all counted', async () => {
    await seedUser('u1', { subscription: { status: 'none' } });
    await Promise.all(Array.from({ length: 8 }, () => user.registerFreeView(env.deps, 'u1', 'r1')));
    assert.equal((await db.doc('users/u1').get()).get('freeViews'), 8);
  });
  test('unknown user and missing restaurant id', async () => {
    assert.equal((await code(user.registerFreeView(env.deps, 'ghost', 'r1'))).code, 'NOT_REGISTERED');
    await seedUser('u1');
    assert.equal((await code(user.registerFreeView(env.deps, 'u1', ''))).code, 'INVALID_ARGUMENT');
  });
});

describe('rotateQrSlot', () => {
  test('owner and staff get a valid signed payload for the current 60 s slot', async () => {
    await seedRestaurant('r1');
    await db.doc('restaurants/r1/staff/staff1').set({ role: 'staff' });
    for (const uid of ['owner1', 'staff1']) {
      const r = await user.rotateQrSlot(env.deps, uid, 'r1');
      const token = new URL(r.payload).searchParams.get('t')!;
      assert.match(r.payload, /^tabetai:\/\/r\/r1\?t=/);
      verifyQrToken(SECRET, 'r1', token, env.clock.t);
      assert.ok(r.validUntil > env.clock.t.getTime() && r.validUntil - env.clock.t.getTime() <= 60_000);
    }
  });
  test('customers and strangers are refused; unknown restaurant', async () => {
    await seedRestaurant('r1');
    assert.equal((await code(user.rotateQrSlot(env.deps, 'u1', 'r1'))).code, 'FORBIDDEN');
    assert.equal((await code(user.rotateQrSlot(env.deps, 'owner1', 'nope'))).code, 'NOT_FOUND');
  });
  test('the payload changes with the next slot', async () => {
    await seedRestaurant('r1');
    const a = await user.rotateQrSlot(env.deps, 'owner1', 'r1');
    env.clock.advance(61_000);
    const b = await user.rotateQrSlot(env.deps, 'owner1', 'r1');
    assert.notEqual(a.payload, b.payload);
  });
});
