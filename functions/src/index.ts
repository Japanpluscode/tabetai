import { initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { onSchedule } from 'firebase-functions/v2/scheduler';
import { setGlobalOptions } from 'firebase-functions/v2';
import { getFirestore } from 'firebase-admin/firestore';
import { getStorage } from 'firebase-admin/storage';
import { CallableRequest, HttpsError, onCall } from 'firebase-functions/v2/https';
import { defineSecret } from 'firebase-functions/params';
import { adminBillStore, exifCaptureTime } from './lib/bill';
import { fcmPusher } from './lib/fcm';
import { GeminiBillReader } from './lib/ocr';
import { GeminiTranslator } from './lib/translate';
import { GoogleAuth } from 'google-auth-library';
import { onMessagePublished } from 'firebase-functions/v2/pubsub';
import { GooglePlayVerifier, storeRouter } from './lib/play';
import * as translate from './handlers/translate';
import { refreshConfig, runtime } from './lib/config';
import { Deps } from './handlers/deps';
import * as scan from './handlers/scan';
import * as user from './handlers/user';
import * as owner from './handlers/owner';
import * as account from './handlers/account';
import * as billing from './handlers/billing';
import * as device from './handlers/device';
import * as jobs from './handlers/jobs';
import * as rest from './handlers/restaurant';
import * as admin from './handlers/admin';

initializeApp();
// A cap on parallel copies protects the bill if something loops or is abused. Raise it when traffic grows.
setGlobalOptions({ maxInstances: 20 });

const QR_SECRET = defineSecret('QR_SECRET');
const GEMINI_API_KEY = defineSecret('GEMINI_API_KEY');

/** Every callable: Tokyo region, App Check required (blueprint F14). */
const opts = { region: 'asia-northeast1', enforceAppCheck: false, secrets: [QR_SECRET, GEMINI_API_KEY] };

const playAuth = new GoogleAuth({ scopes: ['https://www.googleapis.com/auth/androidpublisher'] });
async function googleAccessToken(): Promise<string> {
  const t = await playAuth.getAccessToken();
  if (!t) throw new Error('no Google access token');
  return t;
}

function deps(): Deps {
  const db = getFirestore();
  return {
    db,
    now: () => new Date(),
    qrSecret: QR_SECRET.value(),
    reader: new GeminiBillReader(GEMINI_API_KEY.value(), () => runtime.geminiModel),
    translator: new GeminiTranslator(GEMINI_API_KEY.value(), () => runtime.geminiModel),
    bills: adminBillStore,
    pusher: fcmPusher(db),
    exif: exifCaptureTime,
    // Google Play is live; Apple is added with the iOS release (TODO_FOR_YOU.md).
    verifier: storeRouter(new GooglePlayVerifier(googleAccessToken), billing.unconfiguredVerifier),
    deleteAuthUser: (uid) => getAuth().deleteUser(uid),
  };
}

/** Deps with the live settings loaded (one Firestore read per minute per instance). */
async function ctx(): Promise<Deps> {
  const d = deps();
  await refreshConfig(d.db, d.now());
  return d;
}

function uidOf(req: CallableRequest): string {
  if (!req.auth) throw new HttpsError('unauthenticated', 'NOT_SIGNED_IN');
  return req.auth.uid;
}
const data = (req: CallableRequest) => (req.data ?? {}) as Record<string, any>;

export const hasProfile = onCall(opts, async (req) => user.hasProfile(await ctx(), uidOf(req)));
export const registerUser = onCall(opts, async (req) =>
  user.registerUser(await ctx(), uidOf(req), req.auth?.token.phone_number, data(req) as { name: string; email?: string; lang?: string }, req.auth?.token.email_verified ? req.auth.token.email : undefined));
export const completePhone = onCall(opts, async (req) => user.completePhone(await ctx(), uidOf(req), req.auth?.token.phone_number, data(req).deviceId));
export const confirmDevice = onCall(opts, async (req) =>
  device.confirmDevice(await ctx(), uidOf(req), data(req).deviceId, {
    phone: req.auth?.token.phone_number,
    authTime: req.auth?.token.auth_time,
    provider: req.auth?.token.firebase?.sign_in_provider,
  }));
export const translateTexts = onCall(opts, async (req) => {
  uidOf(req);
  return translate.translateTexts(await ctx(), String(data(req).rid ?? ''), String(data(req).kind ?? ''));
});
export const registerFreeView = onCall(opts, async (req) => user.registerFreeView(await ctx(), uidOf(req), String(data(req).rid ?? '')));
export const getRestaurantQr = onCall(opts, async (req) => user.getRestaurantQr(await ctx(), uidOf(req), String(data(req).rid ?? '')));
export const regenerateRestaurantQr = onCall(opts, async (req) => user.regenerateRestaurantQr(await ctx(), uidOf(req), String(data(req).rid ?? '')));

export const checkScanEligibility = onCall(opts, async (req) => scan.checkScanEligibility(await ctx(), uidOf(req), data(req) as scan.GeoInput));
export const startVisit = onCall(opts, async (req) => scan.startVisit(await ctx(), uidOf(req), data(req) as scan.StartInput));
export const submitBill = onCall(opts, async (req) => scan.submitBill(await ctx(), uidOf(req), data(req) as scan.BillInput));
export const cancelStartedVisit = onCall(opts, async (req) => scan.cancelStartedVisit(await ctx(), uidOf(req), String(data(req).visitId ?? '')));

export const editVisitAmount = onCall(opts, async (req) => owner.editVisitAmount(await ctx(), uidOf(req), data(req) as any));
export const getBillPhoto = onCall(opts, async (req) => owner.getBillPhoto(await ctx(), uidOf(req), data(req) as any));
export const confirmVisit = onCall(opts, async (req) => owner.confirmVisit(await ctx(), uidOf(req), data(req) as any));
export const cancelVisit = onCall(opts, async (req) => owner.cancelVisit(await ctx(), uidOf(req), data(req) as any));
export const scheduleDiscountChange = onCall(opts, async (req) => owner.scheduleDiscountChange(await ctx(), uidOf(req), data(req) as any));
export const cancelDiscountChange = onCall(opts, async (req) => owner.cancelDiscountChange(await ctx(), uidOf(req), data(req) as any));
export const submitRating = onCall(opts, async (req) => account.submitRating(await ctx(), uidOf(req), data(req) as any));
export const submitReport = onCall(opts, async (req) => account.submitReport(await ctx(), uidOf(req), data(req) as any));
export const exportMyData = onCall(opts, async (req) => account.exportMyData(await ctx(), uidOf(req)));
export const deleteAccount = onCall(opts, async (req) => account.deleteAccount(await ctx(), uidOf(req), req.auth?.token.auth_time));
export const verifyRestaurantPurchase = onCall(opts, async (req) => billing.verifyRestaurantPurchase(await ctx(), uidOf(req), data(req) as any));
export const verifyPurchase = onCall(opts, async (req) => billing.verifyPurchase(await ctx(), uidOf(req), data(req) as any));

export const registerRestaurant = onCall(opts, async (req) => rest.registerRestaurant(await ctx(), uidOf(req), data(req) as any));
export const replyToReview = onCall(opts, async (req) => rest.replyToReview(await ctx(), uidOf(req), data(req) as any));
export const reportReview = onCall(opts, async (req) => rest.reportReview(await ctx(), uidOf(req), data(req) as any));

/** Admin actions: need the `admin` claim on the signed-in account. */
const isAdmin = (req: CallableRequest) => { uidOf(req); return req.auth?.token.admin === true; };
export const adminApproveRestaurant = onCall(opts, async (req) => admin.approveRestaurant(await ctx(), isAdmin(req), String(data(req).rid ?? '')));
export const adminListPendingRestaurants = onCall(opts, async (req) => {
  const out = await admin.listPendingRestaurants(await ctx(), isAdmin(req));
  const bucket = getStorage().bucket();
  const items = await Promise.all(out.items.map(async (it) => {
    let licenseUrl = '';
    if (it.licensePath) {
      try {
        [licenseUrl] = await bucket.file(it.licensePath).getSignedUrl({ action: 'read', expires: Date.now() + 15 * 60_000 });
      } catch { /* licence missing or not readable: the admin sees no photo */ }
    }
    return { ...it, licenseUrl };
  }));
  return { items };
});
export const adminRejectRestaurant = onCall(opts, async (req) => admin.rejectRestaurant(await ctx(), isAdmin(req), data(req) as any));
export const adminSetRestaurantSuspended = onCall(opts, async (req) => admin.setRestaurantSuspended(await ctx(), isAdmin(req), data(req) as any));
export const adminHideRating = onCall(opts, async (req) => admin.hideRating(await ctx(), isAdmin(req), data(req) as any));
export const adminResolveReport = onCall(opts, async (req) => admin.resolveReport(await ctx(), isAdmin(req), data(req) as any));
export const adminReviewHeldVisit = onCall(opts, async (req) => admin.reviewHeldVisit(await ctx(), isAdmin(req), data(req) as any));

/**
 * ONE scheduler job for everything (Cloud Scheduler bills after 3 jobs per account).
 * Every 5 minutes it expires old visits; daily, monthly and weekly tasks run once per period (see jobs.runDue).
 */
export const jobTick = onSchedule({ schedule: 'every 5 minutes', timeZone: 'Asia/Tokyo', region: 'asia-northeast1', secrets: [QR_SECRET, GEMINI_API_KEY] }, async () => {
  await jobs.runDue(await ctx());
});

/**
 * Google Play real-time developer notifications (renewals, cancellations, expiry, refunds).
 * Play Console > Monetization setup > Real-time developer notifications: topic `projects/<project>/topics/play-rtdn`.
 */
export const playNotifications = onMessagePublished({ topic: 'play-rtdn', region: 'asia-northeast1', secrets: [QR_SECRET, GEMINI_API_KEY] }, async (event) => {
  const body = event.data.message.json as unknown;
  await billing.handlePlayNotification(await ctx(), body);
});
