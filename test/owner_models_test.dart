import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabetai/models/owner_models.dart';

OwnerVisit v(String status, DateTime utc, {int discount = 100, bool flagged = false, String kind = 'discount'}) =>
    OwnerVisit('x', status, kind, 1000, discount, flagged, utc);

void main() {
  group('OwnerStats', () {
    final now = DateTime.utc(2026, 12, 15, 3); // JST Dec 15 12:00
    test('counts only approved and edited visits', () {
      final s = OwnerStats.from([v('approved', now), v('edited', now), v('cancelled', now), v('expired', now), v('held', now)], now.add(const Duration(hours: 9)));
      expect(s.today, 2);
      expect(s.month, 2);
      expect(s.discountGiven, 200);
    });
    test('JST day boundary: 15:30 UTC is already the next day in Japan', () {
      final late = DateTime.utc(2026, 12, 14, 15, 30); // JST Dec 15 00:30
      final s = OwnerStats.from([v('approved', late)], DateTime.utc(2026, 12, 15, 12));
      expect(s.today, 1);
      final before = DateTime.utc(2026, 12, 14, 14, 30); // JST Dec 14 23:30
      expect(OwnerStats.from([v('approved', before)], DateTime.utc(2026, 12, 15, 12)).today, 0);
    });
    test('month boundary uses JST', () {
      final lastMonth = DateTime.utc(2026, 11, 30, 14); // JST Nov 30 23:00
      final s = OwnerStats.from([v('approved', lastMonth)], DateTime.utc(2026, 12, 15, 12));
      expect(s.month, 0);
    });
    test('flagged and coupon counts', () {
      final s = OwnerStats.from([v('approved', now, flagged: true), v('approved', now, kind: 'coupon'), v('cancelled', now, flagged: true)], DateTime.utc(2026, 12, 15, 12));
      expect(s.flagged, 1);
      expect(s.couponsUsed, 1);
    });
  });

  group('reorderedIds', () {
    test('move down (ReorderableListView passes newIndex after removal)', () {
      expect(reorderedIds(['a', 'b', 'c'], 0, 2), ['b', 'a', 'c']);
      expect(reorderedIds(['a', 'b', 'c'], 0, 3), ['b', 'c', 'a']);
    });
    test('move up', () => expect(reorderedIds(['a', 'b', 'c'], 2, 0), ['c', 'a', 'b']));
    test('same place', () => expect(reorderedIds(['a', 'b'], 1, 1), ['a', 'b']));
  });

  test('OwnerVisit / OwnerDish / OwnerReview parse documents', () async {
    final db = FakeFirebaseFirestore();
    await db.doc('visits/a').set({'status': 'edited', 'billTotal': 2000, 'discountAmount': 400, 'flags': ['ocr'], 'createdAt': Timestamp.fromDate(DateTime.utc(2026, 12, 1))});
    final visit = OwnerVisit.fromDoc(await db.doc('visits/a').get());
    expect(visit.flagged, true);
    expect(visit.canEdit, true);
    expect(visit.billTotal, 2000);
    await db.doc('visits/b').set({'status': 'cancelled'});
    expect(OwnerVisit.fromDoc(await db.doc('visits/b').get()).canEdit, false);

    await db.doc('d/1').set({'name': 'Ramen', 'price': 900, 'order': 2, 'hidden': true});
    final d = OwnerDish.fromDoc(await db.doc('d/1').get());
    expect((d.name, d.price, d.order, d.hidden), ('Ramen', 900, 2, true));

    await db.doc('r/1').set({'stars': 4, 'comment': 'good', 'hidden': true});
    final r = OwnerReview.fromDoc(await db.doc('r/1').get());
    expect((r.stars, r.comment, r.hidden), (4, 'good', true));
  });
}
