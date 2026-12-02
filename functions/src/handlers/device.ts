import { Firestore } from 'firebase-admin/firestore';
import { AppError } from '../lib/errors';
import { MIN } from '../lib/time';
import { Deps, LIMITS } from './deps';

/** What the sign-in token says about how the user signed in (read from the verified ID token). */
export interface TokenInfo {
  phone?: string;
  /** Seconds since epoch of the last sign-in or re-sign-in. */
  authTime?: number;
  /** 'phone', 'password', 'google.com', 'apple.com' ... */
  provider?: string;
}

/**
 * Makes a phone "trusted" for this account. Only the newest `maxTrustedDevices` phones stay trusted
 * (default 1), so handing a login to someone else means a new SMS code every time it changes hands.
 */
export async function addTrustedDevice(db: Firestore, uid: string, deviceId: string, now: Date): Promise<void> {
  await db.runTransaction(async (tx) => {
    const ref = db.doc(`users/${uid}`);
    const s = await tx.get(ref);
    const list = ((s.get('trustedDevices') as { id: string; at: number }[] | undefined) ?? []).filter((d) => d.id !== deviceId);
    const next = [...list, { id: deviceId, at: now.getTime() }].sort((a, b) => b.at - a.at).slice(0, LIMITS.maxTrustedDevices);
    tx.update(ref, { trustedDevices: next, trustedDeviceIds: next.map((d) => d.id) });
  });
}

export function validDeviceId(id: unknown): id is string {
  return typeof id === 'string' && id.length >= 8 && id.length <= 100;
}

/**
 * The app calls this right after the user proved they own the account's phone number on this device
 * (SMS code sent to that number). Proof = the token was issued by a phone sign-in within the last 5 minutes
 * for exactly the phone stored on the account. Email, Google and Apple sign-ins can never trust a phone.
 */
export async function confirmDevice(deps: Deps, uid: string, deviceId: unknown, t: TokenInfo) {
  if (!validDeviceId(deviceId)) throw new AppError('INVALID_ARGUMENT');
  const user = await deps.db.doc(`users/${uid}`).get();
  if (!user.exists) throw new AppError('NOT_REGISTERED');
  const phone = user.get('phone') as string | undefined;
  if (!phone) throw new AppError('PHONE_REQUIRED');
  const now = deps.now();
  const fresh = typeof t.authTime === 'number' && now.getTime() - t.authTime * 1000 <= 5 * MIN && t.authTime * 1000 <= now.getTime() + MIN;
  if (t.provider !== 'phone' || t.phone !== phone || !fresh) throw new AppError('REAUTH_REQUIRED');
  await addTrustedDevice(deps.db, uid, deviceId, now);
  return { ok: true };
}
