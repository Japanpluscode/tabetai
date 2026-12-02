import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tabetai/features/auth/auth_pages.dart';
import 'package:tabetai/features/auth/verify_device_page.dart';
import 'package:tabetai/models/models.dart';
import 'package:tabetai/services/device_id.dart';
import 'package:tabetai/services/providers.dart';
import 'helpers/fakes.dart';
import 'helpers/pump.dart';

void main() {
  group('DeviceIdService', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      DeviceIdService.resetCache();
    });
    test('ids are 32 hex characters and different every time', () {
      final a = DeviceIdService.generate(), b = DeviceIdService.generate();
      expect(a, matches(RegExp(r'^[0-9a-f]{32}$')));
      expect(a, isNot(b));
    });
    test('made once, then remembered (also after the cache is cleared)', () async {
      final id = await DeviceIdService.get();
      expect(await DeviceIdService.get(), id);
      DeviceIdService.resetCache();
      expect(await DeviceIdService.get(), id, reason: 'read back from storage');
    });
    test('a damaged stored value is replaced', () async {
      SharedPreferences.setMockInitialValues({'tabetai_device_id': 'x'});
      DeviceIdService.resetCache();
      final id = await DeviceIdService.get();
      expect(id.length, 32);
    });
  });

  test('AppUser reads the trusted phones', () async {
    final db = FakeFirebaseFirestore();
    await db.doc('users/u').set({'phone': '+81', 'trustedDeviceIds': ['a1', 'b2']});
    expect(AppUser.fromDoc(await db.doc('users/u').get()).trustedDeviceIds, ['a1', 'b2']);
    await db.doc('users/v').set({'phone': '+81'});
    expect(AppUser.fromDoc(await db.doc('users/v').get()).trustedDeviceIds, isEmpty);
  });

  group('needsDeviceProvider', () {
    Future<bool> needs({bool? exists = true, String phone = '+819012345678', List<String> trusted = const [], String device = 'this-phone-id'}) async {
      final c = ProviderContainer(overrides: [
        profileExistsProvider.overrideWith((_) => Stream.value(exists)),
        userProvider.overrideWith((_) => Stream.value(testUser(trusted: trusted).withPhone(phone))),
        deviceIdProvider.overrideWith((_) async => device),
      ]);
      addTearDown(c.dispose);
      await c.read(profileExistsProvider.future);
      await c.read(userProvider.future);
      await c.read(deviceIdProvider.future);
      return c.read(needsDeviceProvider);
    }

    test('only when the account has a phone and this phone is not on its list', () async {
      expect(await needs(), true);
      expect(await needs(trusted: ['other']), true);
      expect(await needs(trusted: ['other', 'this-phone-id']), false);
      expect(await needs(phone: ''), false, reason: 'no verified phone yet: nothing to check');
      expect(await needs(exists: false), false);
      expect(await needs(exists: null), false);
    });
  });

  group('confirm this phone page', () {
    late FakeAuth auth;
    setUp(() => auth = FakeAuth());
    List<Override> ov() => [
          authServiceProvider.overrideWithValue(auth),
          userProvider.overrideWith((_) => Stream.value(testUser().withPhone('+819012345678'))),
        ];

    testWidgets('shows a masked number, no way back', (t) async {
      await pumpRouted(t, const VerifyDevicePage(), overrides: ov());
      await t.pumpAndSettle();
      expect(find.textContaining('••••• 5678'), findsOneWidget);
      expect(find.textContaining('9012345'), findsNothing);
      expect(find.byType(BackButton), findsNothing);
      expect(t.widget<PopScope>(find.byType(PopScope).first).canPop, false);
    });

    testWidgets('sends the code to the account\'s own number, then confirms with the typed code', (t) async {
      await pumpRouted(t, const VerifyDevicePage(), overrides: ov());
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('deviceGo')));
      await t.pumpAndSettle();
      expect(auth.lastPhone, '+819012345678', reason: 'the user cannot type another number');
      await t.enterText(find.byKey(const Key('deviceCode')), '654321');
      await t.tap(find.byKey(const Key('deviceGo')));
      await t.pumpAndSettle();
      expect(auth.deviceCodes, ['654321']);
    });

    testWidgets('wrong code is explained', (t) async {
      auth.deviceError = 'WRONG_CODE';
      await pumpRouted(t, const VerifyDevicePage(), overrides: ov());
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('deviceGo')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('deviceCode')), '000000');
      await t.tap(find.byKey(const Key('deviceGo')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('deviceError')), findsOneWidget);
      expect(auth.deviceConfirms, 0);
    });

    testWidgets('Android auto-verification confirms without typing', (t) async {
      await pumpRouted(t, const VerifyDevicePage(), overrides: ov());
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('deviceGo')));
      await t.pumpAndSettle();
      auth.autoCallback!(auth.linkResult);
      await t.pumpAndSettle();
      expect(auth.deviceConfirms, 1);
    });

    testWidgets('someone who lost their number can sign out', (t) async {
      await pumpRouted(t, const VerifyDevicePage(), overrides: ov());
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('deviceSignOut')));
      await t.pump();
      expect(auth.signedOut, true);
    });

    testWidgets('Japanese text', (t) async {
      await pumpRouted(t, const VerifyDevicePage(), overrides: ov(), lang: 'ja');
      await t.pumpAndSettle();
      expect(find.text('この端末を確認'), findsOneWidget);
    });
  });

  group('phone sign-in trusts the phone at once (the code was just proven)', () {
    testWidgets('after the SMS login the phone is confirmed without a second code', (t) async {
      final auth = FakeAuth();
      await pumpRouted(t, const SignInPage(), overrides: [authServiceProvider.overrideWithValue(auth)], extraRoutes: ['/home']);
      await t.enterText(find.byKey(const Key('signInPhone')), '09012345678');
      await t.tap(find.widgetWithText(ElevatedButton, 'Send code'));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('signInCode')), '123456');
      await t.tap(find.widgetWithText(ElevatedButton, 'Verify'));
      await t.pumpAndSettle();
      expect(auth.deviceConfirms, 1);
      expect(find.text('AT /home'), findsOneWidget);
    });
  });
}

extension on AppUser {
  AppUser withPhone(String p) => AppUser(uid: uid, name: name, phone: p, email: email, lang: lang, role: role, avatar: avatar, freeViews: freeViews, subStatus: subStatus, subExpires: subExpires, notifPrefs: notifPrefs, trustedDeviceIds: trustedDeviceIds);
}
