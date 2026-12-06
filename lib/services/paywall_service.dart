import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants.dart';

/// Rules (see blueprint section 4):
/// - 5 free restaurant detail opens, counted on the server.
/// - From the 6th open the wall shows, and on every app open until subscribed.
/// - "Not now" dismisses for this app session only.
class PaywallService {
  static bool dismissedThisSession = false; // reset on every cold start
  late final _fn = FirebaseFunctions.instanceFor(region: K.region);

  /// Called when a restaurant detail screen opens. Returns true if the wall must show.
  Future<bool> registerView(String rid) async {
    try {
      final r = await _fn.httpsCallable('registerFreeView').call<Map<dynamic, dynamic>>({'rid': rid});
      final needs = r.data['wallRequired'] == true;
      if (needs) {
        final p = await SharedPreferences.getInstance();
        await p.setBool('tabetai_wall_seen', true);
      }
      return needs;
    } catch (_) {
      // If the server is unreachable, fall back to the local counter.
      final p = await SharedPreferences.getInstance();
      final n = (p.getInt('tabetai_views') ?? 0) + 1;
      await p.setInt('tabetai_views', n);
      return n > K.freeViewLimit;
    }
  }

  Future<bool> wallSeenBefore() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool('tabetai_wall_seen') ?? false;
  }

  Future<List<ProductDetails>> products() async {
    final ok = await InAppPurchase.instance.isAvailable();
    if (!ok) return [];
    final r = await InAppPurchase.instance.queryProductDetails({K.monthlyProductId, K.yearlyProductId});
    return r.productDetails;
  }

  Future<List<ProductDetails>> restaurantProducts() async {
    try {
      if (!await InAppPurchase.instance.isAvailable()) return [];
      final r = await InAppPurchase.instance.queryProductDetails({K.restaurantMonthlyProductId, K.restaurantYearlyProductId});
      return r.productDetails;
    } catch (_) {
      return [];
    }
  }

  Future<void> buy(ProductDetails p) async {
    await InAppPurchase.instance.buyNonConsumable(purchaseParam: PurchaseParam(productDetails: p));
  }

  Future<void> restore() => InAppPurchase.instance.restorePurchases();

  /// true while a paid purchase could not be confirmed by the server (it is retried at the next app start).
  static final verifyFailed = ValueNotifier<bool>(false);

  /// Listen once at app start. Verifies every purchase on the server.
  /// A purchase is only completed (acknowledged) after the server accepted it: if the check fails it stays open,
  /// Google Play delivers it again at the next app start, and an unacknowledged purchase is refunded after 3 days.
  StreamSubscription<List<PurchaseDetails>> listen() {
    return InAppPurchase.instance.purchaseStream.listen((list) async {
      for (final p in list) {
        if (p.status == PurchaseStatus.purchased || p.status == PurchaseStatus.restored) {
          try {
            final restaurant = p.productID == K.restaurantMonthlyProductId || p.productID == K.restaurantYearlyProductId;
            await _fn.httpsCallable(restaurant ? 'verifyRestaurantPurchase' : 'verifyPurchase').call({
              'store': p.verificationData.source,
              'productId': p.productID,
              'receipt': p.verificationData.serverVerificationData,
            });
            verifyFailed.value = false;
            if (p.pendingCompletePurchase) await InAppPurchase.instance.completePurchase(p);
          } catch (_) {
            verifyFailed.value = true;
          }
        } else if (p.status == PurchaseStatus.error || p.status == PurchaseStatus.canceled) {
          if (p.pendingCompletePurchase) await InAppPurchase.instance.completePurchase(p);
        }
      }
    });
  }
}
