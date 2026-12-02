import { createHmac, timingSafeEqual } from 'node:crypto';
import { AppError } from './errors';

/**
 * One permanent QR per restaurant, printed by the owner. It proves nothing by itself: the server also checks
 * the phone's location, a fresh bill photo and the daily limits. If a code leaks, the owner makes a new one
 * (version + 1) and the old printout stops working.
 */
const MAX_OLD_VERSIONS = 50;

const sig = (secret: string, rid: string, version: number) =>
  createHmac('sha256', secret).update(`${rid}:${version}`).digest('base64url').slice(0, 32);

const same = (a: string, b: string) => {
  const x = Buffer.from(a), y = Buffer.from(b);
  return x.length === y.length && timingSafeEqual(x, y);
};

export function makeQrToken(secret: string, rid: string, version: number): string {
  return sig(secret, rid, version);
}

export function qrPayload(rid: string, token: string): string {
  return `tabetai://r/${rid}?t=${token}`;
}

/** Throws QR_INVALID (not ours / wrong restaurant) or QR_EXPIRED (a printout the owner has replaced). */
export function verifyQrToken(secret: string, rid: string, token: unknown, version: number): void {
  if (typeof token !== 'string' || !token) throw new AppError('QR_INVALID');
  if (same(token, sig(secret, rid, version))) return;
  for (let v = Math.max(1, version - MAX_OLD_VERSIONS); v < version; v++) {
    if (same(token, sig(secret, rid, v))) throw new AppError('QR_EXPIRED');
  }
  throw new AppError('QR_INVALID');
}
