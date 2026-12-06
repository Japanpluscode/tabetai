import { percentOn } from '../lib/discount';
import { FieldValue, Timestamp } from 'firebase-admin/firestore';
import { notify, NotifType } from '../lib/notify';
import { DAY, jstDateKey, jstDayOfMonth, jstFirstOfMonth, jstMinutesOfDay, jstMonthKey, jstWeekday, jstDayStart } from '../lib/time';
import { Deps } from './deps';
import { recheckLapsed } from './billing';
import { LIMITS } from './deps';

const ymd = (d: Date) => new Date(d.getTime() + 9 * 3600 * 1000).toISOString().slice(0, 10);

/** Every 5 minutes: started visits older than 15 minutes expire. */
export async function expireStartedVisits(deps: Deps): Promise<number> {
  const now = deps.now();
  const q = await deps.db.collection('visits').where('status', '==', 'started').where('expiresAt', '<=', Timestamp.fromDate(now)).get();
  for (const d of q.docs) await d.ref.update({ status: 'expired' });
  return q.size;
}

/** Daily 00:05: coupons that ended expire (N5); coupons ending within 3 days get one warning (N4). */
export async function couponJobs(deps: Deps): Promise<{ expired: number; warned: number }> {
  const { db } = deps;
  const now = deps.now();
  const soon = Timestamp.fromDate(new Date(now.getTime() + 3 * DAY));
  const q = await db.collection('coupons').where('status', '==', 'available').where('expiresAt', '<=', soon).get();
  let expired = 0, warned = 0;
  for (const d of q.docs) {
    const c = d.data();
    const end = (c.expiresAt as Timestamp).toDate();
    if (end <= now) {
      await d.ref.update({ status: 'expired' });
      await notify(db, deps.pusher, c.uid, 'N5', { restaurant: c.restaurantName }, '/coupons', now, false);
      expired++;
    } else if (!c.warned) {
      await d.ref.update({ warned: true });
      await notify(db, deps.pusher, c.uid, 'N4', { restaurant: c.restaurantName, date: ymd(end) }, `/coupon/${d.id}`, now);
      warned++;
    }
  }
  return { expired, warned };
}

/** 1st of the month 00:05: pending discount changes start. */
export async function applyPendingChanges(deps: Deps): Promise<number> {
  const today = ymd(deps.now());
  const q = await deps.db.collection('restaurants').where('pendingChange.effectiveOn', '<=', today).get();
  for (const d of q.docs) {
    const p = d.get('pendingChange') as { percent: number; dayPercents?: Record<string, number>; days: number[]; minPurchase: number };
    await d.ref.update({ percent: p.percent, dayPercents: p.dayPercents ?? Object.fromEntries(p.days.map((x) => [String(x), p.percent])), discountDays: p.days, minPurchase: p.minPurchase, pendingChange: null, prevDiscountChangeAt: FieldValue.delete() });
  }
  return q.size;
}

/** Daily 10:00: customers hear 7 days before a change (N12, in-app), the owner the day before (R5). */
export async function discountChangeNotices(deps: Deps): Promise<{ customers: number; owners: number }> {
  const { db } = deps;
  const now = deps.now();
  const in7 = ymd(new Date(now.getTime() + 7 * DAY)), in1 = ymd(new Date(now.getTime() + DAY));
  let customers = 0, owners = 0;
  for (const d of (await db.collection('restaurants').where('pendingChange.effectiveOn', 'in', [in7, in1]).get()).docs) {
    const p = d.get('pendingChange') as { percent: number; days: number[]; effectiveOn: string };
    if (p.effectiveOn === in1 && d.get('ownerUid')) {
      await notify(db, deps.pusher, d.get('ownerUid'), 'R5', {}, '/owner', now);
      owners++;
    }
    if (p.effectiveOn === in7) {
      const since = Timestamp.fromDate(new Date(now.getTime() - 90 * DAY));
      const uids = new Set((await db.collection('visits').where('rid', '==', d.id).where('createdAt', '>=', since).get()).docs.map((v) => v.get('uid') as string));
      const dn = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
      for (const uid of uids) {
        await notify(db, deps.pusher, uid, 'N12', { restaurant: d.get('nameEn') || d.get('nameJa'), percent: p.percent, days: p.days.map((x) => dn[x]).join(' / '), date: p.effectiveOn }, `/restaurant/${d.id}`, now, false);
        customers++;
      }
    }
  }
  return { customers, owners };
}

/** At most one reminder push per user per day (blueprint 8.1). Returns true when the push may go. */
async function reminderSlot(deps: Deps, uid: string): Promise<boolean> {
  const day = ymd(deps.now());
  const ref = deps.db.doc(`users/${uid}`);
  return deps.db.runTransaction(async (tx) => {
    const s = await tx.get(ref);
    if (s.get('lastReminderPushDay') === day) return false;
    tx.set(ref, { lastReminderPushDay: day }, { merge: true });
    return true;
  });
}

async function remind(deps: Deps, uid: string, type: NotifType, params: Record<string, string | number>, link: string, push: boolean) {
  const canPush = push && (await reminderSlot(deps, uid));
  await notify(deps.db, deps.pusher, uid, type, params, link, deps.now(), canPush);
}

/** Daily 10:00 (outside quiet hours): rate prompts N7/N8 and discount-day tips N11. */
export async function reminderJobs(deps: Deps): Promise<{ n7: number; n8: number; n11: number }> {
  const { db } = deps;
  const now = deps.now();
  let n7 = 0, n8 = 0, n11 = 0;

  // N7: visited yesterday-ish, not rated yet
  const y = await db.collection('visits').where('createdAt', '>=', Timestamp.fromDate(new Date(now.getTime() - 2 * DAY))).where('createdAt', '<', Timestamp.fromDate(new Date(now.getTime() - DAY))).get();
  for (const d of y.docs) {
    const v = d.data();
    if ((v.status !== 'approved' && v.status !== 'edited') || v.ratedAt || v.n7) continue;
    await d.ref.update({ n7: true });
    await remind(deps, v.uid, 'N7', { restaurant: v.restaurantName, days: 13 }, `/receipt/${d.id}`, true);
    n7++;
  }
  // N8: the rating window closes in 2 days
  const w = await db.collection('visits').where('createdAt', '>=', Timestamp.fromDate(new Date(now.getTime() - 13 * DAY))).where('createdAt', '<', Timestamp.fromDate(new Date(now.getTime() - 12 * DAY))).get();
  for (const d of w.docs) {
    const v = d.data();
    if ((v.status !== 'approved' && v.status !== 'edited') || v.ratedAt || v.n8) continue;
    await d.ref.update({ n8: true });
    await remind(deps, v.uid, 'N8', { restaurant: v.restaurantName, date: ymd(new Date((v.createdAt as Timestamp).toMillis() + 14 * DAY)) }, `/receipt/${d.id}`, false);
    n8++;
  }
  // N11: today is a discount day at a restaurant the user visited 2+ times
  const today = jstWeekday(now);
  for (const r of (await db.collection('restaurants').where('status', '==', 'approved').where('discountDays', 'array-contains', today).get()).docs) {
    const counts = new Map<string, number>();
    for (const v of (await db.collection('visits').where('rid', '==', r.id).get()).docs) {
      if (v.get('status') === 'approved' || v.get('status') === 'edited') counts.set(v.get('uid'), (counts.get(v.get('uid')) ?? 0) + 1);
    }
    for (const [uid, n] of counts) {
      if (n < 2) continue;
      const done = await db.doc(`users/${uid}/reminderLog/${r.id}_${ymd(now)}`).get();
      if (done.exists) continue;
      await db.doc(`users/${uid}/reminderLog/${r.id}_${ymd(now)}`).set({ at: Timestamp.fromDate(now) });
      await remind(deps, uid, 'N11', { restaurant: r.get('nameEn') || r.get('nameJa'), percent: percentOn(r.data(), today) }, `/restaurant/${r.id}`, true);
      n11++;
    }
  }
  return { n7, n8, n11 };
}

/** 28th 10:00: stamps (1-3) reset on the 1st (N6). */
export async function stampReminders(deps: Deps): Promise<number> {
  const now = deps.now();
  const q = await deps.db.collection('stamps').where('month', '==', jstMonthKey(now)).get();
  let n = 0;
  for (const d of q.docs) {
    const c = d.get('count') as number;
    if (c < 1 || c >= LIMITS.stampsForCoupon) continue;
    await remind(deps, d.get('uid'), 'N6', { n: c, restaurant: d.get('restaurantName') }, '/stamps', true);
    n++;
  }
  return n;
}

/** Weekly: bill photos older than 13 months are deleted (the visit record stays). */
export async function deleteOldBillPhotos(deps: Deps): Promise<number> {
  const now = deps.now();
  const cutoff = new Date(now.getTime() - 13 * 30.5 * DAY);
  const q = await deps.db.collection('visits').where('createdAt', '<', Timestamp.fromDate(cutoff)).get();
  let n = 0;
  for (const d of q.docs) {
    const p = d.get('billPath') as string | null | undefined;
    if (!p) continue;
    await deps.bills.delete(p);
    await d.ref.update({ billPath: null });
    n++;
  }
  return n;
}

export { jstFirstOfMonth, jstDayStart };


/** A job that runs once per period inside the single 5-minute scheduler tick. */
export interface DueTask {
  name: string;
  /** Period key (e.g. the date) when the task is due now and not yet run for that period; null when not due. */
  key: (now: Date) => string | null;
  run: (deps: Deps) => Promise<unknown>;
}

const atOrAfter = (now: Date, h: number, m: number) => jstMinutesOfDay(now) >= h * 60 + m;
const inWindow = (now: Date, fromH: number, toH: number) => jstMinutesOfDay(now) >= fromH * 60 && jstMinutesOfDay(now) < toH * 60;

/** The old six scheduler jobs, now one tick (Cloud Scheduler bills after 3 jobs per account). */
export const dueTasks: DueTask[] = [
  { name: 'coupons', key: (n) => (atOrAfter(n, 0, 5) ? jstDateKey(n) : null), run: couponJobs },
  { name: 'pendingChanges', key: (n) => (jstDayOfMonth(n) === 1 && atOrAfter(n, 0, 5) ? jstMonthKey(n) : null), run: applyPendingChanges },
  // 10:00-20:59 only: no reminder pushes in quiet hours (21:00-08:00), even if a tick was late.
  { name: 'reminders', key: (n) => (inWindow(n, 10, 21) ? jstDateKey(n) : null), run: async (d) => { await reminderJobs(d); await discountChangeNotices(d); } },
  { name: 'stampReminders', key: (n) => (jstDayOfMonth(n) === 28 && inWindow(n, 10, 21) ? jstMonthKey(n) : null), run: stampReminders },
  { name: 'subscriptionRecheck', key: (n) => (atOrAfter(n, 4, 0) ? jstDateKey(n) : null), run: recheckLapsed },
  { name: 'photoCleanup', key: (n) => (jstWeekday(n) === 1 && atOrAfter(n, 3, 0) ? jstDateKey(n) : null), run: deleteOldBillPhotos },
];

/**
 * Runs every 5 minutes. Always expires old visits; runs each due task at most once per period.
 * One small state document tracks the last period of each task (1 read per tick).
 * A failed task is released so the next tick retries it.
 */
export async function runDue(deps: Deps, tasks: DueTask[] = dueTasks): Promise<string[]> {
  const now = deps.now();
  const ran: string[] = [];
  await expireStartedVisits(deps);
  const ref = deps.db.doc('jobRuns/state');
  for (const t of tasks) {
    const key = t.key(now);
    if (!key) continue;
    const claimed = await deps.db.runTransaction(async (tx) => {
      const cur = ((await tx.get(ref)).data() ?? {}) as Record<string, string>;
      if (cur[t.name] === key) return false;
      tx.set(ref, { [t.name]: key }, { merge: true });
      return true;
    });
    if (!claimed) continue;
    try {
      await t.run(deps);
      ran.push(t.name);
    } catch (e) {
      await ref.set({ [t.name]: '' }, { merge: true }); // release: try again on the next tick
      console.error(`job ${t.name} failed`, e);
    }
  }
  return ran;
}
