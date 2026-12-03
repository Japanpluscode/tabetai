import { Timestamp } from 'firebase-admin/firestore';
import { AppError } from '../lib/errors';
import { notify } from '../lib/notify';
import { DAY, jstMonthKey } from '../lib/time';
import { Deps, LIMITS } from './deps';
import { notifyRestaurantResult } from './restaurant';

/** Every admin action needs the `admin` sign-in claim (set with tools/set-admin.mjs). */
function need(isAdmin: boolean) {
  if (!isAdmin) throw new AppError('FORBIDDEN');
}

export async function approveRestaurant(deps: Deps, isAdmin: boolean, rid: string) {
  need(isAdmin);
  const ref = deps.db.doc(`restaurants/${rid}`);
  const s = await ref.get();
  if (!s.exists) throw new AppError('NOT_FOUND');
  if (s.get('status') !== 'pending') throw new AppError('INVALID_ARGUMENT');
  await ref.update({ status: 'approved', approvedAt: Timestamp.fromDate(deps.now()) });
  await notifyRestaurantResult(deps, s.get('ownerUid'), 'Your restaurant is live.');
  return { ok: true };
}

/** Applications waiting for a decision, with what the admin needs to check (ownership details, licence path). */
export async function listPendingRestaurants(deps: Deps, isAdmin: boolean) {
  need(isAdmin);
  const snap = await deps.db.collection('restaurants').where('status', '==', 'pending').limit(100).get();
  const items = snap.docs.map((d) => {
    const x = d.data();
    return {
      rid: d.id,
      nameJa: x.nameJa ?? '', nameEn: x.nameEn ?? '', category: x.category ?? '', address: x.address ?? '', phone: x.phone ?? '',
      lat: x.lat ?? null, lng: x.lng ?? null,
      percent: x.percent ?? 0, dayPercents: x.dayPercents ?? {}, discountDays: x.discountDays ?? [], minPurchase: x.minPurchase ?? 0,
      ownerUid: x.ownerUid ?? '',
      ownerRole: x.ownerRole ?? '', businessName: x.businessName ?? '', corporateNumber: x.corporateNumber ?? '',
      licensePath: x.licensePath ?? '',
      photos: Array.isArray(x.photos) ? x.photos : [],
    };
  });
  return { items };
}

export async function rejectRestaurant(deps: Deps, isAdmin: boolean, i: { rid: string; reason: string }) {
  need(isAdmin);
  const reason = (i.reason ?? '').trim();
  if (!reason || reason.length > 300) throw new AppError('INVALID_ARGUMENT');
  const ref = deps.db.doc(`restaurants/${i.rid}`);
  const s = await ref.get();
  if (!s.exists) throw new AppError('NOT_FOUND');
  if (s.get('status') !== 'pending') throw new AppError('INVALID_ARGUMENT');
  await ref.update({ status: 'rejected', rejectReason: reason });
  await notifyRestaurantResult(deps, s.get('ownerUid'), `Your restaurant needs changes: ${reason}`);
  return { ok: true };
}

export async function setRestaurantSuspended(deps: Deps, isAdmin: boolean, i: { rid: string; suspended: boolean }) {
  need(isAdmin);
  const ref = deps.db.doc(`restaurants/${i.rid}`);
  if (!(await ref.get()).exists) throw new AppError('NOT_FOUND');
  await ref.update({ status: i.suspended ? 'suspended' : 'approved' });
  return { ok: true };
}

export async function hideRating(deps: Deps, isAdmin: boolean, i: { visitId: string; hidden: boolean }) {
  need(isAdmin);
  const ref = deps.db.doc(`ratings/${i.visitId}`);
  if (!(await ref.get()).exists) throw new AppError('NOT_FOUND');
  await ref.update({ hidden: i.hidden === true });
  return { ok: true };
}

export async function resolveReport(deps: Deps, isAdmin: boolean, i: { reportId: string; reply: string }) {
  need(isAdmin);
  const reply = (i.reply ?? '').trim();
  if (!reply || reply.length > 500) throw new AppError('INVALID_ARGUMENT');
  const ref = deps.db.doc(`reports/${i.reportId}`);
  const s = await ref.get();
  if (!s.exists) throw new AppError('NOT_FOUND');
  await ref.update({ status: 'resolved', reply, resolvedAt: Timestamp.fromDate(deps.now()) });
  if (s.get('refNumber')) await notify(deps.db, deps.pusher, s.get('uid'), 'N17', { ref: s.get('refNumber') }, '/support', deps.now());
  return { ok: true };
}

/** A held visit (over ¥200,000, or impossible travel) is checked by an admin: approve it, or void it. */
export async function reviewHeldVisit(deps: Deps, isAdmin: boolean, i: { visitId: string; approve: boolean }) {
  need(isAdmin);
  const { db } = deps;
  const now = deps.now();
  const vref = db.doc(`visits/${i.visitId}`);
  type Notice = { uid: string; rid: string; name: string; saved: number; stampCount: number; couponExpires: Date | null };
  const held: { notice: Notice | null } = { notice: null };
  await db.runTransaction(async (tx) => {
    const s = await tx.get(vref);
    if (!s.exists) throw new AppError('NOT_FOUND');
    if (s.get('status') !== 'held') throw new AppError('INVALID_ARGUMENT');
    const v = s.data() as Record<string, any>;
    if (!i.approve) {
      tx.update(vref, { status: 'cancelled', cancelledAt: Timestamp.fromDate(now) });
      tx.set(vref.collection('audit').doc(), { actor: 'admin', action: 'held_rejected', old: { status: 'held' }, new: { status: 'cancelled' }, reason: '', at: Timestamp.fromDate(now) });
      return;
    }
    const month = jstMonthKey(now);
    const stampRef = db.doc(`stamps/${v.uid}_${v.rid}_${month}`);
    const stampSnap = v.kind === 'discount' ? await tx.get(stampRef) : null;
    const couponRef = v.kind === 'coupon' ? db.doc(`coupons/${v.couponId}`) : null;
    const couponSnap = couponRef ? await tx.get(couponRef) : null;
    if (couponSnap && couponSnap.get('status') !== 'available') throw new AppError('COUPON_INVALID');
    let stampCount = 0, couponExpires: Date | null = null, createdCouponId: string | null = null;
    if (stampSnap) {
      stampCount = ((stampSnap.get('count') as number) ?? 0) + 1;
      tx.set(stampRef, { uid: v.uid, rid: v.rid, restaurantName: v.restaurantName, month, count: stampCount, visitIds: [...((stampSnap.get('visitIds') as string[]) ?? []), i.visitId] }, { merge: true });
      if (stampCount === LIMITS.stampsForCoupon) {
        couponExpires = new Date(now.getTime() + LIMITS.couponDays * DAY);
        const cref = db.collection('coupons').doc();
        createdCouponId = cref.id;
        tx.set(cref, { uid: v.uid, rid: v.rid, restaurantName: v.restaurantName, percent: LIMITS.couponPercent, createdAt: Timestamp.fromDate(now), expiresAt: Timestamp.fromDate(couponExpires), status: 'available', usedVisitId: null });
      }
    }
    if (couponRef) tx.update(couponRef, { status: 'used', usedVisitId: i.visitId });
    tx.update(vref, { status: 'approved', approvedAt: Timestamp.fromDate(now), stamped: stampCount > 0, createdCouponId, flags: ((v.flags as string[]) ?? []).filter((f) => f !== 'impossible_travel' && f !== 'over_limit') });
    tx.set(vref.collection('audit').doc(), { actor: 'admin', action: 'held_approved', old: { status: 'held' }, new: { status: 'approved' }, reason: '', at: Timestamp.fromDate(now) });
    held.notice = { uid: v.uid, rid: v.rid, name: v.restaurantName, saved: v.discountAmount, stampCount, couponExpires };
  });
  const n = held.notice;
  if (n) {
    await notify(db, deps.pusher, n.uid, 'N1', { saved: n.saved, restaurant: n.name }, `/receipt/${i.visitId}`, now).catch(() => {});
    if (n.stampCount) await notify(db, deps.pusher, n.uid, 'N2', { n: n.stampCount, restaurant: n.name }, '/stamps', now, false).catch(() => {});
    if (n.couponExpires) await notify(db, deps.pusher, n.uid, 'N3', { restaurant: n.name, date: n.couponExpires.toISOString().slice(0, 10) }, '/coupons', now).catch(() => {});
  }
  return { ok: true, status: i.approve ? 'approved' : 'cancelled' };
}
