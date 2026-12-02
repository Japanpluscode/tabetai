import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../features/auth/auth_pages.dart';
import '../features/badges/badges_page.dart';
import '../features/coupons/coupons_pages.dart';
import '../features/detail/restaurant_detail_page.dart';
import '../features/home/home_page.dart';
import '../features/home/shell.dart';
import '../features/notifications/notifications_page.dart';
import '../features/onboarding/onboarding_page.dart';
import '../features/owner/owner_pages.dart';
import '../features/owner/owner_extra_pages.dart';
import '../features/owner/owner_qr_page.dart';
import '../features/owner/register_restaurant_page.dart';
import '../features/profile/edit_profile_page.dart';
import '../features/profile/profile_page.dart';
import '../features/receipts/receipts_pages.dart';
import '../features/restaurants/restaurants_page.dart';
import '../features/restaurants/nearby_page.dart';
import '../features/scan/cashier_page.dart';
import '../features/scan/scan_flow.dart';
import '../features/settings/settings_page.dart';
import '../features/stamps/stamps_page.dart';
import '../features/support/legal_pages.dart';
import '../features/support/support_pages.dart';

class _AuthRefresh extends ChangeNotifier {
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

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _AuthRefresh();
  ref.onDispose(refresh.dispose);
  loadOnboardingFlag();
  return GoRouter(
    initialLocation: '/home',
    refreshListenable: refresh,
    redirect: (context, state) {
      final signedIn = FirebaseAuth.instance.currentUser != null;
      final loc = state.matchedLocation;
      final isAuthRoute = loc == '/onboarding' || loc == '/signin' || loc == '/register';
      if (!signedIn && !isAuthRoute) return onboardingDone ? '/signin' : '/onboarding';
      if (signedIn && (loc == '/onboarding' || loc == '/signin')) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingPage()),
      GoRoute(path: '/signin', builder: (_, __) => const SignInPage()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterPage()),
      ShellRoute(
        builder: (_, state, child) => MainShell(location: state.matchedLocation, child: child),
        routes: [
          GoRoute(path: '/home', builder: (_, __) => const HomePage()),
          GoRoute(path: '/restaurants', builder: (_, __) => const RestaurantsPage()),
          GoRoute(path: '/stamps', builder: (_, __) => const StampsPage()),
          GoRoute(path: '/profile', builder: (_, __) => const ProfilePage()),
        ],
      ),
      GoRoute(path: '/restaurant/:id', builder: (_, s) => RestaurantDetailPage(id: s.pathParameters['id']!)),
      GoRoute(path: '/nearby', builder: (_, __) => const NearbyPage()),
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
      GoRoute(path: '/notifications', builder: (_, __) => const NotificationsPage()),
      GoRoute(path: '/settings', builder: (_, __) => const SettingsPage()),
      GoRoute(path: '/profile/edit', builder: (_, __) => const EditProfilePage()),
      GoRoute(path: '/terms', builder: (_, __) => const LegalPage(privacy: false)),
      GoRoute(path: '/privacy', builder: (_, __) => const LegalPage(privacy: true)),
      GoRoute(path: '/faq', builder: (_, __) => const FaqPage()),
      GoRoute(path: '/support', builder: (_, __) => const SupportPage()),
      GoRoute(path: '/report', builder: (_, s) => ReportPage(visitId: s.uri.queryParameters['visit'])),
      GoRoute(path: '/owner', builder: (_, __) => const OwnerDashboard()),
      GoRoute(path: '/owner/register', builder: (_, __) => const RegisterRestaurantPage()),
      GoRoute(path: '/owner/profile', builder: (_, s) => EditRestaurantPage(rid: s.uri.queryParameters['rid'] ?? '')),
      GoRoute(path: '/owner/staff', builder: (_, s) => StaffPage(rid: s.uri.queryParameters['rid'] ?? '')),
      GoRoute(path: '/owner/plan', builder: (_, s) => PlanPage(rid: s.uri.queryParameters['rid'] ?? '')),
      GoRoute(path: '/owner/qr', builder: (_, s) => OwnerQrPage(rid: s.uri.queryParameters['rid'] ?? '')),
    ],
  );
});
