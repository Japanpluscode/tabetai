import { test, describe, beforeEach } from 'node:test';
import assert from 'node:assert/strict';
import { clearAll, db, makeEnv, seedUser, Env, ts, NOON_JST } from './helpers';
import { GooglePlayVerifier, mapPlayState, parsePlaySubscription, storeRouter } from '../src/lib/play';
import { handlePlayNotification, recheckLapsed, unconfiguredVerifier, verifyPurchase } from '../src/handlers/billing';

const DAY = 86_400_000;
const iso = (ms: number) => new Date(ms).toISOString();

function fakeFetch(status: number, body: unknown, calls: string[] = []): typeof fetch {
  return (async (url: string) => {
    calls.push(String(url));
    return { status, ok: status >= 200 && status < 300, json: async () => body } as Response;
  }) as unknown as typeof fetch;
}
const google = (status: number, body: unknown, calls: string[] = []) => new GooglePlayVerifier(async () => 'tok', fakeFetch(status, body, calls));
const live = (state: string, expiry: number, productId = 'tabetai_monthly') => ({ subscriptionState: state, lineItems: [{ productId, expiryTime: iso(expiry) }] });

let env: Env;
beforeEach(async () => {
  await clearAll();
  env = makeEnv();
  await seedUser('u1', { subscription: { status: 'none' }, phone: '+819012345678' });
});

describe('Google Play states', () => {
  test('mapping', () => {
    assert.equal(mapPlayState('SUBSCRIPTION_STATE_ACTIVE'), 'active');
    assert.equal(mapPlayState('SUBSCRIPTION_STATE_IN_GRACE_PERIOD'), 'grace');
    assert.equal(mapPlayState('SUBSCRIPTION_STATE_CANCELED'), 'cancelled_active_until_period_end');
    for (const s of ['SUBSCRIPTION_STATE_EXPIRED', 'SUBSCRIPTION_STATE_ON_HOLD', 'SUBSCRIPTION_STATE_PAUSED', 'SUBSCRIPTION_STATE_PENDING', undefined]) assert.equal(mapPlayState(s as any), 'expired');
  });
  test('parse: needs the right product and a valid date', () => {
    const t = NOON_JST.getTime() + 30 * DAY;
    const p = parsePlaySubscription(live('SUBSCRIPTION_STATE_ACTIVE', t, 'tabetai_yearly'), 'abc', 'tabetai_yearly')!;
    assert.equal(p.plan, 'yearly');
    assert.equal(p.expiresAt.getTime(), t);
    assert.match(p.originalTransactionId, /^gp_[0-9a-f]{32}$/);
    assert.equal(parsePlaySubscription(live('SUBSCRIPTION_STATE_ACTIVE', t), 'abc', 'tabetai_yearly'), null);
    assert.equal(parsePlaySubscription({ lineItems: [{ productId: 'x', expiryTime: 'nope' }] }, 'abc', 'x'), null);
    assert.equal(parsePlaySubscription(null, 'abc', 'x'), null);
  });
});

describe('GooglePlayVerifier', () => {
  const t = NOON_JST.getTime() + 30 * DAY;
  test('asks the Play API for this package and token', async () => {
    const calls: string[] = [];
    const p = await google(200, live('SUBSCRIPTION_STATE_ACTIVE', t), calls).verify({ store: 'google_play', productId: 'tabetai_monthly', receipt: 'tok/1' });
    assert.equal(p.status, 'active');
    assert.match(calls[0], /applications\/com\.tabetaiapp\.app\/purchases\/subscriptionsv2\/tokens\/tok%2F1$/);
  });
  test('unknown token, no access, other failure', async () => {
    await assert.rejects(google(404, {}).verify({ store: 'google_play', productId: 'p', receipt: 'x' }), (e: any) => e.appCode === 'INVALID_ARGUMENT');
    await assert.rejects(google(403, {}).verify({ store: 'google_play', productId: 'p', receipt: 'x' }), (e: any) => e.message === 'NOT_CONFIGURED');
    await assert.rejects(google(500, {}).verify({ store: 'google_play', productId: 'p', receipt: 'x' }), (e: any) => e.appCode === 'GENERIC');
  });
  test('router: Google goes to Google, Apple is refused until it is set up', async () => {
    const r = storeRouter(google(200, live('SUBSCRIPTION_STATE_ACTIVE', t)), unconfiguredVerifier);
    assert.equal((await r.verify({ store: 'google_play', productId: 'tabetai_monthly', receipt: 'x' })).status, 'active');
    await assert.rejects(r.verify({ store: 'app_store', productId: 'tabetai_monthly', receipt: 'x' }), (e: any) => e.message === 'NOT_CONFIGURED');
  });
});

describe('renewals, cancellations and the daily safety net', () => {
  const t = NOON_JST.getTime();
  async function subscribe(token: string, expiry: number) {
    env.deps.verifier = google(200, live('SUBSCRIPTION_STATE_ACTIVE', expiry));
    await verifyPurchase(env.deps, 'u1', { store: 'google_play', productId: 'tabetai_monthly', receipt: token });
  }
  test('a purchase stores the token and gives access', async () => {
    await subscribe('tokA', t + 10 * DAY);
    assert.equal((await db.doc('users/u1').get()).get('subscription.status'), 'active');
    const link = (await db.collection('subscriptions').get()).docs[0];
    assert.equal(link.get('token'), 'tokA');
  });
  test('a Play notification re-reads Google: cancelled keeps access until the end, expired removes it', async () => {
    await subscribe('tokA', t + 10 * DAY);
    env.deps.verifier = google(200, live('SUBSCRIPTION_STATE_CANCELED', t + 10 * DAY));
    await handlePlayNotification(env.deps, { subscriptionNotification: { purchaseToken: 'tokA', subscriptionId: 'tabetai_monthly' } });
    assert.equal((await db.doc('users/u1').get()).get('subscription.status'), 'cancelled_active_until_period_end');
    env.deps.verifier = google(200, live('SUBSCRIPTION_STATE_EXPIRED', t - DAY));
    await handlePlayNotification(env.deps, { subscriptionNotification: { purchaseToken: 'tokA', subscriptionId: 'tabetai_monthly' } });
    assert.equal((await db.doc('users/u1').get()).get('subscription.status'), 'expired');
  });
  test('garbage notifications are ignored', async () => {
    assert.deepEqual(await handlePlayNotification(env.deps, { testNotification: {} }), { applied: false });
    assert.deepEqual(await handlePlayNotification(env.deps, null), { applied: false });
  });
  test('daily check: a lapsed plan whose notification was missed is expired, a renewed one is kept', async () => {
    await subscribe('tokA', t - 2 * DAY);
    await seedUser('u2', { subscription: { status: 'none' }, phone: '+819099998888' });
    env.deps.verifier = google(200, live('SUBSCRIPTION_STATE_ACTIVE', t - 2 * DAY));
    await verifyPurchase(env.deps, 'u2', { store: 'google_play', productId: 'tabetai_monthly', receipt: 'tokB' });
    // Google says: A expired, B was renewed.
    env.deps.verifier = {
      async verify(i) {
        return i.receipt === 'tokA'
          ? google(200, live('SUBSCRIPTION_STATE_EXPIRED', t - 2 * DAY)).verify(i)
          : google(200, live('SUBSCRIPTION_STATE_ACTIVE', t + 20 * DAY)).verify(i);
      },
    };
    assert.equal(await recheckLapsed(env.deps), 2);
    assert.equal((await db.doc('users/u1').get()).get('subscription.status'), 'expired');
    assert.equal((await db.doc('users/u2').get()).get('subscription.status'), 'active');
  });
  test('daily check: Google does not know the token any more -> expired', async () => {
    await subscribe('tokA', t - 2 * DAY);
    env.deps.verifier = google(404, {});
    await recheckLapsed(env.deps);
    assert.equal((await db.doc('users/u1').get()).get('subscription.status'), 'expired');
  });
});
