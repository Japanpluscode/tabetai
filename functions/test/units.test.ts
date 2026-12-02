import { test } from 'node:test';
import assert from 'node:assert/strict';
import { distanceM, round4 } from '../src/lib/geo';
import { discountFor } from '../src/lib/money';
import { makeQrToken, verifyQrToken, qrPayload } from '../src/lib/qr';
import { jstDayStart, jstFirstOfMonth, jstMinutesOfDay, jstMonthKey, jstWeekday, jstDateToInstant } from '../src/lib/time';
import { parseReading, GeminiBillReader } from '../src/lib/ocr';
import { render } from '../src/lib/notify';

test('discount is floored and never negative', () => {
  assert.deepEqual(discountFor(2380, 20), { discountAmount: 476, payable: 1904 });
  assert.equal(discountFor(999, 15).discountAmount, 149);
  assert.equal(discountFor(300, 15).discountAmount, 45);
  for (const p of [15, 18, 20, 22, 25]) for (const b of [300, 1001, 99999, 200000]) {
    const d = discountFor(b, p);
    assert.equal(d.discountAmount + d.payable, b);
    assert.ok(Number.isInteger(d.discountAmount) && d.payable > 0);
  }
});

test('distance: 100 m north is about 100 m', () => {
  const d = distanceM(35.6586, 139.7454, 35.6586 + 100 / 111_320, 139.7454);
  assert.ok(Math.abs(d - 100) < 1, String(d));
  assert.equal(distanceM(1, 1, 1, 1), 0);
});

test('round4 keeps 4 decimals', () => assert.equal(round4(35.658612345), 35.6586));

test('JST: weekday, day start and month key cross the UTC boundary', () => {
  const lateUtc = new Date('2026-12-01T15:30:00Z'); // 00:30 Wed 2 Dec in Japan
  assert.equal(jstWeekday(lateUtc), 3);
  assert.equal(jstDayStart(lateUtc).toISOString(), '2026-12-01T15:00:00.000Z');
  assert.equal(jstMonthKey(new Date('2026-11-30T15:00:00Z')), '202612');
  assert.equal(jstMonthKey(new Date('2026-11-30T14:59:59Z')), '202611');
  assert.equal(jstMinutesOfDay(new Date('2026-12-02T03:00:00Z')), 12 * 60);
  assert.equal(jstFirstOfMonth(new Date('2026-12-15T00:00:00Z'), 1), '2027-01-01');
  assert.equal(jstFirstOfMonth(new Date('2026-12-15T00:00:00Z'), 2), '2027-02-01');
  assert.equal(jstDateToInstant('2027-01-01').toISOString(), '2026-12-31T15:00:00.000Z');
});

test('QR token: permanent per restaurant, tamper-proof, replaceable', () => {
  const err = (fn: () => void) => { try { fn(); } catch (e: any) { return e.details.code; } return 'none'; };
  const t1 = makeQrToken('s', 'r1', 1);
  assert.equal(makeQrToken('s', 'r1', 1), t1, 'same every time: it can be printed');
  verifyQrToken('s', 'r1', t1, 1);
  assert.notEqual(makeQrToken('s', 'r2', 1), t1);
  assert.equal(err(() => verifyQrToken('s', 'r2', t1, 1)), 'QR_INVALID', 'another restaurant');
  assert.equal(err(() => verifyQrToken('other-secret', 'r1', t1, 1)), 'QR_INVALID', 'forged with another secret');
  assert.equal(err(() => verifyQrToken('s', 'r1', t1.slice(0, -2) + 'xx', 1)), 'QR_INVALID', 'tampered');
  for (const bad of ['garbage', '', undefined, null, 42]) assert.equal(err(() => verifyQrToken('s', 'r1', bad, 1)), 'QR_INVALID', String(bad));
  // the owner replaced the QR: the printout of version 1 is "out of date", not "not a Tabetai code"
  const t2 = makeQrToken('s', 'r1', 2);
  assert.notEqual(t1, t2);
  verifyQrToken('s', 'r1', t2, 2);
  assert.equal(err(() => verifyQrToken('s', 'r1', t1, 2)), 'QR_EXPIRED');
  assert.equal(err(() => verifyQrToken('s', 'r1', t2, 1)), 'QR_INVALID', 'a version from the future is not valid');
  assert.equal(qrPayload('r1', 'abc'), 'tabetai://r/r1?t=abc');
});

test('parseReading accepts only sane answers', () => {
  assert.deepEqual(parseReading('{"total":2380,"date":"2026-12-02","restaurantName":"A"}'), { total: 2380, date: '2026-12-02', restaurantName: 'A' });
  assert.equal(parseReading('{"total":null,"date":null,"restaurantName":null}'), null);
  assert.equal(parseReading('nope'), null);
  assert.equal(parseReading('[]'), null);
  assert.equal(parseReading('{"total":-5}'), null);
  assert.equal(parseReading('{"total":12.5}'), null);
  assert.equal(parseReading('{"total":"2000"}'), null);
  assert.equal(parseReading('{"total":99999999999}'), null);
  assert.equal(parseReading('{"total":1000,"date":"tomorrow"}')?.date, null);
});

test('Gemini reader: sends the image and key as a header, handles errors', async () => {
  let seen: any;
  const ok = new GeminiBillReader('KEY', 'm1', (async (url: any, init: any) => {
    seen = { url: String(url), init };
    return { ok: true, json: async () => ({ candidates: [{ content: { parts: [{ text: '{"total":1500,"date":null,"restaurantName":null}' }] } }] }) };
  }) as any);
  assert.equal((await ok.read(Buffer.from('img')))?.total, 1500);
  assert.ok(seen.url.endsWith('/models/m1:generateContent'));
  assert.ok(!seen.url.includes('KEY'), 'key must not be in the URL');
  assert.equal(seen.init.headers['x-goog-api-key'], 'KEY');
  assert.ok(seen.init.body.includes(Buffer.from('img').toString('base64')));
  const bad = new GeminiBillReader('K', 'm', (async () => ({ ok: false })) as any);
  assert.equal(await bad.read(Buffer.from('x')), null);
  const boom = new GeminiBillReader('K', 'm', (async () => { throw new Error('net'); }) as any);
  assert.equal(await boom.read(Buffer.from('x')), null);
});

test('notification text is localized and filled', () => {
  assert.equal(render('N1', 'en', { saved: 476, restaurant: 'Tower' }).body, 'You saved ¥476 at Tower.');
  assert.equal(render('N1', 'ja', { saved: 476, restaurant: 'タワー' }).body, 'タワーで¥476お得になりました。');
  assert.equal(render('N3', 'en', { restaurant: 'T', date: '2027-01-01' }).title, 'Coupon unlocked!');
});
