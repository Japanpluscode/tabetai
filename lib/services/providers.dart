import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/jst.dart';
import '../models/models.dart';
import 'translate_service.dart';
import 'rate_service.dart';
import '../models/owner_models.dart';
import 'owner_service.dart';
import 'location_service.dart';
import 'photo_picker.dart';
import 'device_id.dart';
import 'poster_service.dart';
import 'locale_service.dart';
import 'paywall_service.dart';
import 'repositories.dart';
import 'scan_service.dart';

final repoProvider = Provider<Repo>((_) => Repo());
final scanServiceProvider = Provider<ScanService>((_) => ScanService());
final restaurantProductsProvider = FutureProvider.autoDispose<List<ProductDetails>>((ref) => ref.watch(paywallServiceProvider).restaurantProducts());
final paywallServiceProvider = Provider<PaywallService>((_) => PaywallService());

class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier() : super(LocaleService.fromPhone()) {
    LocaleService.load().then((l) => state = l);
  }
  Future<void> set(String code) async {
    state = Locale(code);
    await LocaleService.save(code);
  }
}

final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((_) => LocaleNotifier());

/// Changes whenever the signed-in account changes. User-specific providers watch it so they never show the previous account.
final authUidProvider = StreamProvider<String?>((_) => FirebaseAuth.instance.authStateChanges().map((u) => u?.uid));

final userProvider = StreamProvider<AppUser>((ref) {
  ref.watch(authUidProvider);
  return ref.watch(repoProvider).user();
});

/// null = signed out or not known yet; false = signed in but no profile; true = profile exists.
final profileExistsProvider = StreamProvider<bool?>((ref) => ref.watch(repoProvider).profileExists());

/// Paid but the phone is not verified yet: the app shows the phone step and nothing else.
final needsPhoneProvider = Provider<bool>((ref) {
  if (ref.watch(profileExistsProvider).valueOrNull != true) return false;
  final u = ref.watch(userProvider).valueOrNull;
  return u != null && u.subscribed && u.phone.isEmpty;
});
final restaurantsProvider = StreamProvider<List<Restaurant>>((ref) => ref.watch(repoProvider).restaurants());
final restaurantProvider =
    StreamProvider.family<Restaurant, String>((ref, id) => ref.watch(repoProvider).restaurant(id));
final dishesProvider = StreamProvider.family<List<Dish>, String>((ref, id) => ref.watch(repoProvider).dishes(id));
final visitsProvider = StreamProvider<List<Visit>>((ref) {
  ref.watch(authUidProvider);
  return ref.watch(repoProvider).myVisits();
});
final visitProvider = StreamProvider.family<Visit, String>((ref, id) => ref.watch(repoProvider).visit(id));
final stampsProvider = StreamProvider<List<StampCard>>((ref) {
  ref.watch(authUidProvider);
  return ref.watch(repoProvider).myStamps();
});
final couponsProvider = StreamProvider<List<Coupon>>((ref) {
  ref.watch(authUidProvider);
  return ref.watch(repoProvider).myCoupons();
});
final notificationsProvider = StreamProvider<List<AppNotification>>((ref) {
  ref.watch(authUidProvider);
  return ref.watch(repoProvider).notifications();
});

/// True while the wall overlay should cover the app.
final rateServiceProvider = Provider<RateService>((_) => RateService());
/// Set when the rating card should be offered (after a good moment); the Home screen shows it once.
final ratePromptProvider = StateProvider<bool>((_) => false);
final wallVisibleProvider = StateProvider<bool>((_) => false);

/// True when the paywall was opened by the user (Profile > Subscribe): shows Back instead of "Not now".
final wallFromProfileProvider = StateProvider<bool>((_) => false);

final ownerServiceProvider = Provider<OwnerService>((_) => OwnerService());

/// The restaurant owned by the signed-in user (null when none).
final ownerRestaurantIdProvider = FutureProvider<String?>((ref) async {
  ref.watch(authUidProvider);
  final uid = FirebaseAuth.instance.currentUser?.uid;
  final s = await FirebaseFirestore.instance.collection('restaurants').where('ownerUid', isEqualTo: uid).limit(1).get();
  return s.docs.isEmpty ? null : s.docs.first.id;
});

final translateServiceProvider = Provider<TranslateService>((_) => TranslateService());
final ownerDishesProvider = StreamProvider.family<List<OwnerDish>, String>((_, rid) => FirebaseFirestore.instance
    .collection('restaurants')
    .doc(rid)
    .collection('dishes')
    .orderBy('order')
    .snapshots()
    .map((s) => s.docs.map(OwnerDish.fromDoc).toList()));

final ownerVisitsProvider = StreamProvider.family<List<OwnerVisit>, String>((_, rid) => FirebaseFirestore.instance
    .collection('visits')
    .where('rid', isEqualTo: rid)
    .orderBy('createdAt', descending: true)
    .limit(200)
    .snapshots()
    .map((s) => s.docs.map(OwnerVisit.fromDoc).toList()));

final visitHistoryProvider = StreamProvider.family<List<VisitEvent>, String>((_, id) => FirebaseFirestore.instance
    .collection('visits/$id/audit')
    .orderBy('at', descending: true)
    .snapshots()
    .map((s) => s.docs.map(VisitEvent.fromDoc).toList()));

/// Customers who have 3 stamps at this restaurant this month (one more gives a coupon).
final nearCouponProvider = StreamProvider.family<int, String>((_, rid) {
  final n = jstNow();
  final month = '${n.year}${n.month.toString().padLeft(2, '0')}';
  return FirebaseFirestore.instance.collection('stamps').where('rid', isEqualTo: rid).where('month', isEqualTo: month).where('count', isEqualTo: 3).snapshots().map((s) => s.docs.length);
});

final ownerReviewsProvider = StreamProvider.family<List<OwnerReview>, String>((_, rid) => FirebaseFirestore.instance
    .collection('ratings')
    .where('rid', isEqualTo: rid)
    .orderBy('createdAt', descending: true)
    .limit(100)
    .snapshots()
    .map((s) => s.docs.map(OwnerReview.fromDoc).toList()));

final reviewsProvider = StreamProvider.family<List<Review>, String>((_, rid) => FirebaseFirestore.instance
    .collection('ratings')
    .where('rid', isEqualTo: rid)
    .orderBy('createdAt', descending: true)
    .limit(30)
    .snapshots()
    .map((s) => s.docs.where((d) => d.data()['hidden'] != true).map(Review.fromDoc).take(10).toList()));

final photoPickerProvider = Provider<PhotoPicker>((_) => PhotoPicker());

/// Current position for pinning the restaurant. Overridden in tests.
typedef LocationFix = Future<({double lat, double lng})> Function();
final locationFixProvider = Provider<LocationFix>((_) => () async {
      final st = await LocationService.status(request: true);
      if (st != LocStatus.ok) throw AppError('GENERIC');
      final p = await LocationService.fix();
      return (lat: p.latitude, lng: p.longitude);
    });


final deviceIdProvider = FutureProvider<String>((_) => DeviceIdService.get());

/// This phone is not trusted for the account yet: it must confirm itself with an SMS code before anything else.
final needsDeviceProvider = Provider<bool>((ref) {
  if (ref.watch(profileExistsProvider).valueOrNull != true) return false;
  final u = ref.watch(userProvider).valueOrNull;
  final id = ref.watch(deviceIdProvider).valueOrNull;
  return u != null && id != null && u.phone.isNotEmpty && !u.trustedDeviceIds.contains(id);
});

/// Opens the system print dialog (or "save as PDF") for the poster. Overridden in tests.
final printPosterProvider = Provider<PrintPoster>((_) => printPoster);
