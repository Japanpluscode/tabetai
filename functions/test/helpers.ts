import { initializeApp, getApps } from 'firebase-admin/app';
import { Firestore, Timestamp, getFirestore } from 'firebase-admin/firestore';
import { BillStore } from '../src/lib/bill';
import { BillReader, BillReading } from '../src/lib/ocr';
import { Translator } from '../src/lib/translate';
import { Pusher } from '../src/lib/notify';
import { Deps } from '../src/handlers/deps';
import { makeQrToken } from '../src/lib/qr';
import * as scan from '../src/handlers/scan';
import { StoreVerifier, VerifiedPurchase, unconfiguredVerifier } from '../src/handlers/billing';

export const SECRET = 'test-secret';
export const PROJECT = 'demo-tabetai';
export const db: Firestore = (() => {
  if (getApps().length === 0) initializeApp({ projectId: PROJECT });
  return getFirestore();
})();

/** Wednesday 2 Dec 2026, 12:00 Japan time. Discount days in the fixtures include Wednesday (3). */
export const NOON_JST = new Date('2026-12-02T03:00:00Z');

export async function clearAll() {
  const host = process.env.FIRESTORE_EMULATOR_HOST!;
  await fetch(`http://${host}/emulator/v1/projects/${PROJECT}/databases/(default)/documents`, { method: 'DELETE' });
}

export const TOWER = { lat: 35.6586, lng: 139.7454 };

export class Clock {
  constructor(public t: Date = NOON_JST) {}
  now = () => new Date(this.t);
  advance(ms: number) { this.t = new Date(this.t.getTime() + ms); }
  set(iso: string) { this.t = new Date(iso); }
}

export class FakeTranslator implements Translator {
  calls = 0;
  fail = false;
  async toEnglish(texts: Record<string, string>) {
    this.calls++;
    if (this.fail) return null;
    return Object.fromEntries(Object.entries(texts).map(([k, v]) => [k, `EN:${v}`]));
  }
}

export class FakeReader implements BillReader {
  /** Queue of readings (null = unreadable). The last one repeats. */
  queue: (BillReading | null)[] = [];
  calls = 0;
  async read(): Promise<BillReading | null> {
    this.calls++;
    const r = this.queue.length > 1 ? this.queue.shift()! : this.queue[0] ?? null;
    return r;
  }
  total(n: number) { this.queue = [{ total: n, date: null, restaurantName: null }]; }
}

export class FakeBills implements BillStore {
  files = new Map<string, Buffer>();
  deleted: string[] = [];
  async read(path: string) {
    const b = this.files.get(path);
    if (!b) throw new Error('missing');
    return b;
  }
  async delete(path: string) { this.files.delete(path); this.deleted.push(path); }
}

export class FakePusher implements Pusher {
  sent: { uid: string; title: string; body: string; link: string; lang: string }[] = [];
  async send(uid: string, m: { title: string; body: string; link: string; lang: 'en' | 'ja'; channel: string }) { this.sent.push({ uid, ...m }); }
}

export class FakeVerifier implements StoreVerifier {
  result: VerifiedPurchase | null = null;
  async verify() { return this.result ? this.result : unconfiguredVerifier.verify({} as any); }
}

export interface Env { translator: FakeTranslator; verifier: FakeVerifier; authDeleted: string[]; deps: Deps; clock: Clock; reader: FakeReader; bills: FakeBills; pusher: FakePusher; exifAt: { t: Date | null | 'now' } }

export function makeEnv(): Env {
  const clock = new Clock();
  const reader = new FakeReader();
  const translator = new FakeTranslator();
  const bills = new FakeBills();
  const pusher = new FakePusher();
  const exifAt: Env['exifAt'] = { t: 'now' };
  const verifier = new FakeVerifier();
  const authDeleted: string[] = [];
  const deps: Deps = {
    db, now: clock.now, qrSecret: SECRET, reader, translator, bills, pusher,
    exif: async () => (exifAt.t === 'now' ? clock.now() : exifAt.t),
    verifier, deleteAuthUser: async (uid) => { authDeleted.push(uid); },
  };
  reader.total(2000);
  return { translator, deps, clock, reader, bills, pusher, exifAt, verifier, authDeleted };
}

export const ts = (d: Date) => Timestamp.fromDate(d);

export async function seedUser(uid: string, extra: Record<string, unknown> = {}) {
  await db.doc(`users/${uid}`).set({
    name: 'Hana', phone: '+819012345678', email: '', lang: 'en', role: 'customer', freeViews: 0, strikes: 0,
    subscription: { status: 'active' }, notifPrefs: {}, trustedDeviceIds: ['dev1'], ...extra,
  });
}

export async function seedRestaurant(rid = 'r1', extra: Record<string, unknown> = {}) {
  await db.doc(`restaurants/${rid}`).set({
    nameJa: '東京タワー食堂', nameEn: 'Tower Diner', category: 'diner', address: 'Tokyo', status: 'approved', ownerUid: 'owner1',
    ...TOWER, radiusM: 100, percent: 20, minPurchase: 1000, discountDays: [3, 5], hours: {}, plan: 'free', ...extra,
  });
}

export const nearTower = { ...TOWER, accuracy: 10, deviceId: 'dev1' };

export function qrFor(env: Env, rid = 'r1') {
  return makeQrToken(SECRET, rid, 1);
}

/** Full happy path up to a started visit. */
export async function start(env: Env, uid = 'u1', rid = 'r1', couponId?: string) {
  return scan.startVisit(env.deps, uid, { rid, ...nearTower, qrToken: qrFor(env, rid), deviceId: 'dev1', couponId });
}

/** Uploads a photo, then submits it. */
export async function bill(env: Env, visitId: string, amount: number, photo = `photo-${visitId}-${amount}`) {
  env.bills.files.set(`visits/${visitId}/bill.jpg`, Buffer.from(photo));
  return scan.submitBill(env.deps, 'u1', { visitId, amount, billPath: `visits/${visitId}/bill.jpg` });
}

export async function code(p: Promise<unknown>): Promise<{ code: string; details: any }> {
  try {
    await p;
  } catch (e: any) {
    return { code: e.details?.code ?? e.message, details: e.details };
  }
  throw new Error('expected an AppError but the call succeeded');
}
