import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tabetai/core/router.dart';
import 'package:tabetai/features/auth/auth_pages.dart';
import 'package:tabetai/features/auth/verify_phone_page.dart';
import 'package:tabetai/features/onboarding/onboarding_page.dart';
import 'package:tabetai/features/profile/profile_page.dart';
import 'package:tabetai/features/settings/delete_account_dialog.dart';
import 'package:tabetai/models/models.dart';
import 'package:tabetai/services/auth_service.dart';
import 'package:tabetai/services/providers.dart';
import 'helpers/fakes.dart';
import 'helpers/pump.dart';

void main() {
  group('routeRedirect', () {
    String? r(String loc, {bool signedIn = true, bool done = true, bool? exists = true, bool needsPhone = false, bool needsDevice = false}) =>
        routeRedirect(signedIn: signedIn, onboardingDone: done, profileExists: exists, needsPhone: needsPhone, needsDevice: needsDevice, loc: loc);

    test('first launch: the intro, only the intro', () {
      expect(r('/home', signedIn: false, done: false), '/welcome');
      expect(r('/register', signedIn: false, done: false), '/welcome');
      expect(r('/welcome', signedIn: false, done: false), isNull);
      expect(r('/onboarding', signedIn: false, done: false), isNull, reason: 'Welcome, then the benefits slides');
    });
    test('terms and privacy can be read while signed out', () {
      for (final loc in ['/terms', '/privacy']) {
        expect(r(loc, signedIn: false, done: false), isNull, reason: loc);
        expect(r(loc, signedIn: false), isNull, reason: loc);
      }
      expect(r('/welcome', signedIn: false), isNull);
    });
    test('after the intro it never shows again: signed-out users go to sign-up', () {
      expect(r('/home', signedIn: false), '/register');
      expect(r('/onboarding', signedIn: false), isNull);
      expect(r('/register', signedIn: false), isNull);
    });
    test('"I already have an account" (/signin) is always reachable while signed out', () {
      expect(r('/signin', signedIn: false), isNull);
      expect(r('/signin', signedIn: false, done: false), isNull);
    });
    test('signed in with a profile: auth screens bounce to home, the app is open', () {
      for (final loc in ['/onboarding', '/signin', '/register']) {
        expect(r(loc), '/home', reason: loc);
      }
      expect(r('/setup'), isNull);
      expect(r('/home'), isNull);
      expect(r('/restaurant/abc'), isNull);
    });
    test('a new account moves on to the benefits even while the profile is still appearing', () {
      String? s(String loc, {bool? exists = true, String? signup = '/setup'}) =>
          routeRedirect(signedIn: true, onboardingDone: true, profileExists: exists, needsPhone: false, signup: signup, loc: loc);
      expect(s('/setup', exists: false), isNull, reason: 'profile not visible yet: do not bounce back to sign-up');
      expect(s('/register', exists: true), '/setup', reason: 'profile appeared while still on sign-up');
      expect(s('/home', exists: false), '/register');
      expect(s('/owner/register', exists: false, signup: '/owner/register'), isNull);
    });
    test('signed in but no profile yet: sign-up', () {
      expect(r('/home', exists: false), '/register');
      expect(r('/register', exists: false), isNull);
    });
    test('profile still loading: do not move the user', () {
      expect(r('/home', exists: null), isNull);
    });
    test('paid but no verified phone: the phone step and nothing else', () {
      for (final loc in ['/home', '/scan', '/restaurants', '/profile', '/register', '/settings']) {
        expect(r(loc, needsPhone: true), '/verify-phone', reason: loc);
      }
      expect(r('/verify-phone', needsPhone: true), isNull);
    });
    test('verified account on a phone that is not trusted yet: the SMS check and nothing else', () {
      for (final loc in ['/home', '/scan', '/restaurants', '/profile', '/settings', '/signin']) {
        expect(r(loc, needsDevice: true), '/verify-device', reason: loc);
      }
      expect(r('/verify-device', needsDevice: true), isNull);
    });
    test('a trusted phone is never sent to the SMS check', () {
      expect(r('/home'), isNull);
    });
    test('the SMS check does not apply to people who are signed out', () {
      expect(r('/register', signedIn: false, needsDevice: true), isNull);
    });
    test('the phone step can be opened freely by people who are not forced (to scan)', () {
      expect(r('/verify-phone'), isNull);
    });
  });

  group('needsPhoneProvider', () {
    Future<bool> needs({required bool? exists, required String sub, required String phone}) async {
      final c = ProviderContainer(overrides: [
        profileExistsProvider.overrideWith((_) => Stream.value(exists)),
        userProvider.overrideWith((_) => Stream.value(AppUser(
              uid: 'u', name: 'n', phone: phone, email: '', lang: 'en', role: 'customer', freeViews: 0, subStatus: sub, subExpires: null, notifPrefs: const {}))),
      ]);
      addTearDown(c.dispose);
      await c.read(profileExistsProvider.future);
      await c.read(userProvider.future);
      return c.read(needsPhoneProvider);
    }

    test('only paid + no phone', () async {
      expect(await needs(exists: true, sub: 'active', phone: ''), true);
      expect(await needs(exists: true, sub: 'grace', phone: ''), true);
      expect(await needs(exists: true, sub: 'active', phone: '+8190'), false);
      expect(await needs(exists: true, sub: 'none', phone: ''), false);
      expect(await needs(exists: true, sub: 'expired', phone: ''), false);
      expect(await needs(exists: false, sub: 'active', phone: ''), false);
      expect(await needs(exists: null, sub: 'active', phone: ''), false);
    });
  });

  group('onboarding', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    testWidgets('benefits slides come after Welcome: Create free account opens sign-up, remembered as done', (t) async {
      await pumpRouted(t, const OnboardingPage(), extraRoutes: ['/register', '/signin']);
      expect(find.text('EAT OUT FOR LESS'), findsOneWidget);
      for (var i = 0; i < 4; i++) {
        await t.tap(find.text('Next'));
        await t.pumpAndSettle();
      }
      expect(find.text('WATCH IT ADD UP'), findsOneWidget);
      expect(find.text('Free to sign up · Takes about a minute'), findsOneWidget);
      await t.tap(find.text('Create free account'));
      await t.pumpAndSettle();
      expect(find.text('AT /register'), findsOneWidget);
      expect(onboardingDone, true);
    });

    testWidgets('restaurant intro: copy, Apply goes to the owner sign-up', (t) async {
      await pumpRouted(t, const OwnerOnboardingPage(), extraRoutes: ['/register']);
      expect(find.text('More guests on your quiet days. Zero commission.'), findsOneWidget);
      expect(find.text('Why restaurants choose Tabetai'), findsOneWidget);
      expect(find.text('No payment details needed'), findsOneWidget);
      await t.tap(find.byKey(const Key('ownerApply')));
      await t.pumpAndSettle();
      expect(find.text('AT /register'), findsOneWidget);
      expect(onboardingDone, true, reason: 'otherwise the router sends a new owner back to /welcome');
    });

    test('a signed-out visitor can open the restaurant intro on a fresh install', () {
      expect(routeRedirect(signedIn: false, onboardingDone: false, profileExists: null, needsPhone: false, loc: '/owner-intro'), isNull);
      expect(routeRedirect(signedIn: false, onboardingDone: true, profileExists: null, needsPhone: false, loc: '/owner-intro'), isNull);
    });

    testWidgets('Skip jumps to the last slide (and is hidden there)', (t) async {
      await pumpRouted(t, const OnboardingPage(), extraRoutes: ['/register']);
      await t.tap(find.byKey(const Key('skip')));
      await t.pumpAndSettle();
      expect(find.text('WATCH IT ADD UP'), findsOneWidget);
      expect(find.text('Create free account'), findsOneWidget);
      expect(find.byKey(const Key('skip')), findsNothing);
    });

    testWidgets('Log in goes to sign-in (last slide only)', (t) async {
      await pumpRouted(t, const OnboardingPage(), extraRoutes: ['/signin']);
      expect(find.byKey(const Key('haveAccount')), findsNothing);
      await t.tap(find.byKey(const Key('skip')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('haveAccount')));
      await t.pumpAndSettle();
      expect(find.text('AT /signin'), findsOneWidget);
    });
  });

  group('sign-up (email + password, no phone field)', () {
    late FakeAuth auth;
    setUp(() => auth = FakeAuth());
    List<Override> ov() => [authServiceProvider.overrideWithValue(auth)];

    Future<void> fill(WidgetTester t, {String name = 'Hana', String email = 'h@x.com', String pass = 'Secret12!', String? pass2, bool terms = true}) async {
      await t.enterText(find.byKey(const Key('regName')), name);
      await t.enterText(find.byKey(const Key('regEmail')), email);
      await t.enterText(find.byKey(const Key('regPassword')), pass);
      await t.enterText(find.byKey(const Key('regPassword2')), pass2 ?? pass);
      if (terms) {
        await t.ensureVisible(find.byKey(const Key('regTerms')));
        await t.tap(find.byKey(const Key('regTerms')));
      }
      await t.pump();
    }

    testWidgets('has no phone field; needs name, a valid email, an 8+ character password and the terms', (t) async {
      await pumpRouted(t, const RegisterPage(), overrides: ov(), extraRoutes: ['/home', '/setup', '/signin', '/onboarding']);
      expect(find.text('Mobile phone number'), findsNothing);
      expect(find.textContaining('+81'), findsNothing);
      expect(find.text('STEP 1 OF 5 · ACCOUNT'), findsOneWidget);
      Future<void> tryCreate() async {
        await t.ensureVisible(find.byKey(const Key('regCreate')));
        await t.tap(find.byKey(const Key('regCreate')));
        await t.pump();
      }

      await tryCreate();
      expect(find.text('Enter your name'), findsOneWidget);
      expect(find.text('Enter a valid email address'), findsOneWidget);
      expect(find.text('Use at least 8 characters, with a capital letter and a symbol'), findsOneWidget);
      expect(find.text('Confirm your password'), findsOneWidget);
      expect(find.byKey(const Key('termsError')), findsOneWidget);
      await fill(t, terms: false);
      await tryCreate();
      expect(find.byKey(const Key('termsError')), findsOneWidget, reason: 'terms not accepted');
      expect(auth.signUps, isEmpty);
      await t.ensureVisible(find.byKey(const Key('regTerms')));
      await t.tap(find.byKey(const Key('regTerms')));
      await t.enterText(find.byKey(const Key('regPassword')), '1234567');
      await t.enterText(find.byKey(const Key('regPassword2')), '1234567');
      await tryCreate();
      expect(find.text('Use at least 8 characters, with a capital letter and a symbol'), findsOneWidget, reason: 'password too short');
      for (final weak in ['secret12!', 'Secret123']) {
        await t.enterText(find.byKey(const Key('regPassword')), weak);
        await t.enterText(find.byKey(const Key('regPassword2')), weak);
        await tryCreate();
        expect(find.text('Use at least 8 characters, with a capital letter and a symbol'), findsOneWidget, reason: '$weak has no capital or no symbol');
      }
      await t.enterText(find.byKey(const Key('regPassword')), 'Secret12!');
      await t.enterText(find.byKey(const Key('regPassword2')), 'Secret12!');
      await t.enterText(find.byKey(const Key('regEmail')), 'not-an-email');
      await tryCreate();
      expect(find.text('Enter a valid email address'), findsOneWidget, reason: 'bad email');
      await t.enterText(find.byKey(const Key('regEmail')), 'h@x.com');
      await t.enterText(find.byKey(const Key('regName')), '  ');
      await tryCreate();
      expect(find.text('Enter your name'), findsOneWidget, reason: 'no name');
      expect(auth.signUps, isEmpty);
    });

    testWidgets('creates the account with name, email, password and the app language', (t) async {
      await pumpRouted(t, const RegisterPage(), overrides: [...ov(), localeProvider.overrideWith((_) => LocaleNotifier())], extraRoutes: ['/home', '/setup', '/signin', '/onboarding']);
      await fill(t, name: ' Hana ', email: ' h@x.com ');
      await t.tap(find.byKey(const Key('regCreate')));
      await t.pumpAndSettle();
      expect(auth.signUps.single.sublist(0, 3), ['Hana', 'h@x.com', 'Secret12!']);
      expect(find.text('AT /setup'), findsOneWidget);
    });

    testWidgets('the two passwords must match', (t) async {
      await pumpRouted(t, const RegisterPage(), overrides: ov(), extraRoutes: ['/setup']);
      await fill(t, pass2: 'Secret13!');
      expect(find.text('The passwords do not match'), findsOneWidget, reason: 'shown while typing');
      await t.ensureVisible(find.byKey(const Key('regCreate')));
      await t.tap(find.byKey(const Key('regCreate')));
      await t.pumpAndSettle();
      expect(auth.signUps, isEmpty);
      expect(find.text('AT /setup'), findsNothing);
      await t.enterText(find.byKey(const Key('regPassword2')), 'Secret12!');
      await t.pump();
      expect(find.text('The passwords do not match'), findsNothing);
    });

    testWidgets('no tips and offers checkbox', (t) async {
      await pumpRouted(t, const RegisterPage(), overrides: ov());
      expect(find.byKey(const Key('regTips')), findsNothing);
      expect(find.textContaining('discount tips'), findsNothing);
    });

    testWidgets('a failure is shown and nothing moves on', (t) async {
      auth.failWith = 'SIGNUP';
      await pumpRouted(t, const RegisterPage(), overrides: ov(), extraRoutes: ['/home']);
      await fill(t);
      await t.tap(find.byKey(const Key('regCreate')));
      await t.pumpAndSettle();
      expect(find.text('AT /home'), findsNothing);
      expect(find.byKey(const Key('regError')), findsOneWidget);
    });

    testWidgets('profile already exists for the signed-in account: carries on to Home instead of showing an error', (t) async {
      auth
        ..signedIn = true
        ..failWith = 'ALREADY_REGISTERED';
      await pumpRouted(t, const RegisterPage(), overrides: ov(), extraRoutes: ['/home']);
      await t.enterText(find.byKey(const Key('regName')), 'Ken');
      await t.ensureVisible(find.byKey(const Key('regTerms')));
      await t.tap(find.byKey(const Key('regTerms')));
      await t.pump();
      await t.tap(find.byKey(const Key('regCreate')));
      await t.pumpAndSettle();
      expect(find.text('AT /home'), findsOneWidget);
      expect(find.byKey(const Key('regError')), findsNothing);
    });

    testWidgets('an email that already has an account is explained', (t) async {
      auth.failWith = 'EMAIL_IN_USE';
      await pumpRouted(t, const RegisterPage(), overrides: ov(), extraRoutes: ['/home']);
      await fill(t);
      await t.tap(find.byKey(const Key('regCreate')));
      await t.pumpAndSettle();
      expect(find.textContaining('already has an account'), findsOneWidget);
    });

    testWidgets('already signed in (Google, Apple, SMS): no password, email optional', (t) async {
      auth.signedIn = true;
      await pumpRouted(t, const RegisterPage(), overrides: ov(), extraRoutes: ['/home']);
      expect(find.byKey(const Key('regPassword')), findsNothing);
      expect(find.byKey(const Key('googleBtn')), findsNothing);
      await t.enterText(find.byKey(const Key('regName')), 'Ken');
      await t.ensureVisible(find.byKey(const Key('regTerms')));
      await t.tap(find.byKey(const Key('regTerms')));
      await t.pump();
      await t.tap(find.byKey(const Key('regCreate')));
      await t.pumpAndSettle();
      expect(auth.signUps.single.sublist(0, 3), ['Ken', '', '']);
    });

    testWidgets('"I already have an account" link', (t) async {
      await pumpRouted(t, const RegisterPage(), overrides: ov(), extraRoutes: ['/signin']);
      await t.tap(find.byKey(const Key('regHaveAccount')));
      await t.pumpAndSettle();
      expect(find.text('AT /signin'), findsOneWidget);
    });
  });

  group('verify phone (after payment)', () {
    late FakeAuth auth;
    late FakePaywall pay;
    setUp(() {
      auth = FakeAuth();
      pay = FakePaywall();
    });
    List<Override> ov({bool forced = true}) => [
          authServiceProvider.overrideWithValue(auth),
          paywallServiceProvider.overrideWithValue(pay),
          needsPhoneProvider.overrideWithValue(forced),
        ];
    Future<void> sendAndEnter(WidgetTester t, {String code = '123456'}) async {
      await t.enterText(find.byKey(const Key('verifyPhone')), '09012345678');
      await t.tap(find.byKey(const Key('verifyGo')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('verifyCode')), code);
      await t.tap(find.byKey(const Key('verifyGo')));
      await t.pumpAndSettle();
    }

    testWidgets('paid users: no way out (no back button) and the paid text', (t) async {
      await pumpRouted(t, const VerifyPhonePage(), overrides: ov(), extraRoutes: ['/home']);
      expect(find.byType(BackButton), findsNothing);
      expect(find.textContaining('Thank you'), findsOneWidget);
      expect(t.widget<PopScope>(find.byType(PopScope).first).canPop, false);
    });

    testWidgets('people who only want to scan see the scan text and may leave', (t) async {
      await pumpRouted(t, const VerifyPhonePage(), overrides: ov(forced: false), extraRoutes: ['/home']);
      expect(find.textContaining('To scan at a restaurant'), findsOneWidget);
      expect(t.widget<PopScope>(find.byType(PopScope).first).canPop, true);
    });

    testWidgets('sends the code in link mode, then links and goes home', (t) async {
      await pumpRouted(t, const VerifyPhonePage(), overrides: ov(), extraRoutes: ['/home']);
      await sendAndEnter(t);
      expect(auth.sent, true);
      expect(auth.lastSendWasLink, true, reason: 'must link, not sign in');
      expect(find.text('AT /home'), findsOneWidget);
      expect(pay.restores, 0);
    });

    testWidgets('the number already has an account: signed in to it, subscription restored', (t) async {
      auth.linkResult = LinkResult.switched;
      await pumpRouted(t, const VerifyPhonePage(), overrides: ov(), extraRoutes: ['/home']);
      await sendAndEnter(t);
      expect(pay.restores, 1);
      expect(find.text('AT /home'), findsOneWidget);
    });

    testWidgets('wrong code stays on the page with a message', (t) async {
      auth.linkError = 'WRONG_CODE';
      await pumpRouted(t, const VerifyPhonePage(), overrides: ov(), extraRoutes: ['/home']);
      await sendAndEnter(t, code: '000000');
      expect(find.byKey(const Key('verifyError')), findsOneWidget);
      expect(find.text('AT /home'), findsNothing);
    });

    testWidgets('a number used by another account is explained', (t) async {
      auth.linkError = 'PHONE_IN_USE';
      await pumpRouted(t, const VerifyPhonePage(), overrides: ov(), extraRoutes: ['/home']);
      await sendAndEnter(t);
      expect(find.text('This phone number already belongs to another account.'), findsOneWidget);
    });

    testWidgets('SMS send failure is shown', (t) async {
      auth.failWith = 'SEND';
      await pumpRouted(t, const VerifyPhonePage(), overrides: ov(), extraRoutes: ['/home']);
      await t.enterText(find.byKey(const Key('verifyPhone')), '09012345678');
      await t.tap(find.byKey(const Key('verifyGo')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('verifyError')), findsOneWidget);
      expect(find.byKey(const Key('verifyCode')), findsNothing);
    });

    testWidgets('Android auto-verification finishes without typing a code', (t) async {
      await pumpRouted(t, const VerifyPhonePage(), overrides: ov(), extraRoutes: ['/home']);
      await t.enterText(find.byKey(const Key('verifyPhone')), '09012345678');
      await t.tap(find.byKey(const Key('verifyGo')));
      await t.pumpAndSettle();
      auth.autoCallback!(LinkResult.linked);
      await t.pumpAndSettle();
      expect(find.text('AT /home'), findsOneWidget);
    });

    testWidgets('Japanese text', (t) async {
      await pumpRouted(t, const VerifyPhonePage(), overrides: ov(), extraRoutes: ['/home'], lang: 'ja');
      expect(find.text('電話番号を確認'), findsWidgets);
    });
  });

  group('delete account without a phone', () {
    testWidgets('one confirmation, no SMS', (t) async {
      final auth = FakeAuth()..phone = null;
      final scan = FakeScan();
      await pumpLocalized(t, ProviderScope(overrides: [authServiceProvider.overrideWithValue(auth), scanServiceProvider.overrideWithValue(scan)], child: const DeleteAccountDialog()));
      expect(find.byKey(const Key('deleteSend')), findsNothing);
      await t.tap(find.byKey(const Key('deleteNow')));
      await t.pumpAndSettle();
      expect(auth.sent, false);
      expect(auth.reauthed, false);
      expect(scan.deletedWith, '');
      expect(auth.signedOut, true);
    });
  });

  group('profile', () {
    List<Override> ov(String phone) => [
          userProvider.overrideWith((_) => Stream.value(testUser().copyPhone(phone))),
          visitsProvider.overrideWith((_) => Stream.value(const <Visit>[])),
        ];
    testWidgets('shows "Verify phone number" only when no phone is attached', (t) async {
      await pumpRouted(t, const ProfilePage(), overrides: ov(''), extraRoutes: ['/verify-phone']);
      await t.pumpAndSettle();
      expect(find.text('Verify phone number'), findsOneWidget);
    });
    testWidgets('hidden when the phone is verified', (t) async {
      await pumpRouted(t, const ProfilePage(), overrides: ov('+819012345678'));
      await t.pumpAndSettle();
      expect(find.text('Verify phone number'), findsNothing);
    });
  });
}

extension on AppUser {
  AppUser copyPhone(String p) => AppUser(uid: uid, name: name, phone: p, email: email, lang: lang, role: role, avatar: avatar, freeViews: freeViews, subStatus: subStatus, subExpires: subExpires, notifPrefs: notifPrefs);
}
