import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabetai/features/auth/auth_pages.dart';
import 'package:tabetai/features/scan/scan_flow.dart';
import 'package:tabetai/models/models.dart';
import 'package:tabetai/services/paywall_service.dart';
import 'package:tabetai/services/providers.dart';
import 'helpers/fakes.dart';
import 'helpers/pump.dart';

void main() {
  late FakeAuth auth;
  setUp(() => auth = FakeAuth());
  List<Override> ov() => [authServiceProvider.overrideWithValue(auth)];

  group('login page', () {
    testWidgets('offers Google, Apple, email and phone', (t) async {
      await pumpRouted(t, const SignInPage(), overrides: ov());
      expect(find.byKey(const Key('googleBtn')), findsOneWidget);
      expect(find.byKey(const Key('appleBtn')), findsOneWidget);
      expect(find.byKey(const Key('loginEmail')), findsOneWidget);
      expect(find.byKey(const Key('loginPassword')), findsOneWidget);
      expect(find.text('Email or phone number'), findsOneWidget);
    });

    testWidgets('Google and Apple buttons call their sign-in', (t) async {
      await pumpRouted(t, const SignInPage(), overrides: ov());
      await t.tap(find.byKey(const Key('googleBtn')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('appleBtn')));
      await t.pumpAndSettle();
      expect((auth.googleCalls, auth.appleCalls), (1, 1));
    });

    testWidgets('closing the Google window shows no error', (t) async {
      auth.socialError = 'CANCELLED';
      await pumpRouted(t, const SignInPage(), overrides: ov());
      await t.tap(find.byKey(const Key('googleBtn')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('socialError')), findsNothing);
    });

    testWidgets('an email used with another method is explained', (t) async {
      auth.socialError = 'ACCOUNT_EXISTS_OTHER';
      await pumpRouted(t, const SignInPage(), overrides: ov());
      await t.tap(find.byKey(const Key('appleBtn')));
      await t.pumpAndSettle();
      expect(find.text('This email is already used with another sign-in method. Use that method.'), findsOneWidget);
    });

    testWidgets('email sign-in sends what was typed', (t) async {
      await pumpRouted(t, const SignInPage(), overrides: ov());
      await t.enterText(find.byKey(const Key('loginEmail')), 'h@x.com');
      await t.enterText(find.byKey(const Key('loginPassword')), 'secret12');
      await t.tap(find.byKey(const Key('loginEmailBtn')));
      await t.pumpAndSettle();
      expect(auth.emailLogins.single, ['h@x.com', 'secret12']);
    });

    testWidgets('wrong email or password is shown', (t) async {
      auth.socialError = 'WRONG_LOGIN';
      await pumpRouted(t, const SignInPage(), overrides: ov());
      await t.enterText(find.byKey(const Key('loginEmail')), 'h@x.com');
      await t.enterText(find.byKey(const Key('loginPassword')), 'bad');
      await t.tap(find.byKey(const Key('loginEmailBtn')));
      await t.pumpAndSettle();
      expect(find.text('Wrong email or password.'), findsOneWidget);
    });

    testWidgets('password reset needs an email first, then always says the same thing', (t) async {
      await pumpRouted(t, const SignInPage(), overrides: ov());
      await t.tap(find.byKey(const Key('forgotBtn')));
      await t.pump();
      expect(find.text('Enter your email first.'), findsOneWidget);
      expect(auth.resets, isEmpty);
      await t.enterText(find.byKey(const Key('loginEmail')), 'who@x.com');
      await t.tap(find.byKey(const Key('forgotBtn')));
      await t.pumpAndSettle();
      expect(auth.resets, ['who@x.com']);
      expect(find.textContaining('If this email has an account'), findsOneWidget);
    });

    testWidgets('phone sign-in is still there and uses sign-in mode (not link mode)', (t) async {
      await pumpRouted(t, const SignInPage(), overrides: ov());
      await t.enterText(find.byKey(const Key('loginEmail')), '09012345678');
      await t.tap(find.byKey(const Key('loginEmailBtn')));
      await t.pumpAndSettle();
      expect(auth.sent, true);
      expect(auth.lastSendWasLink, false);
    });

    testWidgets('Japanese labels', (t) async {
      await pumpRouted(t, const SignInPage(), overrides: ov(), lang: 'ja');
      expect(find.text('おかえりなさい'), findsOneWidget);
      expect(find.text('メールアドレスまたは電話番号'), findsOneWidget);
    });
  });

  group('login page checks', () {
    testWidgets('empty fields show both messages and nothing is sent', (t) async {
      await pumpRouted(t, const SignInPage(), overrides: ov());
      await t.tap(find.byKey(const Key('loginEmailBtn')));
      await t.pump();
      expect(find.text('Enter a valid email or mobile number'), findsOneWidget);
      expect(find.text('Enter your password'), findsOneWidget);
      expect(auth.sent, false);
    });
  });

  group('sign-up page with Google / Apple', () {
    testWidgets('shows the buttons above the form', (t) async {
      await pumpRouted(t, const RegisterPage(), overrides: ov());
      expect(find.byKey(const Key('googleBtn')), findsOneWidget);
      expect(find.byKey(const Key('appleBtn')), findsOneWidget);
      expect(find.byKey(const Key('regName')), findsOneWidget);
      await t.tap(find.byKey(const Key('googleBtn')));
      await t.pumpAndSettle();
      expect(auth.googleCalls, 1);
    });

    testWidgets('coming back from Google: name and email are filled in, buttons are gone', (t) async {
      auth
        ..signedIn = true
        ..name = 'Hana Google'
        ..email = 'hana@gmail.com';
      await pumpRouted(t, const RegisterPage(), overrides: ov());
      expect(find.text('Hana Google'), findsOneWidget);
      expect(find.text('hana@gmail.com'), findsOneWidget);
      expect(find.byKey(const Key('googleBtn')), findsNothing);
    });
  });

  group('scanning is for paying users', () {
    AppUser user(String sub) => AppUser(uid: 'u', name: 'n', phone: '+819012345678', email: '', lang: 'en', role: 'customer', freeViews: 0, subStatus: sub, subExpires: null, notifPrefs: const {});

    testWidgets('an unpaid user opening Scan gets the paywall, even after "Not now"', (t) async {
      PaywallService.dismissedThisSession = true;
      late ProviderContainer c;
      await pumpRouted(t, Consumer(builder: (ctx, ref, _) {
        c = ProviderScope.containerOf(ctx);
        return const ScanFlow();
      }), overrides: [
        userProvider.overrideWith((_) => Stream.value(user('none'))),
        restaurantsProvider.overrideWith((_) => Stream.value(const <Restaurant>[])),
        couponsProvider.overrideWith((_) => Stream.value(const <Coupon>[])),
      ], extraRoutes: ['/home']);
      await t.pumpAndSettle();
      expect(c.read(wallVisibleProvider), true);
      expect(PaywallService.dismissedThisSession, false);
      // The scan screen is left behind: the user lands on Home with the paywall on top.
      expect(find.text('AT /home'), findsOneWidget);
      PaywallService.dismissedThisSession = false;
    });
  });
}
