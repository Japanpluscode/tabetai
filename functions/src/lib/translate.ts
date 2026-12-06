import { prompts } from './prompts';

export interface Translator {
  /** Translates the values of `texts` into English. Returns null when it could not (never throws). */
  toEnglish(texts: Record<string, string>): Promise<Record<string, string> | null>;
}

/** Strict validation: same keys, every value a short string. Anything odd becomes null. */
export function parseTranslation(text: string, keys: string[]): Record<string, string> | null {
  let j: unknown;
  try {
    j = JSON.parse(text);
  } catch {
    return null;
  }
  if (typeof j !== 'object' || j === null || Array.isArray(j)) return null;
  const o = j as Record<string, unknown>;
  const out: Record<string, string> = {};
  for (const k of keys) {
    const v = o[k];
    if (typeof v !== 'string') return null;
    out[k] = v.slice(0, 1000);
  }
  return out;
}

export class GeminiTranslator implements Translator {
  constructor(
    private readonly apiKey: string,
    private readonly model: string | (() => string),
    private readonly fetchFn: typeof fetch = fetch,
  ) {}

  async toEnglish(texts: Record<string, string>): Promise<Record<string, string> | null> {
    const keys = Object.keys(texts);
    if (keys.length === 0) return {};
    try {
      const res = await this.fetchFn(`https://generativelanguage.googleapis.com/v1beta/models/${typeof this.model === 'function' ? this.model() : this.model}:generateContent`, {
        method: 'POST',
        headers: { 'content-type': 'application/json', 'x-goog-api-key': this.apiKey },
        body: JSON.stringify({
          contents: [{ parts: [{ text: prompts.translate }, { text: JSON.stringify(texts) }] }],
          generationConfig: { responseMimeType: 'application/json', temperature: 0 },
        }),
      });
      if (!res.ok) return null;
      const body = (await res.json()) as { candidates?: { content?: { parts?: { text?: string }[] } }[] };
      const text = body.candidates?.[0]?.content?.parts?.[0]?.text;
      return text ? parseTranslation(text, keys) : null;
    } catch {
      return null;
    }
  }
}
