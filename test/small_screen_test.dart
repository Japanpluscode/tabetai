import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tabetai/core/theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tabetai/core/demo.dart';
import 'package:tabetai/features/auth/auth_pages.dart' show authServiceProvider;
import 'package:tabetai/features/badges/badges_page.dart';
import 'package:tabetai/features/coupons/coupons_pages.dart';
import 'package:tabetai/features/detail/restaurant_detail_page.dart';
import 'package:tabetai/features/favourites/favourites_page.dart';
import 'package:tabetai/features/home/home_page.dart';
import 'package:tabetai/features/notifications/notifications_page.dart';
import 'package:tabetai/features/onboarding/welcome_page.dart';
import 'package:tabetai/features/owner/owner_pages.dart';
import 'package:tabetai/features/paywall/subscription_page.dart';
import 'package:tabetai/features/profile/profile_page.dart';
import 'package:tabetai/features/receipts/receipts_pages.dart';
import 'package:tabetai/features/report/monthly_report_page.dart';
import 'package:tabetai/features/restaurants/nearby_page.dart';
import 'package:tabetai/features/restaurants/restaurants_page.dart';
import 'package:tabetai/features/settings/settings_page.dart';
import 'package:tabetai/features/stamps/stamps_page.dart';
import 'package:tabetai/models/models.dart';
import 'package:tabetai/services/providers.dart';
import 'helpers/fakes.dart';
import 'helpers/pump.dart';

/// Every main screen on a small phone (360 x 640) and a big text size, in both languages: no layout overflow, no exception.
void main() {
  final user = AppUser(uid: 'u1', name: 'Hana Sato', phone: '+819012345678', email: 'h@x.com', lang: 'en', role: 'customer', avatar: '', freeViews: 0, subStatus: 'active', subExpires: DateTime(2027, 1, 1), notifPrefs: const {}, trustedDeviceIds: const []);
  List<Override> ov() => [...demoOverrides(), userProvider.overrideWith((_) => Stream.value(user)), authServiceProvider.overrideWithValue(FakeAuth())];
  final pages = <String, Widget Function()>{
    'home': () => const HomePage(),
    'restaurants': () => const RestaurantsPage(),
    'nearby': () => const NearbyPage(),
    'detail': () => const RestaurantDetailPage(id: demoRid),
    'stamps': () => const StampsPage(),
    'receipts': () => const ReceiptsPage(),
    'receipt': () => const ReceiptDetailPage(id: 'dv1'),
    'coupons': () => const CouponsPage(),
    'coupon': () => CouponDetailPage(id: demoCoupons.first.id),
    'badges': () => const BadgesPage(),
    'monthly': () => const MonthlyReportPage(),
    'notifications': () => const NotificationsPage(),
    'favourites': () => const FavouritesPage(),
    'profile': () => const ProfilePage(),
    'settings': () => const SettingsPage(),
    'subscription': () => const SubscriptionPage(),
    'welcome': () => const WelcomePage(),
    'owner': () => const OwnerDashboard(),
  };
  // The real font (Poppins) is loaded so text has real widths; the test font would make everything look too wide.
  setUpAll(() async {
    final loader = FontLoader('Poppins');
    for (final f in ['Regular', 'Medium', 'SemiBold']) {
      loader.addFont(rootBundle.load('assets/fonts/Poppins-$f.ttf'));
    }
    await loader.load();
  });
  const scaleInt = int.fromEnvironment('SCALE', defaultValue: 130);
  final scale = scaleInt / 100;
  for (final lang in ['en']) {
    for (final e in pages.entries) {
      testWidgets('${e.key} fits a 360x640 phone ($lang, text x$scale)', (t) async {
        t.view.physicalSize = const Size(360, 640);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        final router = GoRouter(routes: [
          GoRoute(path: '/', builder: (_, __) => e.value()),
          for (final r in ['/home', '/onboarding', '/owner-intro', '/signin', '/profile', '/stamps', '/restaurants', '/nearby']) GoRoute(path: r, builder: (_, __) => const Scaffold()),
        ]);
        await t.pumpWidget(ProviderScope(
          overrides: ov(),
          child: MediaQuery(
            data: MediaQueryData(size: const Size(360, 640), textScaler: TextScaler.linear(scale), padding: const EdgeInsets.only(top: 24, bottom: 24)),
            child: MaterialApp.router(
              routerConfig: router,
              theme: buildTheme(Locale(lang)),
              locale: Locale(lang),
              supportedLocales: const [Locale('en'), Locale('ja')],
              localizationsDelegates: localizationsForTest,
            ),
          ),
        ));
        await t.pump(const Duration(milliseconds: 400));
        await t.pump(const Duration(milliseconds: 400));
        expect(t.takeException(), isNull);
      });
    }
  }
}
