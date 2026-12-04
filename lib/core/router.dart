import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../features/admin/admin_page.dart';
import '../features/favourites/favourites_page.dart';
import '../features/settings/location_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../services/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../features/auth/auth_pages.dart';
import '../features/badges/badges_page.dart';
import '../features/coupons/coupons_pages.dart';
import '../features/detail/restaurant_detail_page.dart';
import '../features/home/home_page.dart';
import '../features/auth/verify_device_page.dart';
import '../features/auth/verify_phone_page.dart';
import '../features/home/shell.dart';
import '../features/owner/owner_detail_pages.dart';
import '../features/onboarding/welcome_page.dart';
import '../features/onboarding/setup_flow.dart';
import '../features/report/monthly_report_page.dart';
import '../features/notifications/notifications_page.dart';
import '../features/paywall/subscription_page.dart';
import '../features/onboarding/onboarding_page.dart';
import '../features/owner/owner_pages.dart';
import '../features/owner/owner_extra_pages.dart';
import '../features/owner/register_restaurant_page.dart';
import '../features/profile/edit_profile_page.dart';
import '../features/profile/profile_page.dart';
import '../features/receipts/receipts_pages.dart';
import '../features/restaurants/restaurants_page.dart';
import '../features/restaurants/nearby_page.dart';
import '../features/scan/cashier_page.dart';
import '../features/scan/scan_flow.dart';
import '../features/settings/settings_page.dart';
import '../features/owner/owner_support_pages.dart';
import '../features/owner/owner_report_page.dart';
import '../features/stamps/stamps_page.dart';
import '../features/support/legal_pages.dart';
import '../features/support/support_pages.dart';

class _AuthRefresh extends ChangeNotifier {
  void poke() => notifyListeners();
  late final StreamSubscription<User?> _s;
  _AuthRefresh() {
    _s = FirebaseAuth.instance.authStateChanges().listen((_) => notifyListeners());
  }
  @override
  void dispose() {
    _s.cancel();
    super.dispose();
  }
}

/// Remembered between launches: onboarding finished.
bool onboardingDone = false;
Future<void> loadOnboardingFlag() async {
  final p = await SharedPreferences.getInstance();
  onboardingDone = p.getBool('tabetai_onboarding_done') ?? false;
}

Future<void> setOnboardingDone() async {
  final p = await SharedPreferences.getInstance();
  await p.setBool('tabetai_onboarding_done', true);
  onboardingDone = true;
}

/// Set while a new account is being created: where to go once it exists (the profile appears a moment later).
String? signupRoute;

const _authRoutes = {'/welcome', '/onboarding', '/owner-intro', '/signin', '/register'};

/// Where the app should be. Pure so it can be tested:
/// - signed out: intro once, then sign-up (the "I already have an account" link opens /signin);
/// - signed in without a profile: sign-up;
/// - paid but no verified phone: the phone step, nothing else;
/// - verified account on a phone that is not trusted yet: the SMS check, nothing else.
String? routeRedirect({
  required bool signedIn,
  required bool onboardingDone,
  required bool? profileExists,
  required bool needsPhone,
  bool needsDevice = false,
  String? signup,
  required String loc,
}) {
  if (!signedIn) {
    if (loc == '/signin' || loc == '/welcome' || loc == '/onboarding' || loc == '/terms' || loc == '/privacy') return null;
    if (loc == '/owner-intro') return null;
    if (!onboardingDone) return '/welcome';
    return loc == '/register' ? null : '/register';
  }
  if (profileExists == null) return null; // still loading
  if (!profileExists) return (loc == '/register' || (signup != null && loc == signup)) ? null : '/register';
  if (signup != null && loc == '/register') return signup;
  if (needsPhone) return loc == '/verify-phone' ? null : '/verify-phone';
  if (needsDevice) return loc == '/verify-device' ? null : '/verify-device';
  if (_authRoutes.contains(loc)) return '/home';
  return null;
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _AuthRefresh();
  ref.onDispose(refresh.dispose);
  // Re-check the route when the profile or the paid/phone state changes.
  ref.listen(profileExistsProvider, (_, __) => refresh.poke());
  ref.listen(needsPhoneProvider, (_, __) => refresh.poke());
  ref.listen(needsDeviceProvider, (_, __) => refresh.poke());
  return GoRouter(
    initialLocation: '/home',
    refreshListenable: refresh,
    redirect: (context, state) => routeRedirect(
      signedIn: FirebaseAuth.instance.currentUser != null,
      onboardingDone: onboardingDone,
      profileExists: ref.read(profileExistsProvider).valueOrNull,
      needsPhone: ref.read(needsPhoneProvider),
      needsDevice: ref.read(needsDeviceProvider),
      signup: signupRoute,
      loc: state.matchedLocation,
    ),
    routes: [
      GoRoute(path: '/welcome', builder: (_, __) => const WelcomePage()),
      GoRoute(path: '/setup', builder: (_, __) => const SetupFlow()),
      GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingPage()),
      GoRoute(path: '/owner-intro', builder: (_, __) => const OwnerOnboardingPage()),
      GoRoute(path: '/signin', builder: (_, __) => const SignInPage()),
      GoRoute(path: '/register', builder: (_, s) => RegisterPage(owner: s.uri.queryParameters['role'] == 'owner')),
      GoRoute(path: '/verify-phone', builder: (_, __) => const VerifyPhonePage()),
      GoRoute(path: '/verify-device', builder: (_, __) => const VerifyDevicePage()),
      ShellRoute(
        builder: (_, state, child) => MainShell(location: state.matchedLocation, child: child),
        routes: [
          GoRoute(path: '/home', builder: (_, __) => const HomePage()),
          GoRoute(path: '/restaurants', builder: (_, __) => const RestaurantsPage()),
          GoRoute(path: '/stamps', builder: (_, __) => const StampsPage()),
          GoRoute(path: '/nearby', builder: (_, __) => const NearbyPage()),
        ],
      ),
      GoRoute(path: '/profile', builder: (_, __) => const ProfilePage()),
      GoRoute(path: '/restaurant/:id', builder: (_, s) => RestaurantDetailPage(id: s.pathParameters['id']!)),
      GoRoute(
        path: '/scan',
        builder: (_, s) => ScanFlow(
          restaurantId: s.uri.queryParameters['rid'],
          couponId: s.uri.queryParameters['coupon'],
        ),
      ),
      GoRoute(path: '/cashier', builder: (_, s) => CashierPage(args: s.extra as CashierArgs)),
      GoRoute(path: '/receipts', builder: (_, s) => ReceiptsPage(fromMenu: s.uri.queryParameters['menu'] == '1')),
      GoRoute(path: '/receipt/:id', builder: (_, s) => ReceiptDetailPage(id: s.pathParameters['id']!)),
      GoRoute(path: '/coupons', builder: (_, __) => const CouponsPage()),
      GoRoute(path: '/coupon/:id', builder: (_, s) => CouponDetailPage(id: s.pathParameters['id']!)),
      GoRoute(path: '/badges', builder: (_, s) => BadgesPage(fromMenu: s.uri.queryParameters['menu'] == '1')),
      GoRoute(path: '/subscription', builder: (_, __) => const SubscriptionPage()),
      GoRoute(path: '/notifications', builder: (_, __) => const NotificationsPage()),
      GoRoute(path: '/favourites', builder: (_, __) => const FavouritesPage()),
      GoRoute(path: '/location', builder: (_, __) => const LocationPage()),
      GoRoute(path: '/admin', builder: (_, __) => const AdminPage()),
      GoRoute(path: '/settings', builder: (_, __) => const SettingsPage()),
      GoRoute(path: '/profile/edit', builder: (_, __) => const EditProfilePage()),
      GoRoute(path: '/terms', builder: (_, __) => const LegalPage(privacy: false)),
      GoRoute(path: '/partner-agreement', builder: (_, __) => const OwnerLegalPage(OwnerLegal.partner)),
      GoRoute(path: '/owner/settings', builder: (_, __) => const OwnerSettingsPage()),
      GoRoute(path: '/owner/help', builder: (_, __) => const OwnerHelpPage()),
      GoRoute(path: '/owner/contact', builder: (_, __) => const OwnerContactPage()),
      GoRoute(path: '/owner/privacy', builder: (_, __) => const OwnerLegalPage(OwnerLegal.privacy)),
      GoRoute(path: '/owner/terms', builder: (_, __) => const OwnerLegalPage(OwnerLegal.terms)),
      GoRoute(path: '/privacy', builder: (_, __) => const LegalPage(privacy: true)),
      GoRoute(path: '/faq', builder: (_, __) => const FaqPage()),
      GoRoute(path: '/support', builder: (_, __) => const SupportPage()),
      GoRoute(path: '/monthly', builder: (_, __) => const MonthlyReportPage()),
      GoRoute(path: '/report', builder: (_, s) => ReportPage(visitId: s.uri.queryParameters['visit'])),
      GoRoute(path: '/owner', builder: (_, __) => const OwnerDashboard()),
      GoRoute(path: '/owner/register', builder: (_, __) => const RegisterRestaurantPage()),
      GoRoute(path: '/owner/profile', builder: (_, s) => EditRestaurantPage(rid: s.uri.queryParameters['rid'] ?? '')),
      GoRoute(path: '/owner/tx', builder: (_, s) => OwnerTxDetailPage(rid: s.uri.queryParameters['rid'] ?? '', id: s.uri.queryParameters['id'] ?? '')),
      GoRoute(path: '/owner/report', builder: (_, s) => OwnerReportPage(rid: s.uri.queryParameters['rid'] ?? '')),
      GoRoute(path: '/owner/plan', builder: (_, s) => PlanPage(rid: s.uri.queryParameters['rid'] ?? '')),
    ],
  );
});
