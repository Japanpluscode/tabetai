import { Firestore } from 'firebase-admin/firestore';
import { DEFAULT_LIMITS, LIMITS, Limits } from '../handlers/deps';
import { applyPrompts } from './prompts';

/**
 * Settings that can be changed live in Firestore `config/app`, with no deploy and no store release.
 * Never put secrets there: signed-in users can read that document.
 *
 *   geminiModel: "gemini-2.5-flash"          which Gemini model reads the bills
 *   limits: { startsPerHour: 10, ... }       only the keys listed in RANGES below
 *   freeViewLimit: 5                         (read directly by the paywall counter)
 */
export const runtime = { geminiModel: 'gemini-2.5-flash' };
export const DEFAULT_MODEL = 'gemini-2.5-flash';

/** Allowed values for each tunable limit. Anything outside is ignored, so a typo cannot break scanning. */
export const RANGES: Partial<Record<keyof Limits, [number, number]>> = {
  maxAccuracyM: [10, 200],
  visitMinutes: [5, 60],
  startsPerHour: [1, 100],
  strikesToSuspend: [1, 10],
  suspendDays: [1, 30],
  travelKm: [1, 50],
  travelMinutes: [5, 120],
  ocrMismatch: [0.01, 0.5],
  maxRetakes: [0, 5],
  maxTrustedDevices: [1, 5],
  minBill: [100, 5000],
  maxBill: [10_000, 5_000_000],
};
// Not tunable here on purpose: stampsForCoupon and couponPercent (the app texts say 4 stamps and 25%).

const MODEL_RE = /^[a-z0-9][a-z0-9._-]{1,59}$/i;

/** Rebuilds LIMITS and the model from defaults + the config document. Removing a key reverts it. */
export function applyConfig(cfg: Record<string, unknown> | undefined): void {
  Object.assign(LIMITS, DEFAULT_LIMITS);
  runtime.geminiModel = DEFAULT_MODEL;
  if (!cfg) return;
  if (typeof cfg.geminiModel === 'string' && MODEL_RE.test(cfg.geminiModel)) runtime.geminiModel = cfg.geminiModel;
  const l = cfg.limits;
  if (l && typeof l === 'object') {
    for (const [k, range] of Object.entries(RANGES)) {
      const v = (l as Record<string, unknown>)[k];
      if (typeof v === 'number' && Number.isFinite(v) && v >= range![0] && v <= range![1]) (LIMITS as Record<string, number>)[k] = v;
    }
  }
}

let loadedAt = 0;
const TTL_MS = 60_000;

/** One read at most every 60 s per running instance (about 1,500 reads a day even under steady use). */
export async function refreshConfig(db: Firestore, now: Date, force = false): Promise<void> {
  if (!force && now.getTime() - loadedAt < TTL_MS) return;
  loadedAt = now.getTime();
  try {
    applyConfig((await db.doc('config/app').get()).data());
    applyPrompts((await db.doc('serverConfig/prompts').get()).data());
  } catch {
    // keep the previous values if Firestore is unreachable
  }
}

export function resetConfigCache(): void {
  loadedAt = 0;
  applyConfig(undefined);
  applyPrompts(undefined);
}
