import { Timestamp } from 'firebase-admin/firestore';
import { DAY, MIN } from '../lib/time';
import { notify } from '../lib/notify';
import { jstFirstOfMonth } from '../lib/time';
import { Deps, LIMITS } from './deps';

/** Adds a strike; 3 strikes in 30 days pause scanning for 7 days (blueprint F8). */
export async function addStrike(deps: Deps, uid: string, reason: string): Promise<void> {
  const now = deps.now();
  const { db } = deps;
  await db.collection(`users/${uid}/strikes`).add({ reason, at: Timestamp.fromDate(now) });
  const recent = await db.collection(`users/${uid}/strikes`).where('at', '>=', Timestamp.fromDate(new Date(now.getTime() - 30 * DAY))).get();
  await db.doc(`users/${uid}`).set({ strikes: recent.size }, { merge: true });
  if (recent.size >= LIMITS.strikesToSuspend) {
    const until = new Date(now.getTime() + LIMITS.suspendDays * DAY);
    await db.doc(`users/${uid}`).set({ suspendedUntil: Timestamp.fromDate(until) }, { merge: true });
    await notify(db, deps.pusher, uid, 'N18', { date: jstFirstOfMonth(until, 0).slice(0, 8) + String(new Date(until.getTime() + 9 * 3600 * 1000).getUTCDate()).padStart(2, '0') }, '/home', now);
  }
}

export const minutesBetween = (a: Date, b: Date) => Math.abs(a.getTime() - b.getTime()) / MIN;
