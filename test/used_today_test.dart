import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabetai/features/detail/restaurant_detail_page.dart';
import 'package:tabetai/models/models.dart';
import 'package:tabetai/services/providers.dart';
import 'helpers/fakes.dart';
import 'helpers/pump.dart';

Visit visit(String rid, DateTime at, {String status = 'approved'}) => Visit(
    id: 'v$rid${at.millisecondsSinceEpoch}', rid: rid, uid: 'u1', status: status, kind: 'discount', percent: 20,
    billTotal: 1000, discountAmount: 200, payable: 800, createdAt: at, rated: false, restaurantName: 'Shop');

void main() {
  List<Override> ov(List<Visit> visits) => [
        restaurantProvider('r1').overrideWith((_) => Stream.value(testRestaurant())),
        dishesProvider('r1').overrideWith((_) => Stream.value(<Dish>[])),
        reviewsProvider('r1').overrideWith((_) => Stream.value(<Review>[])),
        userProvider.overrideWith((_) => Stream.value(AppUser(uid: 'u1', name: 'Hana', phone: '+819012345678', email: 'h@x.com', lang: 'en', role: 'customer', avatar: '', freeViews: 0, subStatus: 'active', subExpires: null, notifPrefs: const {}, trustedDeviceIds: const []))),
        visitsProvider.overrideWith((_) => Stream.value(visits)),
        stampsProvider.overrideWith((_) => Stream.value(<StampCard>[])),
        couponsProvider.overrideWith((_) => Stream.value(<Coupon>[])),
      ];

  testWidgets('already used here today: the button is off and says why', (t) async {
    await pumpRouted(t, const RestaurantDetailPage(id: 'r1'), overrides: ov([visit('r1', DateTime.now())]));
    await t.pumpAndSettle();
    expect(find.text('Used today'), findsOneWidget);
    expect(find.byKey(const Key('usedTodayNote')), findsOneWidget);
    expect(t.widget<ElevatedButton>(find.byKey(const Key('scanHere'))).onPressed, isNull);
  });

  testWidgets('used another restaurant, or here yesterday: scan stays on', (t) async {
    await pumpRouted(t, const RestaurantDetailPage(id: 'r1'), overrides: ov([visit('r2', DateTime.now()), visit('r1', DateTime.now().subtract(const Duration(days: 2)))]));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('usedTodayNote')), findsNothing);
    expect(t.widget<ElevatedButton>(find.byKey(const Key('scanHere'))).onPressed, isNotNull);
  });
}
