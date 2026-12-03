import { FieldValue, Timestamp } from 'firebase-admin/firestore';
import { AppError } from '../lib/errors';
import { makeQrToken, qrPayload } from '../lib/qr';
import { notify } from '../lib/notify';
import { Deps } from './deps';
import { addTrustedDevice, validDeviceId } from './device';
import { applyStaffInvites, applyStaffInvitesByEmail } from './restaurant';

export async function hasProfile(deps: Deps, uid: string) {
  return { exists: (await deps.db.doc(`users/${uid}`).get()).exists };
}

export async function registerUser(deps: Deps, uid: string, phone: string | undefined, i: { name: string; email?: string; lang?: string }, verifiedEmail?: string) {
  const name = (i.name ?? '').trim();
  const email = (i.email ?? '').trim();
  // The phone is optional here: new users register first and verify the phone after paying (see completePhone).
  phone = phone ?? '';
  if (!name || name.length > 50) throw new AppError('INVALID_ARGUMENT');
  if (email && !/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email)) throw new AppError('INVALID_ARGUMENT');
  const lang = i.lang === 'ja' ? 'ja' : 'en';
  const now = deps.now();
  const ref = deps.db.doc(`users/${uid}`);
  await deps.db.runTransaction(async (tx) => {
    if ((await tx.get(ref)).exists) throw new AppError('ALREADY_REGISTERED');
    tx.set(ref, {
      name, phone, email, avatar: '', lang, role: 'customer', freeViews: 0, strikes: 0, notifPrefs: {},
      subscription: { status: 'none' }, createdAt: Timestamp.fromDate(now),
    });
  });
  if (phone) await applyStaffInvites(deps, uid, phone, name);
  if (verifiedEmail) await applyStaffInvitesByEmail(deps, uid, verifiedEmail, name);
  await notify(deps.db, deps.pusher, uid, 'N19', {}, '/home', now, false);
  return { uid, name, email, lang, phone };
}

/**
 * Called after the app linked a verified phone number to the account (Firebase Auth already refuses a number
 * that belongs to another account). Stores it on the profile, so one phone = one account (blueprint B8).
 */
export async function completePhone(deps: Deps, uid: string, phone: string | undefined, deviceId?: unknown) {
  if (!phone) throw new AppError('PHONE_REQUIRED');
  const { db } = deps;
  const user = await db.doc(`users/${uid}`).get();
  if (!user.exists) throw new AppError('NOT_REGISTERED');
  const other = await db.collection('users').where('phone', '==', phone).limit(2).get();
  if (other.docs.some((d) => d.id !== uid && d.get('deleted') !== true)) throw new AppError('PHONE_IN_USE');
  await db.doc(`users/${uid}`).update({ phone });
  // The phone that just verified the number is the first trusted one.
  if (validDeviceId(deviceId)) await addTrustedDevice(db, uid, deviceId, deps.now());
  await applyStaffInvites(deps, uid, phone, (user.get('name') as string) ?? '');
  return { ok: true };
}

/** One call per restaurant detail open (blueprint P1-P2). Re-opening counts again. */
export async function registerFreeView(deps: Deps, uid: string, rid: string) {
  if (!rid) throw new AppError('INVALID_ARGUMENT');
  const cfg = (await deps.db.doc('config/app').get()).data() ?? {};
  const limit = typeof cfg.freeViewLimit === 'number' ? cfg.freeViewLimit : 5;
  const ref = deps.db.doc(`users/${uid}`);
  return deps.db.runTransaction(async (tx) => {
    const s = await tx.get(ref);
    if (!s.exists) throw new AppError('NOT_REGISTERED');
    const count = ((s.get('freeViews') as number) ?? 0) + 1;
    tx.update(ref, { freeViews: FieldValue.increment(1) });
    const st = s.get('subscription.status');
    const subscribed = st === 'active' || st === 'grace';
    return { count, wallRequired: !subscribed && count > limit };
  });
}

/** The restaurant's permanent QR payload to print (owner or staff). */
export async function getRestaurantQr(deps: Deps, uid: string, rid: string) {
  const r = await deps.db.doc(`restaurants/${rid}`).get();
  if (!r.exists) throw new AppError('NOT_FOUND');
  const isOwner = r.get('ownerUid') === uid;
  const isStaff = isOwner || (await deps.db.doc(`restaurants/${rid}/staff/${uid}`).get()).exists;
  if (!isStaff) throw new AppError('FORBIDDEN');
  const version = typeof r.get('qrVersion') === 'number' ? (r.get('qrVersion') as number) : 1;
  return { payload: qrPayload(rid, makeQrToken(deps.qrSecret, rid, version)), version };
}

/** The owner replaces the QR (for example after it leaked): the old printout stops working at once. */
export async function regenerateRestaurantQr(deps: Deps, uid: string, rid: string) {
  const ref = deps.db.doc(`restaurants/${rid}`);
  const version = await deps.db.runTransaction(async (tx) => {
    const r = await tx.get(ref);
    if (!r.exists) throw new AppError('NOT_FOUND');
    if (r.get('ownerUid') !== uid) throw new AppError('FORBIDDEN');
    const next = (typeof r.get('qrVersion') === 'number' ? (r.get('qrVersion') as number) : 1) + 1;
    tx.update(ref, { qrVersion: next });
    return next;
  });
  return { payload: qrPayload(rid, makeQrToken(deps.qrSecret, rid, version)), version };
}
