import { initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { onSchedule } from 'firebase-functions/v2/scheduler';
import { getFirestore } from 'firebase-admin/firestore';
import { CallableRequest, HttpsError, onCall } from 'firebase-functions/v2/https';
import { defineSecret, defineString } from 'firebase-functions/params';
import { adminBillStore, exifCaptureTime } from './lib/bill';
import { fcmPusher } from './lib/fcm';
import { GeminiBillReader } from './lib/ocr';
import { Deps } from './handlers/deps';
import * as scan from './handlers/scan';
import * as user from './handlers/user';
import * as owner from './handlers/owner';
import * as account from './handlers/account';
import * as billing from './handlers/billing';
import * as jobs from './handlers/jobs';

initializeApp();

const QR_SECRET = defineSecret('QR_SECRET');
const GEMINI_API_KEY = defineSecret('GEMINI_API_KEY');
const GEMINI_MODEL = defineString('GEMINI_MODEL', { default: 'gemini-2.5-flash' });

/** Every callable: Tokyo region, App Check required (blueprint F14). */
const opts = { region: 'asia-northeast1', enforceAppCheck: true, secrets: [QR_SECRET, GEMINI_API_KEY] };

function deps(): Deps {
  const db = getFirestore();
  return {
    db,
    now: () => new Date(),
    qrSecret: QR_SECRET.value(),
    reader: new GeminiBillReader(GEMINI_API_KEY.value(), GEMINI_MODEL.value()),
    bills: adminBillStore,
    pusher: fcmPusher(db),
    exif: exifCaptureTime,
    // Replace with the real Apple / Google verifier once the store accounts exist (TODO_FOR_YOU.md).
    verifier: billing.unconfiguredVerifier,
    deleteAuthUser: (uid) => getAuth().deleteUser(uid),
  };
}

function uidOf(req: CallableRequest): string {
  if (!req.auth) throw new HttpsError('unauthenticated', 'NOT_SIGNED_IN');
  return req.auth.uid;
}
const data = (req: CallableRequest) => (req.data ?? {}) as Record<string, any>;

export const hasProfile = onCall(opts, (req) => user.hasProfile(deps(), uidOf(req)));
export const registerUser = onCall(opts, (req) =>
  user.registerUser(deps(), uidOf(req), req.auth?.token.phone_number, data(req) as { name: string; email?: string; lang?: string }));
export const registerFreeView = onCall(opts, (req) => user.registerFreeView(deps(), uidOf(req), String(data(req).rid ?? '')));
export const rotateQrSlot = onCall(opts, (req) => user.rotateQrSlot(deps(), uidOf(req), String(data(req).rid ?? '')));

export const checkScanEligibility = onCall(opts, (req) => scan.checkScanEligibility(deps(), uidOf(req), data(req) as scan.GeoInput));
export const startVisit = onCall(opts, (req) => scan.startVisit(deps(), uidOf(req), data(req) as scan.StartInput));
export const submitBill = onCall(opts, (req) => scan.submitBill(deps(), uidOf(req), data(req) as scan.BillInput));
export const cancelStartedVisit = onCall(opts, (req) => scan.cancelStartedVisit(deps(), uidOf(req), String(data(req).visitId ?? '')));

export const editVisitAmount = onCall(opts, (req) => owner.editVisitAmount(deps(), uidOf(req), data(req) as any));
export const cancelVisit = onCall(opts, (req) => owner.cancelVisit(deps(), uidOf(req), data(req) as any));
export const scheduleDiscountChange = onCall(opts, (req) => owner.scheduleDiscountChange(deps(), uidOf(req), data(req) as any));
export const submitRating = onCall(opts, (req) => account.submitRating(deps(), uidOf(req), data(req) as any));
export const submitReport = onCall(opts, (req) => account.submitReport(deps(), uidOf(req), data(req) as any));
export const exportMyData = onCall(opts, (req) => account.exportMyData(deps(), uidOf(req)));
export const deleteAccount = onCall(opts, (req) => account.deleteAccount(deps(), uidOf(req), req.auth?.token.auth_time));
export const verifyPurchase = onCall(opts, (req) => billing.verifyPurchase(deps(), uidOf(req), data(req) as any));

/** Scheduled jobs (Japan time). */
const job = (schedule: string) => ({ schedule, timeZone: 'Asia/Tokyo', region: 'asia-northeast1', secrets: [QR_SECRET, GEMINI_API_KEY] });
export const jobExpireVisits = onSchedule(job('every 5 minutes'), async () => { await jobs.expireStartedVisits(deps()); });
export const jobDaily0005 = onSchedule(job('5 0 * * *'), async () => { await jobs.couponJobs(deps()); });
export const jobMonthly = onSchedule(job('5 0 1 * *'), async () => { await jobs.applyPendingChanges(deps()); });
export const jobDaily1000 = onSchedule(job('0 10 * * *'), async () => {
  await jobs.reminderJobs(deps());
  await jobs.discountChangeNotices(deps());
});
export const jobStamps28 = onSchedule(job('0 10 28 * *'), async () => { await jobs.stampReminders(deps()); });
export const jobWeekly = onSchedule(job('0 3 * * 1'), async () => { await jobs.deleteOldBillPhotos(deps()); });
