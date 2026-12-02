import { test, beforeEach, describe } from 'node:test';
import assert from 'node:assert/strict';
import { applyConfig, resetConfigCache } from '../src/lib/config';
import * as device from '../src/handlers/device';
import * as scan from '../src/handlers/scan';
import * as user from '../src/handlers/user';
import { Env, bill, clearAll, code, db, makeEnv, nearTower, seedRestaurant, seedUser, start } from './helpers';

let env: Env;
const PHONE = '+819012345678';
beforeEach(async () => {
  resetConfigCache();
  await clearAll();
  env = makeEnv();
  await seedUser('u1', { phone: PHONE, trustedDeviceIds: ['dev1'], trustedDevices: [{ id: 'dev1', at: 1 }] });
  await seedRestaurant('r1', { discountDays: [0, 1, 2, 3, 4, 5, 6] });
});
const nowSec = () => env.clock.t.getTime() / 1000;
const phoneToken = (o: Partial<device.TokenInfo> = {}): device.TokenInfo => ({ phone: PHONE, authTime: nowSec() - 30, provider: 'phone', ...o });
const trusted = async () => ((await db.doc('users/u1').get()).get('trustedDeviceIds') as string[]) ?? [];

describe('a new phone must prove it with an SMS code', () => {
  test('the trusted phone scans; an unknown phone is refused (DEVICE_NOT_TRUSTED)', async () => {
    const ok = await scan.checkScanEligibility(env.deps, 'u1', { rid: 'r1', ...nearTower } as any) as any;
    assert.equal(ok.ok, true);
    const other = await scan.checkScanEligibility(env.deps, 'u1', { rid: 'r1', ...nearTower, deviceId: 'friend-phone-1' } as any) as any;
    assert.equal(other.code, 'DEVICE_NOT_TRUSTED');
    const noId = await scan.checkScanEligibility(env.deps, 'u1', { rid: 'r1', ...nearTower, deviceId: undefined } as any) as any;
    assert.equal(noId.code, 'DEVICE_NOT_TRUSTED');
  });
  test('startVisit refuses an untrusted phone, so a modified app cannot skip the screen', async () => {
    const c = await code(scan.startVisit(env.deps, 'u1', { rid: 'r1', ...nearTower, deviceId: 'friend-phone-1', qrToken: 'x' } as any));
    assert.equal(c.code, 'DEVICE_NOT_TRUSTED');
    assert.equal((await db.collection('visits').get()).size, 0);
  });
  test('the right password is not enough: email, Google and Apple sign-ins cannot trust a phone', async () => {
    for (const provider of ['password', 'google.com', 'apple.com']) {
      assert.equal((await code(device.confirmDevice(env.deps, 'u1', 'friend-phone-1', phoneToken({ provider })))).code, 'REAUTH_REQUIRED', provider);
    }
    assert.deepEqual(await trusted(), ['dev1']);
  });
  test('an SMS sign-in for the account\'s own number trusts the phone', async () => {
    assert.deepEqual(await device.confirmDevice(env.deps, 'u1', 'new-phone-12345', phoneToken()), { ok: true });
    assert.deepEqual(await trusted(), ['new-phone-12345']);
    const r = await scan.checkScanEligibility(env.deps, 'u1', { rid: 'r1', ...nearTower, deviceId: 'new-phone-12345' } as any) as any;
    assert.equal(r.ok, true);
  });
  test('a phone sign-in for ANOTHER number, or an old sign-in, does not count', async () => {
    assert.equal((await code(device.confirmDevice(env.deps, 'u1', 'new-phone-12345', phoneToken({ phone: '+819099999999' })))).code, 'REAUTH_REQUIRED');
    assert.equal((await code(device.confirmDevice(env.deps, 'u1', 'new-phone-12345', phoneToken({ authTime: nowSec() - 400 })))).code, 'REAUTH_REQUIRED');
    assert.equal((await code(device.confirmDevice(env.deps, 'u1', 'new-phone-12345', phoneToken({ authTime: undefined })))).code, 'REAUTH_REQUIRED');
    assert.equal((await code(device.confirmDevice(env.deps, 'u1', 'new-phone-12345', phoneToken({ authTime: nowSec() + 3600 })))).code, 'REAUTH_REQUIRED');
    assert.equal((await code(device.confirmDevice(env.deps, 'u1', 'new-phone-12345', {}))).code, 'REAUTH_REQUIRED');
    assert.deepEqual(await trusted(), ['dev1']);
  });
  test('needs a real device id and a profile with a phone', async () => {
    for (const bad of [undefined, '', 'short', 'x'.repeat(101), 42]) {
      assert.equal((await code(device.confirmDevice(env.deps, 'u1', bad, phoneToken()))).code, 'INVALID_ARGUMENT', String(bad));
    }
    await seedUser('nophone', { phone: '' });
    assert.equal((await code(device.confirmDevice(env.deps, 'nophone', 'new-phone-12345', phoneToken()))).code, 'PHONE_REQUIRED');
    assert.equal((await code(device.confirmDevice(env.deps, 'ghost', 'new-phone-12345', phoneToken()))).code, 'NOT_REGISTERED');
  });
});

describe('handing the login over means a new code every time', () => {
  test('only the newest trusted phone stays (default 1): the old phone is locked out again', async () => {
    await device.confirmDevice(env.deps, 'u1', 'friend-phone-1', phoneToken());
    assert.deepEqual(await trusted(), ['friend-phone-1']);
    const owner = await scan.checkScanEligibility(env.deps, 'u1', { rid: 'r1', ...nearTower, deviceId: 'dev1' } as any) as any;
    assert.equal(owner.code, 'DEVICE_NOT_TRUSTED', 'the owner now needs a code to get back in');
    env.clock.advance(60_000);
    await device.confirmDevice(env.deps, 'u1', 'owner-phone-0001', phoneToken({ authTime: (env.clock.t.getTime() - 5_000) / 1000 }));
    assert.deepEqual(await trusted(), ['owner-phone-0001']);
  });
  test('the limit can be raised in config (for people with a phone and a tablet)', async () => {
    applyConfig({ limits: { maxTrustedDevices: 2 } });
    await device.confirmDevice(env.deps, 'u1', 'tablet-0001', phoneToken());
    assert.deepEqual((await trusted()).sort(), ['dev1', 'tablet-0001']);
    env.clock.advance(60_000);
    await device.confirmDevice(env.deps, 'u1', 'third-phone', phoneToken({ authTime: (env.clock.t.getTime() - 5_000) / 1000 }));
    assert.equal((await trusted()).length, 2);
    assert.ok(!(await trusted()).includes('dev1'), 'the oldest one was dropped');
  });
  test('confirming the same phone again keeps it (and refreshes it)', async () => {
    await device.confirmDevice(env.deps, 'u1', 'same-phone-0001', phoneToken());
    await device.confirmDevice(env.deps, 'u1', 'same-phone-0001', phoneToken());
    assert.deepEqual(await trusted(), ['same-phone-0001']);
  });
});

describe('the first trusted phone', () => {
  test('completePhone (after payment) trusts the phone that verified the number', async () => {
    await user.registerUser(env.deps, 'new1', undefined, { name: 'Mika' });
    await user.completePhone(env.deps, 'new1', '+819011110000', 'mika-phone-1');
    const u = (await db.doc('users/new1').get()).data()!;
    assert.deepEqual(u.trustedDeviceIds, ['mika-phone-1']);
    assert.equal(u.phone, '+819011110000');
  });
  test('without a device id the phone is stored but nothing is trusted', async () => {
    await user.registerUser(env.deps, 'new1', undefined, { name: 'Mika' });
    await user.completePhone(env.deps, 'new1', '+819011110000');
    assert.equal((await db.doc('users/new1').get()).get('trustedDeviceIds'), undefined);
  });
  test('a full visit works on the trusted phone', async () => {
    env.reader.total(2000);
    const v = await start(env);
    assert.equal((await bill(env, v.visitId, 2000)).status, 'approved');
  });
});
