import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/constants.dart';

/// "Rate the app": Google's in-app review card for happy users (falls back to the Store page),
/// and when to ask: after the 3rd successful discount, then at most once every 120 days.
class RateService {
  static const _okKey = 'tabetai_ok_visits';
  static const _askedKey = 'tabetai_rate_asked_at';
  static const askAfterVisits = 3;
  static const gapDays = 120;

  /// Opens the in-app review card; if it cannot be shown, opens the Store page.
  Future<void> rate() async {
    try {
      final r = InAppReview.instance;
      if (await r.isAvailable()) {
        await r.requestReview();
        return;
      }
    } catch (_) {}
    await openStore();
  }

  Future<void> openStore() async {
    try {
      await launchUrl(Uri.parse(K.androidStoreUrl), mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  /// Call after every successful discount. Returns true when the rating card should be offered now.
  Future<bool> visitDone([DateTime? now]) async {
    final p = await SharedPreferences.getInstance();
    final n = (p.getInt(_okKey) ?? 0) + 1;
    await p.setInt(_okKey, n);
    return shouldAsk(p, n, now ?? DateTime.now());
  }

  @visibleForTesting
  bool shouldAsk(SharedPreferences p, int visits, DateTime now) {
    if (visits < askAfterVisits) return false;
    final last = p.getInt(_askedKey);
    if (last == null) return true;
    return now.difference(DateTime.fromMillisecondsSinceEpoch(last)).inDays >= gapDays;
  }

  Future<void> markAsked([DateTime? now]) async {
    final p = await SharedPreferences.getInstance();
    await p.setInt(_askedKey, (now ?? DateTime.now()).millisecondsSinceEpoch);
  }
}
