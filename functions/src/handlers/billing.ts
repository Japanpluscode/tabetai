import { Timestamp } from 'firebase-admin/firestore';
import { HttpsError } from 'firebase-functions/v2/https';
import { AppError } from '../lib/errors';
import { notify } from '../lib/notify';
import { Deps } from './deps';

export type SubStatus = 'active' | 'grace' | 'expired' | 'cancelled_active_until_period_end';

export interface VerifiedPurchase {
  status: SubStatus;
  plan: 'monthly' | 'yearly';
  expiresAt: Date;
  /** Stable id of the subscription at the store; links later store notifications to the user. */
  originalTransactionId: string;
}

/** Checks a receipt with Apple or Google. The real implementation needs store credentials (see TODO_FOR_YOU.md). */
export interface StoreVerifier {
  verify(input: { store: string; productId: string; receipt: string }): Promise<VerifiedPurchase>;
}

/** Default until the stores are configured: refuses everything, so nobody gets access by accident. */
export const unconfiguredVerifier: StoreVerifier = {
  async verify() {
    throw new HttpsError('failed-precondition', 'NOT_CONFIGURED', { code: 'NOT_CONFIGURED' });
  },
};

/** Store products that give a RESTAURANT its Premium plan (customer products are separate). Create these in both stores. */
export const RESTAURANT_PRODUCT_IDS = ['tabetai_restaurant_monthly', 'tabetai_restaurant_yearly'];

export async function verifyPurchase(deps: Deps, uid: string, i: { store: string; productId: string; receipt: string }) {
  if (typeof i.receipt !== 'string' || !i.receipt || typeof i.productId !== 'string') throw new AppError('INVALID_ARGUMENT');
  if (RESTAURANT_PRODUCT_IDS.includes(i.productId)) throw new AppError('INVALID_ARGUMENT');
  const p = await deps.verifier.verify({ store: String(i.store), productId: i.productId, receipt: i.receipt });
  const { db } = deps;
  await db.runTransaction(async (tx) => {
    const link = db.doc(`subscriptions/${p.originalTransactionId}`);
    const cur = await tx.get(link);
    // One store subscription belongs to one account only. Exception: it may move from an account that never
    // verified a phone (the user paid before verifying, then found their existing account) to a verified one.
    let moveFrom: string | null = null;
    if (cur.exists && cur.get('uid') !== uid) {
      const old = await tx.get(db.doc(`users/${cur.get('uid')}`));
      const newer = await tx.get(db.doc(`users/${uid}`));
      if (old.exists && old.get('phone')) throw new AppError('FORBIDDEN');
      if (!newer.get('phone')) throw new AppError('PHONE_REQUIRED');
      moveFrom = cur.get('uid') as string;
    }
    if (moveFrom) tx.set(db.doc(`users/${moveFrom}`), { subscription: { status: 'none' } }, { merge: true });
    tx.set(link, { uid, store: i.store, token: i.receipt, productId: i.productId, updatedAt: Timestamp.fromDate(deps.now()) }, { merge: true });
    tx.set(db.doc(`users/${uid}`), {
      subscription: { status: p.status, plan: p.plan, expiresAt: Timestamp.fromDate(p.expiresAt), store: i.store, originalTransactionId: p.originalTransactionId },
    }, { merge: true });
  });
  return { status: p.status, plan: p.plan, expiresAt: p.expiresAt.getTime() };
}

const PREMIUM_ON: SubStatus[] = ['active', 'grace', 'cancelled_active_until_period_end'];

/** A restaurant owner bought Premium in the store. The owner's (single) restaurant gets `plan: premium` while the subscription is live. */
export async function verifyRestaurantPurchase(deps: Deps, uid: string, i: { store: string; productId: string; receipt: string }) {
  if (typeof i.receipt !== 'string' || !i.receipt || !RESTAURANT_PRODUCT_IDS.includes(i.productId)) throw new AppError('INVALID_ARGUMENT');
  const { db } = deps;
  const mine = await db.collection('restaurants').where('ownerUid', '==', uid).limit(1).get();
  if (mine.empty) throw new AppError('NOT_FOUND');
  const rref = mine.docs[0].ref;
  const p = await deps.verifier.verify({ store: String(i.store), productId: i.productId, receipt: i.receipt });
  await db.runTransaction(async (tx) => {
    const link = db.doc(`subscriptions/${p.originalTransactionId}`);
    const cur = await tx.get(link);
    if (cur.exists && cur.get('rid') !== rref.id) throw new AppError('FORBIDDEN');
    tx.set(link, { rid: rref.id, uid, store: i.store, token: i.receipt, productId: i.productId, updatedAt: Timestamp.fromDate(deps.now()) }, { merge: true });
    tx.update(rref, {
      plan: PREMIUM_ON.includes(p.status) ? 'premium' : 'free',
      premium: { status: p.status, plan: p.plan, expiresAt: Timestamp.fromDate(p.expiresAt), store: i.store, originalTransactionId: p.originalTransactionId },
    });
  });
  return { status: p.status, plan: p.plan, expiresAt: p.expiresAt.getTime() };
}

/** Store server notification (App Store v2 / Google RTDN), already authenticated by the caller. */
export async function applyStoreEvent(
  deps: Deps, e: { originalTransactionId: string; status: SubStatus; expiresAt: Date },
): Promise<{ applied: boolean }> {
  const { db } = deps;
  const link = await db.doc(`subscriptions/${e.originalTransactionId}`).get();
  if (!link.exists) return { applied: false };
  if (link.get('rid')) {
    await db.doc(`restaurants/${link.get('rid')}`).set({
      plan: PREMIUM_ON.includes(e.status) ? 'premium' : 'free',
      premium: { status: e.status, expiresAt: Timestamp.fromDate(e.expiresAt) },
    }, { merge: true });
    return { applied: true };
  }
  const uid = link.get('uid') as string;
  const now = deps.now();
  await db.doc(`users/${uid}`).set({ subscription: { status: e.status, expiresAt: Timestamp.fromDate(e.expiresAt) } }, { merge: true });
  if (e.status === 'grace') await notify(db, deps.pusher, uid, 'N15', {}, '/profile', now);
  if (e.status === 'expired') await notify(db, deps.pusher, uid, 'N16', {}, '/profile', now, false);
  return { applied: true };
}

/**
 * Google Play real-time notification (a Pub/Sub message): re-reads the subscription from Google and applies it.
 * Also used by the daily check below. Unknown tokens are ignored.
 */
export async function recheckByToken(deps: Deps, token: string, productId: string): Promise<{ applied: boolean }> {
  const { db } = deps;
  let p: VerifiedPurchase;
  try {
    p = await deps.verifier.verify({ store: 'google_play', productId, receipt: token });
  } catch (e) {
    // Google no longer knows the token (very old / refunded): treat as expired.
    if (e instanceof AppError && e.appCode === 'INVALID_ARGUMENT') {
      const id = (await db.collection('subscriptions').where('token', '==', token).limit(1).get()).docs[0]?.id;
      return id ? applyStoreEvent(deps, { originalTransactionId: id, status: 'expired', expiresAt: deps.now() }) : { applied: false };
    }
    throw e;
  }
  return applyStoreEvent(deps, { originalTransactionId: p.originalTransactionId, status: p.status, expiresAt: p.expiresAt });
}

export async function handlePlayNotification(deps: Deps, message: unknown): Promise<{ applied: boolean }> {
  const m = (message ?? {}) as { subscriptionNotification?: { purchaseToken?: string; subscriptionId?: string } };
  const n = m.subscriptionNotification;
  if (!n || typeof n.purchaseToken !== 'string' || typeof n.subscriptionId !== 'string') return { applied: false };
  return recheckByToken(deps, n.purchaseToken, n.subscriptionId);
}

/** Daily safety net (a missed notification must not leave a lapsed plan on): re-check subscriptions whose end date has passed. */
export async function recheckLapsed(deps: Deps): Promise<number> {
  const now = deps.now();
  const q = await deps.db.collection('users').where('subscription.expiresAt', '<=', Timestamp.fromDate(now)).limit(200).get();
  let n = 0;
  for (const u of q.docs) {
    const sub = (u.get('subscription') ?? {}) as { status?: string; originalTransactionId?: string };
    if (!sub.originalTransactionId || !['active', 'grace', 'cancelled_active_until_period_end'].includes(String(sub.status))) continue;
    const link = await deps.db.doc(`subscriptions/${sub.originalTransactionId}`).get();
    const token = link.get('token') as string | undefined;
    const productId = link.get('productId') as string | undefined;
    if (!token || !productId) continue;
    try {
      await recheckByToken(deps, token, productId);
      n++;
    } catch {
      // Google unreachable: try again tomorrow
    }
  }
  return n;
}
