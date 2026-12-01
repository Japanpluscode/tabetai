import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tabetai/core/constants.dart';
import 'package:tabetai/services/auth_service.dart';
import 'package:tabetai/services/locale_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AuthService.normalizeJp', () {
    test('local number gets +81 and loses leading 0', () {
      expect(AuthService.normalizeJp('090-1234-5678'), '+819012345678');
      expect(AuthService.normalizeJp('09012345678'), '+819012345678');
    });
    test('international number is kept', () {
      expect(AuthService.normalizeJp('+81 90 1234 5678'), '+819012345678');
      expect(AuthService.normalizeJp('+14155550123'), '+14155550123');
    });
  });

  group('LocaleService (blueprint 5.1)', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('Japanese phone -> ja', () {
      expect(LocaleService.fromPhone(const Locale('ja', 'JP')).languageCode, 'ja');
    });
    test('German / English phone -> en', () {
      for (final l in const [Locale('de'), Locale('en', 'US'), Locale('fr')]) {
        expect(LocaleService.fromPhone(l).languageCode, 'en', reason: l.toString());
      }
    });
    test('saved choice overrides the phone', () async {
      await LocaleService.save('en');
      expect((await LocaleService.load(const Locale('ja'))).languageCode, 'en');
    });
    test('no saved choice follows the phone', () async {
      expect((await LocaleService.load(const Locale('ja'))).languageCode, 'ja');
    });
  });

  test('product limits match the blueprint', () {
    expect(K.freeViewLimit, 5);
    expect(K.geofenceMeters, 100);
    expect(K.maxGpsAccuracy, 50);
    expect(K.visitMinutes, 15);
    expect(K.stampsForCoupon, 4);
    expect(K.couponPercent, 25);
    expect(K.ratingWindowDays, 14);
    expect(K.holdToCloseMs, 2000);
    expect(K.region, 'asia-northeast1');
  });
}
