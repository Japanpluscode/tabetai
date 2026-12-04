import { percentOn } from '../lib/discount';
import { Timestamp, Transaction } from 'firebase-admin/firestore';
import { distanceM, round4 } from '../lib/geo';
import { AppError, ErrorCode } from '../lib/errors';
import { verifyQrToken } from '../lib/qr';
import { MIN, jstDayStart, jstMinutesOfDay, jstWeekday, jstMonthKey, DAY } from '../lib/time';
import { discountFor } from '../lib/money';
import { notify } from '../lib/notify';
import { sha256 } from '../lib/bill';
import { Deps, LIMITS } from './deps';
import { addStrike } from './strikes';

export interface GeoInput { deviceId?: string; rid: string; lat: number; lng: number; accuracy: number; fixAt?: number; mocked?: boolean; couponId?: string }

type Failure = { ok: false; code: ErrorCode; [k: string]: unknown };
type Pass = { qrVersion: number; ok: true; kind: 'discount' | 'coupon'; percent: number; minPurchase: number; couponId?: string; discountDays: number[]; restaurantName: string; radiusM: number };
type VisitDoc = { id: string; [k: string]: any };
const USED = new Set(['approved', 'edited', 'held']);

const num = (v: unknown) => (typeof v === 'number' && Number.isFinite(v) ? v : NaN);

function isOpenNow(hours: Record<string, { open: string; close: string }[]> | undefined, now: Date): boolean {
  if (!hours || Object.keys(hours).length === 0) return true; // hours not configured
  const toMin = (s: string) => { const [h, m] = s.split(':').map(Number); return h * 60 + m; };
  const t = jstMinutesOfDay(now), day = jstWeekday(now);
  for (const r of hours[String(day)] ?? []) {
    const o = toMin(r.open), c = toMin(r.close);
    if (c > o ? t >= o && t < c : t >= o) return true; // overnight range: open until midnight here
  }
  for (const r of hours[String((day + 6) % 7)] ?? []) {
    const o = toMin(r.open), c = toMin(r.close);
    if (c <= o && t < c) return true; // tail of yesterday's overnight range
  }
  return false;
}

/** Blueprint 3.1, checks 1-7 in order. Returns the first failure, or the terms of the visit. */
export async function evaluate(deps: Deps, uid: string, i: GeoInput): Promise<Failure | Pass> {
  const { db } = deps;
  const now = deps.now();
  const [userSnap, restSnap] = await Promise.all([db.doc(`users/${uid}`).get(), db.doc(`restaurants/${i.rid}`).get()]);
  if (!userSnap.exists) return { ok: false, code: 'NOT_REGISTERED' };
  if (!restSnap.exists) return { ok: false, code: 'NOT_FOUND' };
  const u = userSnap.data()!, r = restSnap.data()!;

  // 1. account not suspended
  const susp = (u.suspendedUntil as Timestamp | undefined)?.toDate();
  if (susp && susp > now) return { ok: false, code: 'SUSPENDED', until: susp.getTime() };

  // 2. only paying users scan (config/app.scanNeedsSubscription = false would allow the free views to scan too)
  const sub = (u.subscription ?? {}) as { status?: string };
  const subscribed = sub.status === 'active' || sub.status === 'grace';
  const cfg = (await db.doc('config/app').get()).data() ?? {};
  const limit = typeof cfg.freeViewLimit === 'number' ? cfg.freeViewLimit : 5;
  if (!subscribed) {
    if (cfg.scanNeedsSubscription !== false || ((u.freeViews as number) ?? 0) > limit) return { ok: false, code: 'SUBSCRIPTION_REQUIRED' };
  }
  // ... and they must have verified a phone (blueprint B8). The app asks for it right after payment.
  if (!u.phone) return { ok: false, code: 'PHONE_REQUIRED' };
  // ... on a phone that proved (by SMS code) that it belongs to the account owner.
  if (!i.deviceId || !(((u.trustedDeviceIds as string[] | undefined) ?? []).includes(i.deviceId))) return { ok: false, code: 'DEVICE_NOT_TRUSTED' };

  // 3-4. a fresh, accurate, real GPS fix
  if (i.mocked) return { ok: false, code: 'MOCK_LOCATION' };
  const lat = num(i.lat), lng = num(i.lng), acc = num(i.accuracy);
  if ([lat, lng, acc].some(Number.isNaN)) throw new AppError('INVALID_ARGUMENT');
  if (acc > LIMITS.maxAccuracyM) return { ok: false, code: 'WEAK_GPS' };
  if (i.fixAt !== undefined && now.getTime() - i.fixAt > LIMITS.maxFixAgeMs) return { ok: false, code: 'WEAK_GPS' };

  // restaurant must be live (closed/paused/suspended all read as closed)
  const name = (r.nameEn || r.nameJa || '') as string;
  if (r.status !== 'approved') return { ok: false, code: 'CLOSED', name };
  if (r.ownerUid === uid) return { ok: false, code: 'SELF_SCAN' };

  // 5. within the restaurant's radius
  const radiusM = Math.min(100, Math.max(30, num(r.radiusM) || LIMITS.geofenceDefaultM));
  const dist = distanceM(lat, lng, num(r.lat), num(r.lng));
  if (!(dist <= radiusM)) return { ok: false, code: 'TOO_FAR', distance: Math.round(dist) };

  // 6. discount day, or a valid coupon for this restaurant
  const days = ((r.discountDays as number[]) ?? []).map(Number);
  let kind: 'discount' | 'coupon' = 'discount';
  let percent = percentOn(r, jstWeekday(now));
  if (i.couponId) {
    const c = await db.doc(`coupons/${i.couponId}`).get();
    const cd = c.data();
    if (!cd || cd.uid !== uid || cd.rid !== i.rid || cd.status !== 'available' || (cd.expiresAt as Timestamp).toDate() <= now) {
      return { ok: false, code: 'COUPON_INVALID' };
    }
    kind = 'coupon';
    percent = num(cd.percent);
  } else if (!days.includes(jstWeekday(now))) {
    return { ok: false, code: 'WRONG_DAY', days, name };
  }

  // 7. open now
  if (!isOpenNow(r.hours, now)) return { ok: false, code: 'CLOSED', name, hours: r.hours ?? {} };

  // F1 / F2: already used here today, or 3 visits today
  const today = await todaysVisits(deps, uid, now);
  if (today.some((v) => v.rid === i.rid && USED.has(v.status))) return { ok: false, code: 'ALREADY_USED_TODAY', days };
  if (today.filter((v) => USED.has(v.status)).length >= LIMITS.visitsPerDay) return { ok: false, code: 'DAILY_LIMIT' };

  return { ok: true, kind, percent, minPurchase: num(r.minPurchase) || 1000, qrVersion: typeof r.qrVersion === 'number' ? r.qrVersion : 1, couponId: i.couponId, discountDays: days, restaurantName: name, radiusM };
}

async function todaysVisits(deps: Deps, uid: string, now: Date) {
  const q = await deps.db.collection('visits').where('uid', '==', uid).where('createdAt', '>=', Timestamp.fromDate(jstDayStart(now))).get();
  return q.docs.map((d): VisitDoc => ({ id: d.id, ...d.data() }));
}

export async function checkScanEligibility(deps: Deps, uid: string, i: GeoInput) {
  const r = await evaluate(deps, uid, i);
  if (!r.ok) return r;
  return { ok: true, discountDays: r.discountDays, percent: r.percent, minPurchase: r.minPurchase, kind: r.kind };
}

export interface StartInput extends GeoInput { qrToken: string; deviceId: string }

/** "Sora Kimura" -> "S. K." (restaurants only ever see initials). */
export function initialsOf(name?: string): string {
  const parts = (name ?? '').trim().split(/\s+/).filter(Boolean);
  if (!parts.length) return '';
  const f = (x: string) => Array.from(x)[0].toUpperCase() + '.';
  return parts.length === 1 ? f(parts[0]) : `${f(parts[0])} ${f(parts[parts.length - 1])}`;
}

/** A short code the restaurant and the customer can both quote, like TB-4833. */
export function visitRef(id: string): string {
  let h = 0;
  for (const c of id) h = (h * 31 + c.charCodeAt(0)) % 9000;
  return `TB-${1000 + h}`;
}

export async function startVisit(deps: Deps, uid: string, i: StartInput) {
  const { db } = deps;
  const now = deps.now();
  if (!i.deviceId || typeof i.qrToken !== 'string') throw new AppError('INVALID_ARGUMENT');

  const r = await evaluate(deps, uid, i);
  if (!r.ok) {
    const { code, ...rest } = r;
    throw new AppError(code, rest);
  }
  verifyQrToken(deps.qrSecret, i.rid, i.qrToken, r.qrVersion);

  return db.runTransaction(async (tx: Transaction) => {
    const dayStart = Timestamp.fromDate(jstDayStart(now));
    const mine = await tx.get(db.collection('visits').where('uid', '==', uid).where('createdAt', '>=', Timestamp.fromDate(new Date(now.getTime() - DAY))));
    const docs = mine.docs.map((d): VisitDoc => ({ id: d.id, ...d.data() }));

    // F3: one open visit at a time. Same restaurant -> hand the same visit back (safe retry after a lost connection).
    const open = docs.find((v) => v.status === 'started' && (v.expiresAt as Timestamp).toDate() > now);
    if (open) {
      if (open.rid === i.rid) return { visitId: open.id, percent: open.percent as number, expiresAt: (open.expiresAt as Timestamp).toMillis() };
      throw new AppError('VISIT_OPEN');
    }
    // F15: 10 starts per hour
    if (docs.filter((v) => (v.createdAt as Timestamp).toDate() >= new Date(now.getTime() - 60 * MIN)).length >= LIMITS.startsPerHour) throw new AppError('RATE_LIMITED');
    // F1 / F2 again, inside the transaction
    const today = docs.filter((v) => (v.createdAt as Timestamp) >= dayStart);
    if (today.some((v) => v.rid === i.rid && USED.has(v.status))) throw new AppError('ALREADY_USED_TODAY');
    if (today.filter((v) => USED.has(v.status)).length >= LIMITS.visitsPerDay) throw new AppError('DAILY_LIMIT');

    // F6: impossible travel -> the visit is held for review later
    const flags: string[] = [];
    const recent = docs.find((v) => USED.has(v.status) && now.getTime() - (v.createdAt as Timestamp).toMillis() <= LIMITS.travelMinutes * MIN);
    if (recent && distanceM(i.lat, i.lng, recent.lat as number, recent.lng as number) > LIMITS.travelKm * 1000) flags.push('impossible_travel');

    const ref = db.collection('visits').doc();
    const expiresAt = new Date(now.getTime() + LIMITS.visitMinutes * MIN);
    const who = await tx.get(db.doc(`users/${uid}`));
    tx.set(ref, {
      customerInitials: initialsOf(who.get('name') as string | undefined), ref: visitRef(ref.id),
      uid, rid: i.rid, restaurantName: r.restaurantName, kind: r.kind, status: 'started', percent: r.percent, minPurchase: r.minPurchase,
      couponId: r.couponId ?? null, lat: round4(i.lat), lng: round4(i.lng), accuracy: Math.round(i.accuracy), deviceId: i.deviceId,
      flags, retakes: 0, ocrFails: 0, createdAt: Timestamp.fromDate(now), expiresAt: Timestamp.fromDate(expiresAt),
    });
    return { visitId: ref.id, percent: r.percent, expiresAt: expiresAt.getTime() };
  });
}

export async function cancelStartedVisit(deps: Deps, uid: string, visitId: string) {
  const ref = deps.db.doc(`visits/${visitId}`);
  await deps.db.runTransaction(async (tx) => {
    const s = await tx.get(ref);
    if (!s.exists || s.get('uid') !== uid) throw new AppError('NOT_FOUND');
    if (s.get('status') === 'started') tx.update(ref, { status: 'expired' });
  });
  return { ok: true };
}

export interface BillInput { visitId: string; amount: number; billPath: string; noBill?: boolean }

export async function submitBill(deps: Deps, uid: string, i: BillInput) {
  const { db } = deps;
  const now = deps.now();
  const vref = db.doc(`visits/${i.visitId}`);
  const snap = await vref.get();
  if (!snap.exists || snap.get('uid') !== uid) throw new AppError('NOT_FOUND');
  const v = snap.data() as Record<string, any>;

  // Safe retry: an already approved visit returns its stored result.
  if (v.status === 'approved' || v.status === 'edited' || v.status === 'held') return resultOf(deps, i.visitId, v);
  if (v.status !== 'started' || (v.expiresAt as Timestamp).toDate() <= now) throw new AppError('VISIT_EXPIRED');
  const noBill = i.noBill === true; // customer has no bill: typed total, marked "needs review", no photo
  if (!noBill && i.billPath !== `visits/${i.visitId}/bill.jpg`) throw new AppError('INVALID_ARGUMENT');
  if (!Number.isInteger(i.amount) || i.amount < LIMITS.minBill) throw new AppError('AMOUNT_INVALID');
  if (noBill && i.amount > LIMITS.maxNoBill) throw new AppError('NO_BILL_TOO_HIGH');

  const flags: string[] = [...((v.flags as string[]) ?? [])];
  const retakes = (v.retakes as number) ?? 0;
  let ocrFails = (v.ocrFails as number) ?? 0;
  let ocrTotal: number | null = null;
  let hash: string | null = null;
  if (!noBill) {
    let image: Buffer;
    try {
      image = await deps.bills.read(i.billPath);
    } catch {
      throw new AppError('BILL_INVALID');
    }

    // Photo must be fresh (EXIF) and never seen before (hash).
    const taken = await deps.exif(image);
    if (taken === null) flags.push('no_exif');
    else if (Math.abs(now.getTime() - taken.getTime()) > LIMITS.exifMaxAgeMs) {
      await deps.bills.delete(i.billPath);
      throw new AppError('BILL_INVALID');
    }
    hash = sha256(image);
    const dup = await db.doc(`billHashes/${hash}`).get();
    if (dup.exists) {
      await deps.bills.delete(i.billPath);
      await addStrike(deps, uid, 'bill_duplicate');
      throw new AppError('BILL_DUPLICATE');
    }

    // Read the bill.
    const reading = await deps.reader.read(image);
    ocrTotal = reading?.total ?? null;
    if (ocrTotal === null) {
      ocrFails += 1;
      if (ocrFails < 2) {
        await vref.update({ ocrFails });
        await deps.bills.delete(i.billPath);
        throw new AppError('BILL_UNREADABLE', { retakesLeft: 2 - ocrFails });
      }
      flags.push('ocr_failed', 'manual_amount'); // second failure: typed amount accepted, flagged
    } else if (Math.abs(i.amount - ocrTotal!) / ocrTotal! > LIMITS.ocrMismatch) {
      flags.push('ocr_mismatch');
    }


  } else flags.push('no_bill');

  // Minimum purchase: decided from the server's reading of the photo (typed amount only after 2 retakes).
  const manual = noBill || retakes >= LIMITS.maxRetakes || ocrTotal === null;
  const checked = manual ? i.amount : ocrTotal!;
  if (!noBill && manual && retakes >= LIMITS.maxRetakes) flags.push('manual_amount');
  const minPurchase = v.minPurchase as number;
  if (checked < minPurchase) {
    await belowMin(deps, uid, i.visitId, retakes + 1);
    if (!noBill) await deps.bills.delete(i.billPath);
    throw new AppError('BELOW_MINIMUM', { billTotal: checked, minPurchase, retakesLeft: Math.max(0, LIMITS.maxRetakes - (retakes + 1)) });
  }

  // Apply.
  const { discountAmount, payable } = discountFor(i.amount, v.percent as number);
  const held = i.amount > LIMITS.maxBill || flags.includes('impossible_travel');
  if (i.amount > LIMITS.maxBill) flags.push('over_limit');
  const status = held ? 'held' : 'approved';

  const out = await db.runTransaction(async (tx) => {
    const cur = await tx.get(vref);
    if (cur.get('status') !== 'started') throw new AppError('VISIT_EXPIRED');
    const hashRef = hash ? db.doc(`billHashes/${hash}`) : null;
    if (hashRef && (await tx.get(hashRef)).exists) throw new AppError('BILL_DUPLICATE');

    let stampCount = 0, couponCreated = false, couponExpires: Date | null = null, createdCouponId: string | null = null;
    const month = jstMonthKey(now);
    const stampRef = db.doc(`stamps/${uid}_${v.rid}_${month}`);
    const stampSnap = v.kind === 'discount' && !held ? await tx.get(stampRef) : null;
    const couponRef = v.kind === 'coupon' && !held ? db.doc(`coupons/${v.couponId}`) : null;
    const couponSnap = couponRef ? await tx.get(couponRef) : null;
    if (couponSnap && couponSnap.get('status') !== 'available') throw new AppError('COUPON_INVALID');

    if (hashRef) tx.set(hashRef, { visitId: i.visitId, uid, at: Timestamp.fromDate(now) });
    tx.update(vref, { status, billTotal: i.amount, ocrTotal, discountAmount, payable, ...(noBill ? { needsReview: true } : { billPath: i.billPath, billHash: hash }), flags, approvedAt: Timestamp.fromDate(now), ocrFails });
    tx.set(vref.collection('audit').doc(), { actor: uid, action: held ? 'held' : 'approved', old: null, new: { billTotal: i.amount }, reason: '', at: Timestamp.fromDate(now) });

    if (stampSnap) {
      stampCount = ((stampSnap.get('count') as number) ?? 0) + 1;
      tx.set(stampRef, { uid, rid: v.rid, restaurantName: v.restaurantName, month, count: stampCount, visitIds: [...((stampSnap.get('visitIds') as string[]) ?? []), i.visitId] }, { merge: true });
      if (stampCount === LIMITS.stampsForCoupon) {
        couponCreated = true;
        couponExpires = new Date(now.getTime() + LIMITS.couponDays * DAY);
        const cref = db.collection('coupons').doc();
        createdCouponId = cref.id;
        tx.set(cref, { uid, rid: v.rid, restaurantName: v.restaurantName, percent: LIMITS.couponPercent, createdAt: Timestamp.fromDate(now), expiresAt: Timestamp.fromDate(couponExpires), status: 'available', usedVisitId: null });
      }
    }
    if (couponRef) tx.update(couponRef, { status: 'used', usedVisitId: i.visitId });
    tx.update(vref, { stamped: stampCount > 0, createdCouponId });
    return { stampCount, couponCreated, couponExpires };
  });

  // Notifications (never block the result).
  const rest = (await db.doc(`restaurants/${v.rid}`).get()).data() ?? {};
  const name = v.restaurantName as string;
  if (!held) {
    await notify(db, deps.pusher, uid, 'N1', { saved: discountAmount, restaurant: name }, `/receipt/${i.visitId}`, now).catch(() => {});
    if (v.kind === 'discount') await notify(db, deps.pusher, uid, 'N2', { n: out.stampCount, restaurant: name }, '/stamps', now, false).catch(() => {});
    if (out.couponCreated) await notify(db, deps.pusher, uid, 'N3', { restaurant: name, date: out.couponExpires!.toISOString().slice(0, 10) }, '/coupons', now).catch(() => {});
  }
  if (rest.ownerUid) {
    await notify(db, deps.pusher, rest.ownerUid as string, 'R1', { amount: i.amount }, '/owner', now).catch(() => {});
    if (flags.some((f) => f !== 'no_exif')) await notify(db, deps.pusher, rest.ownerUid as string, 'R2', {}, '/owner', now).catch(() => {});
  }

  return {
    visitId: i.visitId, status, billTotal: i.amount, discountAmount, payable, stampCount: out.stampCount,
    couponCreated: out.couponCreated, flagged: flags.some((f) => f !== 'no_exif'), held,
    visit: { id: i.visitId, status, billTotal: i.amount, discountAmount, payable, percent: v.percent },
  };
}

async function belowMin(deps: Deps, uid: string, visitId: string, retakes: number) {
  const { db } = deps;
  const now = deps.now();
  const day = jstMonthKey(now) + String(jstDayStart(now).getTime());
  await db.doc(`visits/${visitId}`).update({ retakes, lastResult: 'below_min' });
  await db.collection(`visits/${visitId}/audit`).add({ actor: uid, action: 'below_min', old: null, new: null, reason: '', at: Timestamp.fromDate(now) });
  // 5 below-minimum results in one day raise a flag on the user.
  await db.runTransaction(async (tx) => {
    const ref = db.doc(`users/${uid}`);
    const s = await tx.get(ref);
    const bm = (s.get('belowMin') ?? {}) as { day?: string; n?: number };
    const n = (bm.day === day ? bm.n ?? 0 : 0) + 1;
    tx.set(ref, { belowMin: { day, n }, ...(n >= 5 ? { flaggedAt: Timestamp.fromDate(now) } : {}) }, { merge: true });
  });
}

async function resultOf(deps: Deps, visitId: string, v: Record<string, any>) {
  const month = jstMonthKey(((v.approvedAt ?? v.createdAt) as Timestamp).toDate());
  const st = await deps.db.doc(`stamps/${v.uid}_${v.rid}_${month}`).get();
  const flags = (v.flags as string[]) ?? [];
  return {
    visitId, status: v.status, billTotal: v.billTotal, discountAmount: v.discountAmount, payable: v.payable,
    stampCount: v.kind === 'discount' ? ((st.get('count') as number) ?? 0) : 0, couponCreated: false,
    flagged: flags.some((f) => f !== 'no_exif'), held: v.status === 'held',
    visit: { id: visitId, status: v.status, billTotal: v.billTotal, discountAmount: v.discountAmount, payable: v.payable, percent: v.percent },
  };
}
