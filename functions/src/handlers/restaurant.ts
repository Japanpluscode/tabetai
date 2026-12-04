import { Timestamp } from 'firebase-admin/firestore';
import { AppError } from '../lib/errors';
import { notify } from '../lib/notify';
import { cleanDiscount } from '../lib/discount';
import { Deps } from './deps';
import { MIN_PURCHASES, PERCENTS, canManage } from './owner';

const str = (v: unknown, max: number, required = false) => {
  const t = typeof v === 'string' ? v.trim() : '';
  if ((required && !t) || t.length > max) throw new AppError('INVALID_ARGUMENT');
  return t;
};

type Hours = Record<string, { open: string; close: string }[]>;
/** True when the restaurant has opening hours on that weekday (0 = Sunday). */
export const isOpenDay = (hours: Hours, d: number) => (hours[String(d)]?.length ?? 0) > 0;

/** Hours: keys "0".."6" (0 = Sunday), each a list of {open, close} as "HH:MM". Missing day = closed. */
export function cleanHours(h: unknown): Hours {
  if (h === undefined || h === null) return {};
  if (typeof h !== 'object' || Array.isArray(h)) throw new AppError('INVALID_ARGUMENT');
  const out: Hours = {};
  for (const [k, ranges] of Object.entries(h as Record<string, unknown>)) {
    if (!/^[0-6]$/.test(k) || !Array.isArray(ranges) || ranges.length > 3) throw new AppError('INVALID_ARGUMENT');
    out[k] = ranges.map((r) => {
      const o = (r as any)?.open, c = (r as any)?.close;
      if (!/^([01]\d|2[0-3]):[0-5]\d$/.test(o) || !/^([01]\d|2[0-3]):[0-5]\d$/.test(c) || o === c) throw new AppError('INVALID_ARGUMENT');
      return { open: o, close: c };
    });
  }
  return out;
}

export interface RegisterRestaurantInput {
  nameJa: string; nameEn?: string; category: string; address: string; phone?: string; lat: number; lng: number;
  radiusM?: number; hours?: unknown; percent?: number; dayPercents?: unknown; days: number[]; minPurchase?: number;
  cuisines?: string[]; priceRange?: number; website?: string; description?: string; postalCode?: string; prefecture?: string; city?: string;
  street?: string; building?: string; station?: string; pinConfirmed?: boolean;
}

/** Owner applies; the restaurant stays hidden (status pending) until an admin approves it. */
export async function registerRestaurant(deps: Deps, uid: string, i: RegisterRestaurantInput) {
  const { db } = deps;
  const now = deps.now();
  const user = await db.doc(`users/${uid}`).get();
  if (!user.exists) throw new AppError('NOT_REGISTERED');
  if (!user.get('phone')) throw new AppError('PHONE_REQUIRED');
  const days = Array.isArray(i.days) ? [...new Set(i.days.map(Number))].sort((a, b) => a - b) : [];
  const minPurchase = i.minPurchase ?? 1000;
  const radiusM = i.radiusM ?? 50;
  if (days.length !== 2 || days.some((d) => !Number.isInteger(d) || d < 0 || d > 6)
    || !MIN_PURCHASES.includes(minPurchase) || !(radiusM >= 30 && radiusM <= 100)
    || !(i.lat >= 20 && i.lat <= 46 && i.lng >= 122 && i.lng <= 154)) throw new AppError('INVALID_ARGUMENT');
  const hoursClean = cleanHours(i.hours);
  if (days.some((d) => !isOpenDay(hoursClean, d))) throw new AppError('DAY_CLOSED');
  const disc = cleanDiscount(days, i.percent, i.dayPercents, PERCENTS);
  const cuisines = Array.isArray(i.cuisines) ? [...new Set(i.cuisines.map((c) => str(c, 30, true)))] : [];
  if (cuisines.length > 3) throw new AppError('INVALID_ARGUMENT');
  const priceRange = i.priceRange === undefined ? 2 : Number(i.priceRange);
  if (![1, 2, 3].includes(priceRange)) throw new AppError('INVALID_ARGUMENT');
  const data = {
    cuisines, priceRange, website: str(i.website, 200), description: str(i.description, 500), postalCode: str(i.postalCode, 10),
    prefecture: str(i.prefecture, 40), city: str(i.city, 60), street: str(i.street, 100), building: str(i.building, 100), station: str(i.station, 60),
    pinConfirmed: i.pinConfirmed === true,
    nameJa: str(i.nameJa, 60, true), nameEn: str(i.nameEn, 60), category: str(i.category, 30, true), address: str(i.address, 200, true),
    phone: str(i.phone, 30), lat: i.lat, lng: i.lng, radiusM, hours: cleanHours(i.hours), percent: disc.percent, dayPercents: disc.dayPercents, discountDays: days, minPurchase,
  };
  const existing = await db.collection('restaurants').where('ownerUid', '==', uid).limit(1).get();
  if (!existing.empty) throw new AppError('ALREADY_REGISTERED');
  const ref = db.collection('restaurants').doc();
  await db.runTransaction(async (tx) => {
    tx.set(ref, { ...data, ownerUid: uid, status: 'pending', plan: 'free', ratingAvg: 0, ratingCount: 0, photos: [], createdAt: Timestamp.fromDate(now) });
    tx.update(db.doc(`users/${uid}`), { role: 'owner' });
  });
  return { rid: ref.id };
}

/** Owner or manager pauses (scan refused as "closed") or resumes the discounts. */
export async function setRestaurantPaused(deps: Deps, uid: string, i: { rid: string; paused: boolean }) {
  if (!(await canManage(deps.db, uid, i.rid))) throw new AppError('FORBIDDEN');
  const ref = deps.db.doc(`restaurants/${i.rid}`);
  const status = (await ref.get()).get('status');
  if (status !== 'approved' && status !== 'paused') throw new AppError('INVALID_ARGUMENT');
  await ref.update({ status: i.paused ? 'paused' : 'approved' });
  return { status: i.paused ? 'paused' : 'approved' };
}

const MAX_STAFF = 5;
const normPhone = (p: unknown) => {
  const s = typeof p === 'string' ? p.replace(/[^0-9+]/g, '') : '';
  if (!/^\+\d{8,15}$/.test(s)) throw new AppError('INVALID_ARGUMENT');
  return s;
};

/** Owner invites staff by phone (max 5). Not signed up yet -> the invite waits and applies at sign-up. */
export async function inviteStaff(deps: Deps, uid: string, i: { rid: string; phone?: string; email?: string; role: string }) {
  const { db } = deps;
  const email = typeof i.email === 'string' ? i.email.trim().toLowerCase() : '';
  if (email && !/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email)) throw new AppError('INVALID_ARGUMENT');
  const phone = email ? '' : normPhone(i.phone as string);
  if (i.role !== 'manager' && i.role !== 'staff') throw new AppError('INVALID_ARGUMENT');
  const r = await db.doc(`restaurants/${i.rid}`).get();
  if (!r.exists) throw new AppError('NOT_FOUND');
  if (r.get('ownerUid') !== uid) throw new AppError('FORBIDDEN');
  const [staff, pending] = await Promise.all([db.collection(`restaurants/${i.rid}/staff`).get(), db.collection('staffInvites').where('rid', '==', i.rid).get()]);
  if (staff.size + pending.size >= MAX_STAFF) throw new AppError('STAFF_LIMIT');
  const u = await db.collection('users').where(email ? 'email' : 'phone', '==', email || phone).limit(1).get();
  if (!u.empty) {
    if (u.docs[0].id === uid) throw new AppError('INVALID_ARGUMENT');
    await db.doc(`restaurants/${i.rid}/staff/${u.docs[0].id}`).set({ role: i.role, name: u.docs[0].get('name') ?? '', phoneLast4: ((u.docs[0].get('phone') as string) ?? phone).slice(-4) });
    return { status: 'added' };
  }
  const key = email || phone;
  await db.doc(`staffInvites/${i.rid}_${key}`).set({ rid: i.rid, ...(email ? { email } : { phone, phoneLast4: phone.slice(-4) }), role: i.role, at: Timestamp.fromDate(deps.now()) });
  return { status: 'invited' };
}

export async function removeStaff(deps: Deps, uid: string, i: { rid: string; staffUid?: string; phone?: string }) {
  const { db } = deps;
  const r = await db.doc(`restaurants/${i.rid}`).get();
  if (!r.exists) throw new AppError('NOT_FOUND');
  if (r.get('ownerUid') !== uid) throw new AppError('FORBIDDEN');
  if (i.staffUid) await db.doc(`restaurants/${i.rid}/staff/${i.staffUid}`).delete();
  if (i.phone) await db.doc(`staffInvites/${i.rid}_${normPhone(i.phone)}`).delete();
  return { ok: true };
}

/** Invites sent to a verified email address become staff access when that email signs up. */
export async function applyStaffInvitesByEmail(deps: Deps, uid: string, email: string, name: string) {
  const { db } = deps;
  const inv = await db.collection('staffInvites').where('email', '==', email.trim().toLowerCase()).get();
  for (const d of inv.docs) {
    await db.doc(`restaurants/${d.get('rid')}/staff/${uid}`).set({ role: d.get('role'), name, phoneLast4: '' });
    await d.ref.delete();
  }
}

/** Called at sign-up: invites sent to this phone number become real staff access. */
export async function applyStaffInvites(deps: Deps, uid: string, phone: string, name: string) {
  const { db } = deps;
  const inv = await db.collection('staffInvites').where('phone', '==', phone).get();
  for (const d of inv.docs) {
    await db.doc(`restaurants/${d.get('rid')}/staff/${uid}`).set({ role: d.get('role'), name, phoneLast4: phone.slice(-4) });
    await d.ref.delete();
  }
}

/** Owner or manager answers a review, once (blueprint 7.6). */
export async function replyToReview(deps: Deps, uid: string, i: { visitId: string; text: string }) {
  const text = str(i.text, 200, true);
  const ref = deps.db.doc(`ratings/${i.visitId}`);
  const s = await ref.get();
  if (!s.exists) throw new AppError('NOT_FOUND');
  if (!(await canManage(deps.db, uid, s.get('rid')))) throw new AppError('FORBIDDEN');
  if (s.get('ownerReply')) throw new AppError('ALREADY_REPLIED');
  await ref.update({ ownerReply: text, ownerReplyAt: Timestamp.fromDate(deps.now()) });
  return { ok: true };
}

/** Owner reports an abusive review to the admin (cannot delete it). */
export async function reportReview(deps: Deps, uid: string, i: { visitId: string; reason: string }) {
  const reason = str(i.reason, 300, true);
  const { db } = deps;
  const s = await db.doc(`ratings/${i.visitId}`).get();
  if (!s.exists) throw new AppError('NOT_FOUND');
  if (!(await canManage(db, uid, s.get('rid')))) throw new AppError('FORBIDDEN');
  await db.collection('reports').add({ uid, rid: s.get('rid'), visitId: i.visitId, category: 'review', text: reason, status: 'open', createdAt: Timestamp.fromDate(deps.now()) });
  return { ok: true };
}

export async function notifyRestaurantResult(deps: Deps, ownerUid: string, result: string) {
  await notify(deps.db, deps.pusher, ownerUid, 'R4', { result }, '/owner', deps.now());
}
