import { createHash } from 'node:crypto';
import exifr from 'exifr';
import { getStorage } from 'firebase-admin/storage';

export const sha256 = (b: Buffer) => createHash('sha256').update(b).digest('hex');

/** Where bill photos live. Injected so tests need no Cloud Storage. */
export interface BillStore {
  read(path: string): Promise<Buffer>;
  /** Removes a photo so the customer can upload a new one (storage rules are create-only). */
  delete(path: string): Promise<void>;
}

export const adminBillStore: BillStore = {
  async read(path) {
    const [buf] = await getStorage().bucket().file(path).download();
    return buf;
  },
  async delete(path) {
    await getStorage().bucket().file(path).delete({ ignoreNotFound: true });
  },
};

/** Capture time from EXIF, or null when the photo has none. */
export async function exifCaptureTime(image: Buffer): Promise<Date | null> {
  try {
    const t = await exifr.parse(image, ['DateTimeOriginal', 'CreateDate']);
    const d = t?.DateTimeOriginal ?? t?.CreateDate;
    if (!(d instanceof Date) || Number.isNaN(d.getTime())) return null;
    // EXIF has no time zone: the phone's wall clock. Read it as Japan time (blueprint: JST everywhere).
    return new Date(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate(), d.getHours(), d.getMinutes(), d.getSeconds()) - 9 * 3600 * 1000);
  } catch {
    return null;
  }
}
