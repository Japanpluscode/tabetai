import { AppError } from './errors';

/**
 * Each discount day has its own percent. Input: `dayPercents` {"2": 20, "4": 15} (keys = the chosen days),
 * or a single `percent` used for both days. Returns `percent` (the highest, used for ranking) and `dayPercents`.
 */
export function cleanDiscount(days: number[], percent: unknown, dayPercents: unknown, allowed: number[]): { percent: number; dayPercents: Record<string, number> } {
  const out: Record<string, number> = {};
  if (dayPercents !== undefined && dayPercents !== null) {
    if (typeof dayPercents !== 'object' || Array.isArray(dayPercents)) throw new AppError('INVALID_ARGUMENT');
    const m = dayPercents as Record<string, unknown>;
    if (Object.keys(m).length !== days.length) throw new AppError('INVALID_ARGUMENT');
    for (const d of days) {
      const v = Number(m[String(d)]);
      if (!allowed.includes(v)) throw new AppError('INVALID_ARGUMENT');
      out[String(d)] = v;
    }
  } else {
    const v = Number(percent);
    if (!allowed.includes(v)) throw new AppError('INVALID_ARGUMENT');
    for (const d of days) out[String(d)] = v;
  }
  return { percent: Math.max(...Object.values(out)), dayPercents: out };
}

/** The percent that applies on weekday [dow] (0 = Sunday). */
export function percentOn(r: { percent?: unknown; dayPercents?: unknown }, dow: number): number {
  const m = (r.dayPercents ?? {}) as Record<string, unknown>;
  const v = Number(m[String(dow)]);
  return v > 0 ? v : Number(r.percent) || 0;
}
