import { initialsOf } from './scan';
import { FieldValue, Firestore, Timestamp } from 'firebase-admin/firestore';
import { AppError } from '../lib/errors';
import { notify } from '../lib/notify';
import { DAY } from '../lib/time';
import { Deps } from './deps';

const RATING_TAGS = ['great_food', 'good_value', 'friendly_staff', 'fast_service', 'discount_easy'];

export async function submitRating(deps: Deps, uid: string, i: { visitId: string; stars: number; comment?: string; tags?: string[]; discountOk?: boolean }) {
  const comment = (typeof i.comment === 'string' ? i.comment : '').trim();
  if (!Number.isInteger(i.stars) || i.stars < 1 || i.stars > 5 || comment.length > 300) throw new AppError('INVALID_ARGUMENT');
  const tags = Array.isArray(i.tags) ? [...new Set(i.tags)] : [];
  if (tags.length > 5 || tags.some((t) => !RATING_TAGS.includes(t))) throw new AppError('INVALID_ARGUMENT');
  const { db } = deps;
  const now = deps.now();
  const vref = db.doc(`visits/${i.visitId}`);
  let rid = '';
  await db.runTransaction(async (tx) => {
    const v = await tx.get(vref);
    if (!v.exists || v.get('uid') !== uid) throw new AppError('NOT_FOUND');
    if (v.get('status') !== 'approved' && v.get('status') !== 'edited') throw new AppError('INVALID_ARGUMENT'); // only real visits
    if (v.get('ratedAt')) throw new AppError('ALREADY_RATED');
    if (now.getTime() - (v.get('createdAt') as Timestamp).toMillis() > 14 * DAY) throw new AppError('RATING_CLOSED');
    rid = v.get('rid') as string;
    const rref = db.doc(`restaurants/${rid}`);
    const r = await tx.get(rref);
    const u = await tx.get(db.doc(`users/${uid}`));
    const name = String(u.get('name') ?? '').trim().split(/\s+/)[0].slice(0, 20); // first name only
    const count = ((r.get('ratingCount') as number) ?? 0) + 1;
    const avg = Math.round((((r.get('ratingAvg') as number) ?? 0) * (count - 1) + i.stars) / count * 100) / 100;
    const tagInc: Record<string, unknown> = {};
    for (const t of tags) tagInc[`tagCounts.${t}`] = FieldValue.increment(1);
    tx.update(rref, { ratingCount: count, ratingAvg: avg, ...tagInc });
    tx.update(vref, { ratedAt: Timestamp.fromDate(now) });
    tx.set(db.doc(`ratings/${i.visitId}`), { uid, rid, name, initials: initialsOf(u.get('name') as string | undefined), stars: i.stars, comment, tags, discountOk: i.discountOk === false ? false : true, createdAt: Timestamp.fromDate(now), hidden: false });
  });
  const owner = (await db.doc(`restaurants/${rid}`).get()).get('ownerUid') as string | undefined;
  if (owner) await notify(db, deps.pusher, owner, 'R3', { stars: i.stars }, '/owner', now).catch(() => {});
  return { ok: true };
}

const CATEGORIES = ['wrong_amount', 'wrong_date', 'wrong_discount', 'refused', 'bill', 'other', 'question', 'problem', 'suggestion'];

export async function submitReport(deps: Deps, uid: string, i: { visitId?: string | null; category: string; text: string; photoPath?: string | null }) {
  const text = (typeof i.text === 'string' ? i.text : '').trim();
  if (!CATEGORIES.includes(i.category) || !text || text.length > 500) throw new AppError('INVALID_ARGUMENT');
  if (i.photoPath && !i.photoPath.startsWith(`reports/${uid}/`)) throw new AppError('INVALID_ARGUMENT');
  const { db } = deps;
  const now = deps.now();
  let rid: string | null = null;
  if (i.visitId) {
    const v = await db.doc(`visits/${i.visitId}`).get();
    if (!v.exists || v.get('uid') !== uid) throw new AppError('NOT_FOUND');
    rid = v.get('rid') as string;
  }
  const counter = db.doc('counters/reports');
  const ref = db.collection('reports').doc();
  let n = 0;
  await db.runTransaction(async (tx) => {
    n = (((await tx.get(counter)).get('n') as number) ?? 0) + 1;
    tx.set(counter, { n });
    tx.set(ref, { uid, rid, visitId: i.visitId ?? null, category: i.category, text, photoPath: i.photoPath ?? null, status: 'open', refNumber: `R${String(n).padStart(6, '0')}`, createdAt: Timestamp.fromDate(now) });
  });
  if (rid) {
    const owner = (await db.doc(`restaurants/${rid}`).get()).get('ownerUid') as string | undefined;
    if (owner) await notify(db, deps.pusher, owner, 'R6', {}, '/owner', now).catch(() => {});
  }
  return { refNumber: `R${String(n).padStart(6, '0')}` };
}

const iso = (v: unknown): unknown => {
  if (v instanceof Timestamp) return v.toDate().toISOString();
  if (Array.isArray(v)) return v.map(iso);
  if (v && typeof v === 'object') return Object.fromEntries(Object.entries(v as object).map(([k, x]) => [k, iso(x)]));
  return v;
};

/** The user's own data as JSON (blueprint 13). Push tokens are left out. */
export async function exportMyData(deps: Deps, uid: string) {
  const { db } = deps;
  const list = async (q: FirebaseFirestore.Query) => (await q.get()).docs.map((d) => ({ id: d.id, ...(iso(d.data()) as object) }));
  const user = await db.doc(`users/${uid}`).get();
  return {
    exportedAt: deps.now().toISOString(),
    profile: user.exists ? iso(user.data()) : null,
    visits: await list(db.collection('visits').where('uid', '==', uid)),
    stamps: await list(db.collection('stamps').where('uid', '==', uid)),
    coupons: await list(db.collection('coupons').where('uid', '==', uid)),
    ratings: await list(db.collection('ratings').where('uid', '==', uid)),
    reports: await list(db.collection('reports').where('uid', '==', uid)),
    notifications: await list(db.collection(`users/${uid}/notifications`).limit(500)),
  };
}

async function deleteAll(db: Firestore, q: FirebaseFirestore.Query) {
  const s = await q.get();
  for (let i = 0; i < s.docs.length; i += 400) {
    const b = db.batch();
    s.docs.slice(i, i + 400).forEach((d) => b.delete(d.ref));
    await b.commit();
  }
}

/**
 * Anonymizes the account (blueprint 13): profile emptied, devices, notifications, stamps, coupons and bill photos
 * deleted, visits kept without personal data for the restaurant's accounting. Needs a sign-in from the last 5 minutes.
 */
export async function deleteAccount(deps: Deps, uid: string, authTime: number | undefined) {
  const now = deps.now();
  const { db } = deps;
  const user = await db.doc(`users/${uid}`).get();
  if (!user.exists) throw new AppError('NOT_REGISTERED');
  // Accounts with a verified phone must have signed in again in the last 5 minutes. Accounts that never
  // verified a phone have no SMS to repeat.
  if (user.get('phone') && (!authTime || now.getTime() - authTime * 1000 > 5 * 60_000)) throw new AppError('REAUTH_REQUIRED');

  const visits = await db.collection('visits').where('uid', '==', uid).get();
  for (const d of visits.docs) {
    const path = d.get('billPath') as string | undefined;
    if (path) await deps.bills.delete(path).catch(() => {});
    await d.ref.update({ billPath: null, lat: null, lng: null, deviceId: null });
  }
  await deleteAll(db, db.collection(`users/${uid}/devices`));
  await deleteAll(db, db.collection(`users/${uid}/notifications`));
  await deleteAll(db, db.collection(`users/${uid}/strikes`));
  await deleteAll(db, db.collection('stamps').where('uid', '==', uid));
  await deleteAll(db, db.collection('coupons').where('uid', '==', uid));
  const ratings = await db.collection('ratings').where('uid', '==', uid).get();
  for (const r of ratings.docs) await r.ref.update({ comment: '' });
  await db.doc(`users/${uid}`).set({
    name: '', phone: '', email: '', avatar: '', notifPrefs: {}, deleted: true, deletedAt: Timestamp.fromDate(now),
    subscription: { status: 'none' },
  });
  await deps.deleteAuthUser(uid);
  return { ok: true };
}
