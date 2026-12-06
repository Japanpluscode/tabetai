import { Firestore } from 'firebase-admin/firestore';
import { BillStore } from '../lib/bill';
import { BillReader } from '../lib/ocr';
import { Pusher } from '../lib/notify';
import { StoreVerifier } from './billing';
import { Translator } from '../lib/translate';

/** Everything a handler needs from the outside world. Tests pass fakes. */
export interface Deps {
  db: Firestore;
  now: () => Date;
  qrSecret: string;
  reader: BillReader;
  translator: Translator;
  bills: BillStore;
  pusher: Pusher;
  /** Real capture instant of the photo, or null when unknown. */
  exif: (image: Buffer) => Promise<Date | null>;
  verifier: StoreVerifier;
  /** Removes the sign-in account (frees the phone number). */
  deleteAuthUser: (uid: string) => Promise<void>;
}

/** Defaults. Some can be changed live from Firestore `config/app` (see lib/config.ts); the rest are fixed. */
export const DEFAULT_LIMITS = {
  geofenceDefaultM: 50,
  maxAccuracyM: 30,
  maxFixAgeMs: 60_000,
  visitMinutes: 15,
  startsPerHour: 10,
  stampsForCoupon: 4,
  couponPercent: 25,
  couponDays: 30,
  strikesToSuspend: 3,
  suspendDays: 7,
  travelKm: 2,
  travelMinutes: 20,
  exifMaxAgeMs: 5 * 60_000,
  ocrMismatch: 0.05,
  maxRetakes: 2,
  maxTrustedDevices: 1,
  minBill: 300,
  maxNoBill: 10_000, // largest typed-in total when there is no bill photo
  maxBill: 200_000,
};
export type Limits = typeof DEFAULT_LIMITS;
export const LIMITS: Limits = { ...DEFAULT_LIMITS };
