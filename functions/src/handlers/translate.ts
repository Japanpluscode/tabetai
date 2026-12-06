import { createHash } from 'node:crypto';
import { Timestamp } from 'firebase-admin/firestore';
import { AppError } from '../lib/errors';
import { Deps } from './deps';

/**
 * "See in English" for the menu and the reviews of one restaurant. The server reads the texts itself (the app only
 * names the restaurant and the kind), so this cannot be used as a free translator. Results are cached until the
 * source texts change, so Gemini is called at most once per change.
 */
export async function translateTexts(deps: Deps, rid: string, kind: string): Promise<{ items: Record<string, string>; cached: boolean }> {
  if (!rid || (kind !== 'menu' && kind !== 'reviews')) throw new AppError('INVALID_ARGUMENT');
  const { db } = deps;
  const rest = await db.doc(`restaurants/${rid}`).get();
  if (!rest.exists || rest.get('status') !== 'approved') throw new AppError('NOT_FOUND');

  const source: Record<string, string> = {};
  if (kind === 'menu') {
    const dishes = await db.collection(`restaurants/${rid}/dishes`).where('hidden', '==', false).get();
    for (const d of dishes.docs) {
      const name = String(d.get('name') ?? '').trim();
      const desc = String(d.get('description') ?? '').trim();
      if (name) source[`${d.id}.name`] = name;
      if (desc) source[`${d.id}.description`] = desc;
    }
  } else {
    const rs = await db.collection('ratings').where('rid', '==', rid).orderBy('createdAt', 'desc').limit(30).get();
    let n = 0;
    for (const r of rs.docs) {
      if (r.get('hidden') === true || n >= 10) continue;
      const c = String(r.get('comment') ?? '').trim();
      if (c) {
        source[r.id] = c;
        n++;
      }
    }
  }
  const keys = Object.keys(source);
  if (keys.length === 0) return { items: {}, cached: true };

  const hash = createHash('sha1').update(JSON.stringify(source)).digest('hex');
  const ref = db.doc(`translations/${rid}_${kind}`);
  const hit = await ref.get();
  if (hit.exists && hit.get('hash') === hash) return { items: hit.get('items') as Record<string, string>, cached: true };

  const out = await deps.translator.toEnglish(source);
  if (!out) throw new AppError('GENERIC');
  await ref.set({ hash, items: out, updatedAt: Timestamp.fromDate(deps.now()) });
  return { items: out, cached: false };
}
