import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabetai/models/models.dart';

Future<DocumentSnapshot<Map<String, dynamic>>> doc(String path, Map<String, dynamic> data) async {
  final db = FakeFirebaseFirestore();
  await db.doc(path).set(data);
  return db.doc(path).get();
}

void main() {
  group('Restaurant', () {
    test('defaults: minPurchase 1000, status pending', () async {
      final r = Restaurant.fromDoc(await doc('restaurants/r1', {'nameJa': '店'}));
      expect(r.minPurchase, 1000);
      expect(r.status, 'pending');
      expect(r.radiusM, 100);
    });

    test('reads minPurchase 500 and discount days', () async {
      final r = Restaurant.fromDoc(await doc('restaurants/r1', {
        'nameJa': '店', 'minPurchase': 500, 'discountDays': [1, 4], 'percent': 20,
      }));
      expect(r.minPurchase, 500);
      expect(r.percent, 20);
      expect(r.discountDays, [1, 4]);
    });

    test('isDiscountDay uses Sunday=0 .. Saturday=6', () async {
      final r = Restaurant.fromDoc(await doc('restaurants/r1', {'discountDays': [0, 3]}));
      expect(r.isDiscountDay(DateTime(2026, 12, 6)), true); // Sunday
      expect(r.isDiscountDay(DateTime(2026, 12, 2)), true); // Wednesday
      expect(r.isDiscountDay(DateTime(2026, 12, 1)), false); // Tuesday
    });

    test('name falls back to Japanese when English is missing', () async {
      final a = Restaurant.fromDoc(await doc('restaurants/a', {'nameJa': '寿司', 'nameEn': 'Sushi'}));
      final b = Restaurant.fromDoc(await doc('restaurants/b', {'nameJa': '寿司'}));
      expect(a.name('en'), 'Sushi');
      expect(a.name('ja'), '寿司');
      expect(b.name('en'), '寿司');
    });

    test('first photo is used as cover', () async {
      final r = Restaurant.fromDoc(await doc('restaurants/r', {'photos': ['a.jpg', 'b.jpg']}));
      expect(r.photo, 'a.jpg');
    });
  });

  group('AppUser', () {
    test('subscribed only for active or grace', () async {
      for (final s in ['active', 'grace']) {
        final u = AppUser.fromDoc(await doc('users/u', {'subscription': {'status': s}}));
        expect(u.subscribed, true, reason: s);
      }
      for (final s in ['none', 'expired', 'cancelled']) {
        final u = AppUser.fromDoc(await doc('users/u', {'subscription': {'status': s}}));
        expect(u.subscribed, false, reason: s);
      }
    });

    test('defaults for a bare document', () async {
      final u = AppUser.fromDoc(await doc('users/u', {}));
      expect(u.role, 'customer');
      expect(u.lang, 'en');
      expect(u.freeViews, 0);
      expect(u.subStatus, 'none');
    });
  });

  group('Visit', () {
    Future<Visit> visit(Map<String, dynamic> m) async => Visit.fromDoc(await doc('visits/v', m));

    test('can rate within 14 days when approved and not rated', () async {
      final v = await visit({'status': 'approved', 'createdAt': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 13)))});
      expect(v.canRate, true);
    });
    test('cannot rate after 14 days', () async {
      final v = await visit({'status': 'approved', 'createdAt': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 15)))});
      expect(v.canRate, false);
    });
    test('cannot rate twice or when cancelled', () async {
      final now = Timestamp.now();
      expect((await visit({'status': 'approved', 'createdAt': now, 'ratedAt': now})).canRate, false);
      expect((await visit({'status': 'cancelled', 'createdAt': now})).canRate, false);
    });
  });

  group('Coupon', () {
    test('available only when status available and not expired', () async {
      final future = Timestamp.fromDate(DateTime.now().add(const Duration(days: 5)));
      final past = Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 1)));
      expect(Coupon.fromDoc(await doc('coupons/c', {'status': 'available', 'expiresAt': future})).isAvailable, true);
      expect(Coupon.fromDoc(await doc('coupons/c', {'status': 'available', 'expiresAt': past})).isAvailable, false);
      expect(Coupon.fromDoc(await doc('coupons/c', {'status': 'used', 'expiresAt': future})).isAvailable, false);
    });
    test('default percent is 25', () async {
      expect(Coupon.fromDoc(await doc('coupons/c', {})).percent, 25);
    });
  });

  test('AppError carries code and data', () {
    final e = AppError('BELOW_MINIMUM', {'billTotal': 780, 'minPurchase': 1000});
    expect(e.code, 'BELOW_MINIMUM');
    expect(e.data['minPurchase'], 1000);
  });
}
