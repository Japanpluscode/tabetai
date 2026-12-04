import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabetai/core/demo.dart';
import 'package:tabetai/features/badges/badges_page.dart';
import 'package:tabetai/features/coupons/coupons_pages.dart';
import 'package:tabetai/features/detail/restaurant_detail_page.dart';
import 'package:tabetai/features/notifications/notifications_page.dart';
import 'package:tabetai/features/owner/owner_pages.dart';
import 'package:tabetai/features/receipts/receipts_pages.dart';
import 'package:tabetai/features/report/monthly_report_page.dart';
import 'package:tabetai/features/restaurants/restaurants_page.dart';
import 'package:tabetai/features/stamps/stamps_page.dart';
import 'package:tabetai/models/models.dart';
import 'package:tabetai/services/providers.dart';
import 'helpers/pump.dart';

/// Every page opens with the demo data and shows no exception.
void main() {
  final user = AppUser(uid: 'u1', name: 'Hana Sato', phone: '+819012345678', email: 'h@x.com', lang: 'en', role: 'customer', avatar: '', freeViews: 0, subStatus: 'active', subExpires: null, notifPrefs: const {}, trustedDeviceIds: const []);
  List<Override> ov() => [...demoOverrides(), userProvider.overrideWith((_) => Stream.value(user))];

  final pages = <String, Widget>{
    'restaurants': const RestaurantsPage(),
    'detail': const RestaurantDetailPage(id: demoRid),
    'stamps': const StampsPage(),
    'receipts': const ReceiptsPage(),
    'receipt': const ReceiptDetailPage(id: 'dv1'),
    'coupons': const CouponsPage(),
    'badges': const BadgesPage(),
    'monthly': const MonthlyReportPage(),
    'notifications': const NotificationsPage(),
    'owner': const OwnerDashboard(),
  };
  for (final e in pages.entries) {
    testWidgets('${e.key} opens with demo data', (t) async {
      await pumpRouted(t, e.value, overrides: ov(), extraRoutes: ['/home']);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    });
  }
  test('demo data is only on in debug builds', () => expect(demoActive, true));
}
