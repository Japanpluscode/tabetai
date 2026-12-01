import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import 'locale_service.dart';
import 'paywall_service.dart';
import 'repositories.dart';
import 'scan_service.dart';

final repoProvider = Provider<Repo>((_) => Repo());
final scanServiceProvider = Provider<ScanService>((_) => ScanService());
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

final userProvider = StreamProvider<AppUser>((ref) => ref.watch(repoProvider).user());
final restaurantsProvider = StreamProvider<List<Restaurant>>((ref) => ref.watch(repoProvider).restaurants());
final restaurantProvider =
    StreamProvider.family<Restaurant, String>((ref, id) => ref.watch(repoProvider).restaurant(id));
final dishesProvider = StreamProvider.family<List<Dish>, String>((ref, id) => ref.watch(repoProvider).dishes(id));
final visitsProvider = StreamProvider<List<Visit>>((ref) => ref.watch(repoProvider).myVisits());
final visitProvider = StreamProvider.family<Visit, String>((ref, id) => ref.watch(repoProvider).visit(id));
final stampsProvider = StreamProvider<List<StampCard>>((ref) => ref.watch(repoProvider).myStamps());
final couponsProvider = StreamProvider<List<Coupon>>((ref) => ref.watch(repoProvider).myCoupons());
final notificationsProvider =
    StreamProvider<List<AppNotification>>((ref) => ref.watch(repoProvider).notifications());

/// True while the wall overlay should cover the app.
final wallVisibleProvider = StateProvider<bool>((_) => false);
