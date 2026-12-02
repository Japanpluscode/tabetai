import { FieldValue, Timestamp } from 'firebase-admin/firestore';
import { AppError } from '../lib/errors';
import { makeQrToken, qrPayload } from '../lib/qr';
import { notify } from '../lib/notify';
import { Deps } from './deps';
import { applyStaffInvites } from './restaurant';

export async function hasProfile(deps: Deps, uid: string) {
  return { exists: (await deps.db.doc(`users/${uid}`).get()).exists };
}

export async function registerUser(deps: Deps, uid: string, phone: string | undefined, i: { name: string; email?: string; lang?: string }) {
  const name = (i.name ?? '').trim();
  const email = (i.email ?? '').trim();
  if (!phone) throw new AppError('FORBIDDEN'); // phone sign-in is required (one account per number)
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
  await applyStaffInvites(deps, uid, phone, name);
  await notify(deps.db, deps.pusher, uid, 'N19', {}, '/home', now, false);
  return { uid, name, email, lang, phone };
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

/** Current signed QR for the restaurant (owner or staff only). */
export async function rotateQrSlot(deps: Deps, uid: string, rid: string) {
  const r = await deps.db.doc(`restaurants/${rid}`).get();
  if (!r.exists) throw new AppError('NOT_FOUND');
  const isOwner = r.get('ownerUid') === uid;
  const isStaff = isOwner || (await deps.db.doc(`restaurants/${rid}/staff/${uid}`).get()).exists;
  if (!isStaff) throw new AppError('FORBIDDEN');
  const { token, validUntil } = makeQrToken(deps.qrSecret, rid, deps.now());
  return { payload: qrPayload(rid, token), validUntil: validUntil.getTime() };
}
