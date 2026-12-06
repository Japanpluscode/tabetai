import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabetai/core/demo.dart';
import 'package:tabetai/features/coupons/coupons_pages.dart';
import 'package:tabetai/features/onboarding/welcome_page.dart';
import 'package:tabetai/features/paywall/subscription_page.dart';
import 'package:tabetai/features/favourites/favourites_page.dart';
import 'package:tabetai/features/restaurants/nearby_page.dart';
import 'package:tabetai/features/support/support_pages.dart';
import 'package:tabetai/models/models.dart';
import 'package:tabetai/services/providers.dart';
import 'helpers/pump.dart';

/// Screens that had no test: each must open with data and without an exception.
void main() {
  final user = AppUser(uid: 'u1', name: 'Hana Sato', phone: '+819012345678', email: 'h@x.com', lang: 'en', role: 'customer', avatar: '', freeViews: 0, subStatus: 'active', subExpires: DateTime(2027, 1, 1), notifPrefs: const {}, trustedDeviceIds: const []);
  List<Override> ov() => [...demoOverrides(), userProvider.overrideWith((_) => Stream.value(user))];
  final pages = <String, Widget Function()>{
    'coupon detail': () => CouponDetailPage(id: demoCoupons.first.id),
    'favourites': () => const FavouritesPage(),
    'nearby': () => const NearbyPage(),
    'subscription (happy page)': () => const SubscriptionPage(),
    'support': () => const SupportPage(),
    'welcome': () => const WelcomePage(),
  };
  for (final lang in ['en', 'ja']) {
    for (final e in pages.entries) {
      testWidgets('${e.key} opens ($lang)', (t) async {
        await pumpRouted(t, e.value(), overrides: ov(), lang: lang, extraRoutes: ['/home', '/onboarding', '/owner-intro', '/signin', '/profile']);
        await t.pump(const Duration(milliseconds: 300));
        await t.pump(const Duration(milliseconds: 300));
        expect(t.takeException(), isNull);
      });
    }
  }
}
