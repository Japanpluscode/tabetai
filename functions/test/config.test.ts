import { test, beforeEach, describe } from 'node:test';
import assert from 'node:assert/strict';
import { applyConfig, refreshConfig, resetConfigCache, runtime, DEFAULT_MODEL } from '../src/lib/config';
import { LIMITS, DEFAULT_LIMITS } from '../src/handlers/deps';
import * as scan from '../src/handlers/scan';
import * as jobs from '../src/handlers/jobs';
import { Env, bill, clearAll, code, db, makeEnv, seedRestaurant, seedUser, start, ts } from './helpers';
import { GeminiBillReader } from '../src/lib/ocr';

beforeEach(() => resetConfigCache());

describe('live config (config/app)', () => {
  test('model and limits change without a deploy; removing a key reverts it', () => {
    applyConfig({ geminiModel: 'gemini-9-flash-lite', limits: { visitsPerDay: 5, minBill: 500 } });
    assert.equal(runtime.geminiModel, 'gemini-9-flash-lite');
    assert.equal(LIMITS.visitsPerDay, 5);
    assert.equal(LIMITS.minBill, 500);
    applyConfig({ limits: { visitsPerDay: 5 } });
    assert.equal(runtime.geminiModel, DEFAULT_MODEL);
    assert.equal(LIMITS.minBill, DEFAULT_LIMITS.minBill, 'reverted');
    applyConfig(undefined);
    assert.equal(LIMITS.visitsPerDay, 3);
  });
  test('bad values are ignored, so a typo cannot break scanning', () => {
    applyConfig({ geminiModel: 'bad model/../x', limits: { visitsPerDay: 0, startsPerHour: 'ten', geofenceDefaultM: 9999, ocrMismatch: NaN, travelKm: null } });
    assert.equal(runtime.geminiModel, DEFAULT_MODEL);
    assert.deepEqual({ ...LIMITS }, { ...DEFAULT_LIMITS });
  });
  test('stamps and coupon percent cannot be changed from config (app texts depend on them)', () => {
    applyConfig({ limits: { stampsForCoupon: 2, couponPercent: 50 } });
    assert.equal(LIMITS.stampsForCoupon, 4);
    assert.equal(LIMITS.couponPercent, 25);
  });
  test('refreshConfig reads Firestore at most once a minute', async () => {
    await clearAll();
    const t0 = new Date('2026-12-02T03:00:00Z');
    await db.doc('config/app').set({ geminiModel: 'model-a' });
    await refreshConfig(db, t0);
    assert.equal(runtime.geminiModel, 'model-a');
    await db.doc('config/app').set({ geminiModel: 'model-b' });
    await refreshConfig(db, new Date(t0.getTime() + 30_000));
    assert.equal(runtime.geminiModel, 'model-a', 'cached');
    await refreshConfig(db, new Date(t0.getTime() + 61_000));
    assert.equal(runtime.geminiModel, 'model-b');
  });
  test('the Gemini reader uses the model that is current at call time', async () => {
    const urls: string[] = [];
    const r = new GeminiBillReader('K', () => runtime.geminiModel, (async (u: any) => { urls.push(String(u)); return { ok: false }; }) as any);
    await r.read(Buffer.from('x'));
    applyConfig({ geminiModel: 'next-model' });
    await r.read(Buffer.from('x'));
    assert.ok(urls[0].includes(`/models/${DEFAULT_MODEL}:`));
    assert.ok(urls[1].includes('/models/next-model:'));
  });
});

describe('a changed limit takes effect in the rules', () => {
  let env: Env;
  beforeEach(async () => {
    await clearAll();
    env = makeEnv();
    await seedUser('u1');
    await seedRestaurant('r1', { discountDays: [0, 1, 2, 3, 4, 5, 6] });
  });
  test('visitsPerDay = 1 stops a second visit the same day', async () => {
    applyConfig({ limits: { visitsPerDay: 1 } });
    await db.collection('visits').add({ uid: 'u1', rid: 'x', status: 'approved', createdAt: ts(env.clock.t), lat: 0, lng: 0 });
    const r = await scan.checkScanEligibility(env.deps, 'u1', { rid: 'r1', lat: 35.6586, lng: 139.7454, accuracy: 5, deviceId: 'dev1' } as any) as any;
    assert.equal(r.code, 'DAILY_LIMIT');
  });
  test('minBill and maxBill follow the config', async () => {
    applyConfig({ limits: { minBill: 800, maxBill: 20000 } });
    const a = await start(env);
    env.reader.total(500);
    assert.equal((await code(bill(env, a.visitId, 500))).code, 'AMOUNT_INVALID');
    env.reader.total(30000);
    const r = await bill(env, a.visitId, 30000);
    assert.equal(r.status, 'held');
  });
});

describe('single scheduler tick (runDue)', () => {
  let env: Env;
  beforeEach(async () => {
    await clearAll();
    env = makeEnv();
  });
  const tick = (iso: string) => {
    env.clock.set(iso);
    return jobs.runDue(env.deps);
  };

  test('nothing but visit expiry at 00:03; daily coupon job from 00:05, once per day', async () => {
    assert.deepEqual(await tick('2026-12-02T15:03:00Z'), []); // 00:03 JST on 3 Dec
    assert.deepEqual(await tick('2026-12-02T15:06:00Z'), ['coupons']);
    assert.deepEqual(await tick('2026-12-02T15:11:00Z'), []);
    assert.deepEqual(await tick('2026-12-03T15:06:00Z'), ['coupons']);
  });
  test('monthly task only on the 1st; weekly only Monday from 03:00', async () => {
    assert.deepEqual(await tick('2026-12-31T15:06:00Z'), ['coupons', 'pendingChanges']); // 1 Jan 00:06 JST (Friday)
    assert.ok(!(await tick('2027-01-01T15:06:00Z')).includes('pendingChanges')); // 2 Jan
    assert.ok(!(await tick('2027-01-03T15:30:00Z')).includes('photoCleanup')); // Mon 4 Jan 00:30 JST: too early
    assert.ok((await tick('2027-01-03T18:10:00Z')).includes('photoCleanup')); // Mon 4 Jan 03:10 JST
    assert.ok(!(await tick('2027-01-03T18:20:00Z')).includes('photoCleanup'));
  });
  test('reminders only between 10:00 and 20:59 (quiet hours), once a day', async () => {
    assert.ok(!(await tick('2026-12-02T00:55:00Z')).includes('reminders')); // 09:55
    assert.ok((await tick('2026-12-02T01:00:00Z')).includes('reminders')); // 10:00
    assert.ok(!(await tick('2026-12-02T02:00:00Z')).includes('reminders'));
    assert.ok(!(await tick('2026-12-03T12:30:00Z')).includes('reminders')); // 21:30: too late, not run
    assert.ok((await tick('2026-12-03T11:55:00Z')).includes('reminders')); // 20:55: still allowed
  });
  test('stamp reminder only on the 28th', async () => {
    assert.ok(!(await tick('2026-12-27T01:00:00Z')).includes('stampReminders'));
    assert.ok((await tick('2026-12-28T01:00:00Z')).includes('stampReminders'));
    assert.ok(!(await tick('2026-12-28T01:10:00Z')).includes('stampReminders'));
  });
  test('visits expire on every tick', async () => {
    await seedUser('u1');
    await seedRestaurant('r1', { discountDays: [0, 1, 2, 3, 4, 5, 6] });
    const v = await start(env);
    await tick(new Date(env.clock.t.getTime() + 20 * 60_000).toISOString());
    assert.equal((await db.doc(`visits/${v.visitId}`).get()).get('status'), 'expired');
  });
  test('a failed task is released and retried on the next tick', async () => {
    let fails = true, runs = 0;
    const tasks: jobs.DueTask[] = [{ name: 'flaky', key: () => 'k1', run: async () => { runs++; if (fails) throw new Error('boom'); } }];
    const quiet = console.error; console.error = () => {};
    try {
      assert.deepEqual(await jobs.runDue(env.deps, tasks), []);
      fails = false;
      assert.deepEqual(await jobs.runDue(env.deps, tasks), ['flaky']);
      assert.deepEqual(await jobs.runDue(env.deps, tasks), []);
    } finally { console.error = quiet; }
    assert.equal(runs, 2);
  });
  test('two ticks racing run the task only once', async () => {
    let runs = 0;
    const tasks: jobs.DueTask[] = [{ name: 'once', key: () => 'k', run: async () => { runs++; } }];
    await Promise.all([jobs.runDue(env.deps, tasks), jobs.runDue(env.deps, tasks), jobs.runDue(env.deps, tasks)]);
    assert.equal(runs, 1);
  });
});
