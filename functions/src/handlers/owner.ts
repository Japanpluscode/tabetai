import { cleanDiscount, percentOn } from '../lib/discount';
import { FieldValue, Firestore, Timestamp, Transaction } from 'firebase-admin/firestore';
import { AppError } from '../lib/errors';
import { discountFor } from '../lib/money';
import { notify } from '../lib/notify';
import { jstDateToInstant, jstFirstOfMonth, jstMonthKey } from '../lib/time';
import { Deps, LIMITS } from './deps';

export const PERCENTS = [15, 18, 20, 22, 25];
export const MIN_PURCHASES = [500, 1000];

/** Owner, or staff with the manager role (blueprint 7.9). */
export async function canManage(db: Firestore, uid: string, rid: string): Promise<boolean> {
  const r = await db.doc(`restaurants/${rid}`).get();
  if (!r.exists) return false;
  if (r.get('ownerUid') === uid) return true;
  return (await db.doc(`restaurants/${rid}/staff/${uid}`).get()).get('role') === 'manager';
}

const cleanReason = (s: unknown) => {
  const t = typeof s === 'string' ? s.trim() : '';
  if (!t || t.length > 200) throw new AppError('INVALID_ARGUMENT');
  return t;
};

async function loadVisit(deps: Deps, uid: string, visitId: string) {
  const ref = deps.db.doc(`visits/${visitId}`);
  const s = await ref.get();
  if (!s.exists) throw new AppError('NOT_FOUND');
  const v = s.data() as Record<string, any>;
  if (!(await canManage(deps.db, uid, v.rid))) throw new AppError('FORBIDDEN');
  if (v.status !== 'approved' && v.status !== 'edited') throw new AppError('INVALID_ARGUMENT');
  return { ref, v };
}

/** Takes one stamp away (and revokes the coupon that stamp created, if still unused). Call inside a transaction, after all reads. */
function stampRemoval(tx: Transaction, deps: Deps, v: Record<string, any>, stampSnap: FirebaseFirestore.DocumentSnapshot, couponSnap: FirebaseFirestore.DocumentSnapshot | null, visitId: string) {
  if (stampSnap.exists) {
    const ids = ((stampSnap.get('visitIds') as string[]) ?? []).filter((x) => x !== visitId);
    tx.update(stampSnap.ref, { count: Math.max(0, ((stampSnap.get('count') as number) ?? 1) - 1), visitIds: ids });
  }
  if (couponSnap?.exists && couponSnap.get('status') === 'available') tx.update(couponSnap.ref, { status: 'revoked' });
}

async function readStampParts(tx: Transaction, deps: Deps, v: Record<string, any>) {
  const { db } = deps;
  const month = jstMonthKey(((v.approvedAt ?? v.createdAt) as Timestamp).toDate());
  const stamp = v.stamped ? await tx.get(db.doc(`stamps/${v.uid}_${v.rid}_${month}`)) : null;
  const coupon = v.stamped && v.createdCouponId ? await tx.get(db.doc(`coupons/${v.createdCouponId}`)) : null;
  return { stamp, coupon };
}

/** Restaurant corrects a wrong amount. Below the minimum, the discount and the stamp are removed (B13). */
export async function editVisitAmount(deps: Deps, uid: string, i: { visitId: string; newAmount: number; reason: string }) {
  const reason = cleanReason(i.reason);
  if (!Number.isInteger(i.newAmount) || i.newAmount < LIMITS.minBill || i.newAmount > LIMITS.maxBill) throw new AppError('AMOUNT_INVALID');
  const { ref, v } = await loadVisit(deps, uid, i.visitId);
  if (i.newAmount === v.billTotal) throw new AppError('INVALID_ARGUMENT');
  const now = deps.now();
  const belowMin = i.newAmount < (v.minPurchase as number);

  await deps.db.runTransaction(async (tx) => {
    const cur = await tx.get(ref);
    if (cur.get('status') !== 'approved' && cur.get('status') !== 'edited') throw new AppError('INVALID_ARGUMENT');
    const parts = await readStampParts(tx, deps, cur.data()!);
    const { discountAmount, payable } = belowMin ? { discountAmount: 0, payable: i.newAmount } : discountFor(i.newAmount, v.percent);
    const removeStamp = belowMin && cur.get('stamped') === true;
    tx.update(ref, { status: 'edited', needsReview: false, billTotal: i.newAmount, discountAmount, payable, ...(removeStamp ? { stamped: false } : {}), editedAt: Timestamp.fromDate(now) });
    tx.set(ref.collection('audit').doc(), { actor: uid, action: 'edit', old: { billTotal: v.billTotal, discountAmount: v.discountAmount }, new: { billTotal: i.newAmount, discountAmount }, reason, at: Timestamp.fromDate(now) });
    if (removeStamp && parts.stamp) stampRemoval(tx, deps, v, parts.stamp, parts.coupon, i.visitId);
  });

  const reasonText = belowMin ? ` Reason: below the minimum purchase.` : ` Reason: ${reason}`;
  await notify(deps.db, deps.pusher, v.uid, 'N9', { restaurant: v.restaurantName, amount: i.newAmount, reasonText }, `/receipt/${i.visitId}`, now).catch(() => {});
  return { ok: true, status: 'edited', billTotal: i.newAmount };
}

/** The bill photo of a visit, for the restaurant to check the amount. Null when there is none (typed-in amount) or it is gone. */
export async function getBillPhoto(deps: Deps, uid: string, i: { visitId: string }) {
  const s = await deps.db.doc(`visits/${i.visitId}`).get();
  if (!s.exists) throw new AppError('NOT_FOUND');
  if (!(await canManage(deps.db, uid, s.get('rid')))) throw new AppError('FORBIDDEN');
  const path = s.get('billPath') as string | undefined;
  if (!path) return { photo: null };
  try {
    return { photo: (await deps.bills.read(path)).toString('base64') };
  } catch {
    return { photo: null };
  }
}

/** Restaurant confirms the amount is right: the "needs review" mark and the flags are cleared. */
export async function confirmVisit(deps: Deps, uid: string, i: { visitId: string }) {
  const { ref, v } = await loadVisit(deps, uid, i.visitId);
  const now = deps.now();
  await deps.db.runTransaction(async (tx) => {
    const cur = await tx.get(ref);
    if (cur.get('status') !== 'approved' && cur.get('status') !== 'edited') throw new AppError('INVALID_ARGUMENT');
    tx.update(ref, { needsReview: false, flags: [], confirmedAt: Timestamp.fromDate(now) });
    tx.set(ref.collection('audit').doc(), { actor: uid, action: 'confirm', old: { flags: v.flags ?? [] }, new: { flags: [] }, at: Timestamp.fromDate(now) });
  });
  return { ok: true };
}

/** Restaurant voids a visit: the stamp is removed, and so is the coupon it caused if still unused. */
export async function cancelVisit(deps: Deps, uid: string, i: { visitId: string; reason: string }) {
  const reason = cleanReason(i.reason);
  const { ref, v } = await loadVisit(deps, uid, i.visitId);
  const now = deps.now();
  await deps.db.runTransaction(async (tx) => {
    const cur = await tx.get(ref);
    if (cur.get('status') !== 'approved' && cur.get('status') !== 'edited') throw new AppError('INVALID_ARGUMENT');
    const parts = await readStampParts(tx, deps, cur.data()!);
    tx.update(ref, { status: 'cancelled', stamped: false, cancelledAt: Timestamp.fromDate(now) });
    tx.set(ref.collection('audit').doc(), { actor: uid, action: 'cancel', old: { status: v.status, billTotal: v.billTotal }, new: { status: 'cancelled' }, reason, at: Timestamp.fromDate(now) });
    if (cur.get('stamped') === true && parts.stamp) stampRemoval(tx, deps, v, parts.stamp, parts.coupon, i.visitId);
  });
  await notify(deps.db, deps.pusher, v.uid, 'N10', { restaurant: v.restaurantName, reason }, `/receipt/${i.visitId}`, now).catch(() => {});
  return { ok: true, status: 'cancelled' };
}

/**
 * Owner schedules a new discount (two days, each with its own percent, and the minimum purchase).
 * It starts on the 1st of next month, or later if the last change is still locked: after a change starts,
 * the next one can start 2 months later at the earliest. A scheduled change can be edited or cancelled until the day before it starts.
 */
export async function scheduleDiscountChange(deps: Deps, uid: string, i: { rid: string; percent?: number; dayPercents?: unknown; days: number[]; minPurchase?: number }) {
  const { db } = deps;
  const now = deps.now();
  const ref = db.doc(`restaurants/${i.rid}`);
  const s = await ref.get();
  if (!s.exists) throw new AppError('NOT_FOUND');
  if (s.get('ownerUid') !== uid) throw new AppError('FORBIDDEN');

  const days = Array.isArray(i.days) ? [...new Set(i.days.map(Number))].sort((a, b) => a - b) : [];
  const minPurchase = i.minPurchase ?? (s.get('minPurchase') as number);
  if (days.length !== 2 || days.some((d) => !Number.isInteger(d) || d < 0 || d > 6) || !MIN_PURCHASES.includes(minPurchase)) {
    throw new AppError('INVALID_ARGUMENT');
  }
  const hrs = (s.get('hours') ?? {}) as Record<string, unknown[]>;
  if (Object.keys(hrs).length > 0 && days.some((d) => !((hrs[String(d)]?.length ?? 0) > 0))) throw new AppError('DAY_CLOSED');
  const disc = cleanDiscount(days, i.percent, i.dayPercents, PERCENTS);
  const cur = ((s.get('discountDays') as number[]) ?? []).map(Number).sort((a, b) => a - b);
  const curPct = JSON.stringify(Object.fromEntries(cur.map((d) => [String(d), percentOn(s.data() ?? {}, d)])));
  if (JSON.stringify(disc.dayPercents) === curPct && minPurchase === s.get('minPurchase') && cur.join() === days.join()) throw new AppError('INVALID_ARGUMENT');

  // The last change that really started (while one is waiting, that is the one stored aside).
  const pending = s.get('pendingChange');
  const base = (pending ? s.get('prevDiscountChangeAt') : s.get('lastDiscountChangeAt')) as Timestamp | undefined | null;
  const nextMonth = jstFirstOfMonth(now, 1);
  const lockEnd = base ? jstFirstOfMonth(base.toDate(), 2) : nextMonth;
  const effectiveOn = lockEnd > nextMonth ? lockEnd : nextMonth;
  await ref.update({
    pendingChange: { percent: disc.percent, dayPercents: disc.dayPercents, days, minPurchase, effectiveOn },
    lastDiscountChangeAt: Timestamp.fromDate(jstDateToInstant(effectiveOn)),
    prevDiscountChangeAt: base ?? FieldValue.delete(),
  });
  return { effectiveOn };
}

/** Owner cancels the scheduled change (before it starts). The old discount simply goes on. */
export async function cancelDiscountChange(deps: Deps, uid: string, i: { rid: string }) {
  const ref = deps.db.doc(`restaurants/${i.rid}`);
  const s = await ref.get();
  if (!s.exists) throw new AppError('NOT_FOUND');
  if (s.get('ownerUid') !== uid) throw new AppError('FORBIDDEN');
  if (!s.get('pendingChange')) throw new AppError('INVALID_ARGUMENT');
  const prev = s.get('prevDiscountChangeAt') as Timestamp | undefined | null;
  await ref.update({
    pendingChange: FieldValue.delete(),
    lastDiscountChangeAt: prev ?? FieldValue.delete(),
    prevDiscountChangeAt: FieldValue.delete(),
  });
  return { ok: true };
}

export { FieldValue };
