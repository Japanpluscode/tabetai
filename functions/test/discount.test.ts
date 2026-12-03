import { test } from 'node:test';
import assert from 'node:assert/strict';
import { cleanDiscount, percentOn } from '../src/lib/discount';

const ALLOWED = [15, 18, 20, 22, 25];

test('one percent for both days', () => {
  assert.deepEqual(cleanDiscount([2, 4], 20, undefined, ALLOWED), { percent: 20, dayPercents: { '2': 20, '4': 20 } });
});
test('each day has its own percent, the highest is the headline', () => {
  assert.deepEqual(cleanDiscount([2, 4], undefined, { '2': 15, '4': 25 }, ALLOWED), { percent: 25, dayPercents: { '2': 15, '4': 25 } });
});
test('a percent that is not offered, a missing day or an extra day is refused', () => {
  assert.throws(() => cleanDiscount([2, 4], 21, undefined, ALLOWED));
  assert.throws(() => cleanDiscount([2, 4], undefined, { '2': 15 }, ALLOWED));
  assert.throws(() => cleanDiscount([2, 4], undefined, { '2': 15, '3': 15 }, ALLOWED));
  assert.throws(() => cleanDiscount([2, 4], undefined, { '2': 15, '4': 99 }, ALLOWED));
});
test('percentOn uses the day, and falls back to the old single percent', () => {
  assert.equal(percentOn({ percent: 25, dayPercents: { '2': 15, '4': 25 } }, 2), 15);
  assert.equal(percentOn({ percent: 20 }, 4), 20);
});
