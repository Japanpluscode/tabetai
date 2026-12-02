/** All product rules use Japan time (Asia/Tokyo, UTC+9, no daylight saving). Never the phone clock. */
const JST_MS = 9 * 3600 * 1000;

export const MIN = 60 * 1000;
export const DAY = 24 * 3600 * 1000;

/** Shifts so that getUTC* methods return Japan wall-clock values. */
const shifted = (d: Date) => new Date(d.getTime() + JST_MS);

export function jstWeekday(d: Date): number {
  return shifted(d).getUTCDay(); // 0 = Sunday
}

export function jstMinutesOfDay(d: Date): number {
  const s = shifted(d);
  return s.getUTCHours() * 60 + s.getUTCMinutes();
}

/** Start of the Japan day containing d, as a real instant. */
export function jstDayStart(d: Date): Date {
  const s = shifted(d);
  return new Date(Date.UTC(s.getUTCFullYear(), s.getUTCMonth(), s.getUTCDate()) - JST_MS);
}

/** 'yyyymm' key used by stamps. */
export function jstMonthKey(d: Date): string {
  const s = shifted(d);
  return `${s.getUTCFullYear()}${String(s.getUTCMonth() + 1).padStart(2, '0')}`;
}

/** 'yyyy-mm-dd' of the 1st of the month `monthsAhead` months after d's month (Japan time). */
export function jstFirstOfMonth(d: Date, monthsAhead: number): string {
  const s = shifted(d);
  const t = new Date(Date.UTC(s.getUTCFullYear(), s.getUTCMonth() + monthsAhead, 1));
  return `${t.getUTCFullYear()}-${String(t.getUTCMonth() + 1).padStart(2, '0')}-01`;
}

/** Instant of 00:00 JST on 'yyyy-mm-dd'. */
export function jstDateToInstant(ymd: string): Date {
  const [y, m, day] = ymd.split('-').map(Number);
  return new Date(Date.UTC(y, m - 1, day) - JST_MS);
}

export function jstDayOfMonth(d: Date): number {
  return shifted(d).getUTCDate();
}

/** 'yyyymmdd' in Japan time. */
export function jstDateKey(d: Date): string {
  const s = shifted(d);
  return `${s.getUTCFullYear()}${String(s.getUTCMonth() + 1).padStart(2, '0')}${String(s.getUTCDate()).padStart(2, '0')}`;
}
