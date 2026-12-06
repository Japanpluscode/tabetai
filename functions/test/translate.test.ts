import { test, describe, beforeEach } from 'node:test';
import assert from 'node:assert/strict';
import { clearAll, db, makeEnv, seedRestaurant, Env, ts, NOON_JST } from './helpers';
import { translateTexts } from '../src/handlers/translate';
import { applyPrompts, prompts, DEFAULT_BILL_PROMPT, DEFAULT_TRANSLATE_PROMPT } from '../src/lib/prompts';
import { parseTranslation } from '../src/lib/translate';

let env: Env;
beforeEach(async () => {
  await clearAll();
  env = makeEnv();
  await seedRestaurant('r1');
  await db.doc('restaurants/r1/dishes/d1').set({ name: '豚骨ラーメン', description: '濃厚なスープ', hidden: false, order: 0, price: 900 });
  await db.doc('restaurants/r1/dishes/d2').set({ name: '秘密', description: '', hidden: true, order: 1, price: 1 });
  await db.doc('ratings/a').set({ rid: 'r1', comment: 'とても美味しい', createdAt: ts(NOON_JST), hidden: false });
  await db.doc('ratings/b').set({ rid: 'r1', comment: 'ひどい', createdAt: ts(new Date(NOON_JST.getTime() - 1000)), hidden: true });
});

describe('translateTexts', () => {
  test('menu: visible dishes only, name and description', async () => {
    const r = await translateTexts(env.deps, 'r1', 'menu');
    assert.deepEqual(Object.keys(r.items).sort(), ['d1.description', 'd1.name']);
    assert.equal(r.items['d1.name'], 'EN:豚骨ラーメン');
    assert.equal(r.cached, false);
  });
  test('reviews: hidden ones are never translated', async () => {
    const r = await translateTexts(env.deps, 'r1', 'reviews');
    assert.deepEqual(Object.keys(r.items), ['a']);
  });
  test('the second time comes from the cache, a change translates again', async () => {
    await translateTexts(env.deps, 'r1', 'menu');
    const again = await translateTexts(env.deps, 'r1', 'menu');
    assert.equal(again.cached, true);
    assert.equal(env.translator.calls, 1);
    await db.doc('restaurants/r1/dishes/d1').update({ name: '醤油ラーメン' });
    const changed = await translateTexts(env.deps, 'r1', 'menu');
    assert.equal(changed.cached, false);
    assert.equal(changed.items['d1.name'], 'EN:醤油ラーメン');
  });
  test('only approved restaurants and known kinds', async () => {
    await db.doc('restaurants/r1').update({ status: 'pending' });
    await assert.rejects(translateTexts(env.deps, 'r1', 'menu'));
    await assert.rejects(translateTexts(env.deps, 'r1', 'anything'));
  });
  test('a failed translation is an error and is not cached', async () => {
    env.translator.fail = true;
    await assert.rejects(translateTexts(env.deps, 'r1', 'menu'));
    env.translator.fail = false;
    assert.equal((await translateTexts(env.deps, 'r1', 'menu')).cached, false);
  });
});

describe('prompts live in Firestore', () => {
  test('defaults, valid override, and invalid override falls back', () => {
    applyPrompts(undefined);
    assert.equal(prompts.billExtract, DEFAULT_BILL_PROMPT);
    const mine = 'Read this bill and answer with JSON only. '.repeat(3);
    applyPrompts({ billExtract: mine, translate: 'short' });
    assert.equal(prompts.billExtract, mine);
    assert.equal(prompts.translate, DEFAULT_TRANSLATE_PROMPT);
    applyPrompts(undefined);
  });
  test('translation answers are validated', () => {
    assert.deepEqual(parseTranslation('{"a":"x"}', ['a']), { a: 'x' });
    assert.equal(parseTranslation('{"a":1}', ['a']), null);
    assert.equal(parseTranslation('[]', ['a']), null);
    assert.equal(parseTranslation('nope', ['a']), null);
  });
});
