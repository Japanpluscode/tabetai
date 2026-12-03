const { test, before, after, beforeEach } = require('node:test');
const assert = require('node:assert');
const fs = require('fs');
const path = require('path');
const {
  initializeTestEnvironment, assertFails, assertSucceeds,
} = require('@firebase/rules-unit-testing');
const { doc, getDoc, setDoc, updateDoc, deleteDoc, collection, getDocs, query, where } = require('firebase/firestore');
const { ref, uploadBytes, getBytes } = require('firebase/storage');

const root = path.join(__dirname, '..', '..');
let env;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-tabetai',
    firestore: { rules: fs.readFileSync(path.join(root, 'firestore.rules'), 'utf8'), host: '127.0.0.1', port: 8080 },
    storage: { rules: fs.readFileSync(path.join(root, 'storage.rules'), 'utf8'), host: '127.0.0.1', port: 9199 },
  });
});
after(async () => env && env.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  await env.clearStorage();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'users/alice'), { name: 'A', email: 'a@x', lang: 'en', freeViews: 0, role: 'customer', subscription: { status: 'none' }, strikes: 0 });
    await setDoc(doc(db, 'users/bob'), { name: 'B' });
    await setDoc(doc(db, 'users/alice/notifications/n1'), { read: false, title: 't' });
    await setDoc(doc(db, 'restaurants/r1'), { status: 'approved', ownerUid: 'owner', percent: 20, nameJa: '店' });
    await setDoc(doc(db, 'restaurants/r2'), { status: 'pending', ownerUid: 'owner2' });
    await setDoc(doc(db, 'restaurants/r1/staff/staff1'), { role: 'staff' });
    await setDoc(doc(db, 'visits/v1'), { uid: 'alice', rid: 'r1', status: 'started' });
    await setDoc(doc(db, 'stamps/s1'), { uid: 'alice', count: 1 });
    await setDoc(doc(db, 'coupons/c1'), { uid: 'alice', status: 'available' });
    await setDoc(doc(db, 'reports/rep1'), { uid: 'alice' });
  });
});

const as = (uid) => env.authenticatedContext(uid).firestore();
const anon = () => env.unauthenticatedContext().firestore();

// ---- users
test('user reads own profile, not others', async () => {
  await assertSucceeds(getDoc(doc(as('alice'), 'users/alice')));
  await assertFails(getDoc(doc(as('alice'), 'users/bob')));
  await assertFails(getDoc(doc(anon(), 'users/alice')));
});

test('user may change only name, email, avatar, lang, notifPrefs', async () => {
  const d = doc(as('alice'), 'users/alice');
  await assertSucceeds(updateDoc(d, { name: 'New', lang: 'ja', notifPrefs: { a: true } }));
  for (const bad of [{ freeViews: 99 }, { subscription: { status: 'active' } }, { strikes: 0, role: 'owner' }, { role: 'owner' }, { suspendedUntil: 1 }]) {
    await assertFails(updateDoc(d, bad));
  }
});

test('user cannot update someone else', async () => {
  await assertFails(updateDoc(doc(as('bob'), 'users/alice'), { name: 'x' }));
});

test('notifications: own read, mark read only, delete ok', async () => {
  const d = doc(as('alice'), 'users/alice/notifications/n1');
  await assertSucceeds(getDoc(d));
  await assertSucceeds(updateDoc(d, { read: true }));
  await assertFails(updateDoc(d, { title: 'hacked' }));
  await assertFails(getDoc(doc(as('bob'), 'users/alice/notifications/n1')));
  await assertSucceeds(deleteDoc(d));
});

test('devices: only the user', async () => {
  await assertSucceeds(setDoc(doc(as('alice'), 'users/alice/devices/d1'), { fcmToken: 't' }));
  await assertFails(setDoc(doc(as('bob'), 'users/alice/devices/d1'), { fcmToken: 't' }));
});

// ---- restaurants
test('restaurants: approved readable by signed-in users only', async () => {
  await assertSucceeds(getDoc(doc(as('alice'), 'restaurants/r1')));
  await assertFails(getDoc(doc(anon(), 'restaurants/r1')));
});

test('restaurants: pending hidden from customers, visible to its owner', async () => {
  await assertFails(getDoc(doc(as('alice'), 'restaurants/r2')));
  await assertSucceeds(getDoc(doc(as('owner2'), 'restaurants/r2')));
});

test('restaurants: list query for approved works', async () => {
  await assertSucceeds(getDocs(query(collection(as('alice'), 'restaurants'), where('status', '==', 'approved'))));
});

test('owner edits profile fields but never discount fields', async () => {
  const d = doc(as('owner'), 'restaurants/r1');
  await assertSucceeds(updateDoc(d, { address: 'Tokyo' }));
  for (const f of ['percent', 'minPurchase', 'discountDays', 'pendingChange', 'lastDiscountChangeAt', 'status', 'ownerUid', 'ratingAvg', 'ratingCount', 'plan', 'premium', 'qrVersion']) {
    await assertFails(updateDoc(d, { [f]: 1 }));
  }
});

test('non-owner cannot edit restaurant', async () => {
  await assertFails(updateDoc(doc(as('alice'), 'restaurants/r1'), { address: 'x' }));
});

test('dishes: owner and staff write, customer read-only', async () => {
  await assertSucceeds(setDoc(doc(as('owner'), 'restaurants/r1/dishes/d1'), { name: 'a', price: 1 }));
  await assertSucceeds(setDoc(doc(as('staff1'), 'restaurants/r1/dishes/d2'), { name: 'a', price: 1 }));
  await assertFails(setDoc(doc(as('alice'), 'restaurants/r1/dishes/d3'), { name: 'a', price: 1 }));
  await assertSucceeds(getDoc(doc(as('alice'), 'restaurants/r1/dishes/d1')));
});

test('staff list: owner reads, nobody writes', async () => {
  await assertSucceeds(getDoc(doc(as('owner'), 'restaurants/r1/staff/staff1')));
  await assertFails(getDoc(doc(as('alice'), 'restaurants/r1/staff/staff1')));
  await assertFails(setDoc(doc(as('owner'), 'restaurants/r1/staff/x'), { role: 'manager' }));
});

// ---- server-written collections
test('visits: customer, owner and staff read; nobody writes', async () => {
  await assertSucceeds(getDoc(doc(as('alice'), 'visits/v1')));
  await assertSucceeds(getDoc(doc(as('owner'), 'visits/v1')));
  await assertSucceeds(getDoc(doc(as('staff1'), 'visits/v1')));
  await assertFails(getDoc(doc(as('bob'), 'visits/v1')));
  await assertFails(setDoc(doc(as('alice'), 'visits/v2'), { uid: 'alice', rid: 'r1' }));
  await assertFails(updateDoc(doc(as('alice'), 'visits/v1'), { status: 'approved' }));
  await assertFails(updateDoc(doc(as('owner'), 'visits/v1'), { billTotal: 1 }));
});

test('stamps and coupons: own read, no writes', async () => {
  for (const p of ['stamps/s1', 'coupons/c1']) {
    await assertSucceeds(getDoc(doc(as('alice'), p)));
    await assertFails(getDoc(doc(as('bob'), p)));
    await assertFails(updateDoc(doc(as('alice'), p), { count: 4, status: 'used' }));
  }
  await assertFails(setDoc(doc(as('alice'), 'coupons/new'), { uid: 'alice', status: 'available' }));
});

test('ratings readable, never client-written', async () => {
  await assertFails(setDoc(doc(as('alice'), 'ratings/v1'), { uid: 'alice', stars: 5 }));
});

test('reports, billHashes closed; config read-only', async () => {
  await assertFails(getDoc(doc(as('alice'), 'reports/rep1')));
  await assertFails(setDoc(doc(as('alice'), 'reports/x'), { a: 1 }));
  await assertFails(getDoc(doc(as('alice'), 'billHashes/h')));
  await assertSucceeds(getDoc(doc(as('alice'), 'config/app')));
  await assertFails(setDoc(doc(as('alice'), 'config/app'), { freeViewLimit: 999 }));
});

// ---- storage
const jpeg = new Uint8Array([0xff, 0xd8, 0xff, 0xd9]);
const st = (uid) => env.authenticatedContext(uid).storage();

test('storage: owner of a started visit uploads a JPEG once', async () => {
  const r = ref(st('alice'), 'visits/v1/bill.jpg');
  await assertSucceeds(uploadBytes(r, jpeg, { contentType: 'image/jpeg' }));
  await assertFails(uploadBytes(r, jpeg, { contentType: 'image/jpeg' })); // no overwrite
});

test('storage: wrong user, wrong type, too big, anonymous are refused', async () => {
  await assertFails(uploadBytes(ref(st('bob'), 'visits/v1/bill.jpg'), jpeg, { contentType: 'image/jpeg' }));
  await assertFails(uploadBytes(ref(st('alice'), 'visits/v1/bill.jpg'), jpeg, { contentType: 'image/png' }));
  await assertFails(uploadBytes(ref(st('alice'), 'visits/v1/bill.jpg'), new Uint8Array(5 * 1024 * 1024 + 1), { contentType: 'image/jpeg' }));
  await assertFails(uploadBytes(ref(env.unauthenticatedContext().storage(), 'visits/v1/bill.jpg'), jpeg, { contentType: 'image/jpeg' }));
});

test('storage: bill upload refused once the visit is no longer started', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'visits/v1'), { uid: 'alice', rid: 'r1', status: 'approved' });
  });
  await assertFails(uploadBytes(ref(st('alice'), 'visits/v1/bill.jpg'), jpeg, { contentType: 'image/jpeg' }));
});

test('storage: only the visit owner reads the bill', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await uploadBytes(ref(ctx.storage(), 'visits/v1/bill.jpg'), jpeg, { contentType: 'image/jpeg' });
  });
  await assertSucceeds(getBytes(ref(st('alice'), 'visits/v1/bill.jpg')));
  await assertFails(getBytes(ref(st('bob'), 'visits/v1/bill.jpg')));
});

test('storage: restaurant photos must be images under 5 MB', async () => {
  await assertFails(uploadBytes(ref(st('owner'), 'restaurants/r1/a.pdf'), jpeg, { contentType: 'application/pdf' }));
  await assertFails(uploadBytes(ref(st('owner'), 'restaurants/r1/big.jpg'), new Uint8Array(5 * 1024 * 1024 + 1), { contentType: 'image/jpeg' }));
  await assertSucceeds(uploadBytes(ref(st('owner'), 'restaurants/r1/ok.png'), jpeg, { contentType: 'image/png' }));
});

test('storage: the business license is write-only for the owner and never public', async () => {
  const lic = (uid) => ref(st(uid), 'restaurant-private/r1/license.jpg');
  await assertSucceeds(uploadBytes(lic('owner'), jpeg, { contentType: 'image/jpeg' }));
  await assertFails(getBytes(lic('owner')));
  await assertFails(getBytes(ref(env.unauthenticatedContext().storage(), 'restaurant-private/r1/license.jpg')));
  await assertFails(uploadBytes(lic('alice'), jpeg, { contentType: 'image/jpeg' }));
  await assertFails(uploadBytes(lic('owner'), jpeg, { contentType: 'image/png' }));
});

test('firestore: staff invites, subscriptions and counters are closed to clients', async () => {
  for (const p of ['staffInvites/x', 'subscriptions/x', 'counters/reports']) {
    await assertFails(getDoc(doc(as('alice'), p)));
    await assertFails(setDoc(doc(as('alice'), p), { a: 1 }));
  }
});

test('storage: restaurant photos public read, owner write only', async () => {
  await assertSucceeds(uploadBytes(ref(st('owner'), 'restaurants/r1/cover.jpg'), jpeg, { contentType: 'image/jpeg' }));
  await assertFails(uploadBytes(ref(st('alice'), 'restaurants/r1/cover2.jpg'), jpeg, { contentType: 'image/jpeg' }));
  await assertSucceeds(getBytes(ref(env.unauthenticatedContext().storage(), 'restaurants/r1/cover.jpg')));
});
