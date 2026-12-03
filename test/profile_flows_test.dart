import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tabetai/features/auth/auth_pages.dart';
import 'package:tabetai/features/profile/edit_profile_page.dart';
import 'package:tabetai/features/settings/delete_account_dialog.dart';
import 'package:tabetai/features/support/legal_pages.dart';
import 'package:tabetai/services/providers.dart';
import 'helpers/fakes.dart';
import 'helpers/pump.dart';

void main() {
  group('delete account', () {
    late FakeAuth auth;
    late FakeScan scan;
    setUp(() {
      auth = FakeAuth();
      scan = FakeScan();
    });
    Future<void> open(WidgetTester t, {String lang = 'en'}) => pumpLocalized(
          t,
          ProviderScope(
            overrides: [authServiceProvider.overrideWithValue(auth), scanServiceProvider.overrideWithValue(scan)],
            child: const DeleteAccountDialog(),
          ),
          lang: lang,
        );

    testWidgets('warning first, then SMS code, then deletes and signs out', (t) async {
      await open(t);
      expect(find.textContaining('cannot be undone'), findsOneWidget);
      expect(find.textContaining('store subscription'), findsOneWidget);
      expect(find.byKey(const Key('deleteCode')), findsNothing);

      await t.tap(find.byKey(const Key('deleteSend')));
      await t.pumpAndSettle();
      expect(auth.sent, true);
      expect(find.byKey(const Key('deleteCode')), findsOneWidget);

      // button stays disabled until 6 digits
      await t.enterText(find.byKey(const Key('deleteCode')), '123');
      await t.pump();
      expect(t.widget<TextButton>(find.byKey(const Key('deleteConfirm'))).onPressed, isNull);

      await t.enterText(find.byKey(const Key('deleteCode')), '123456');
      await t.pump();
      await t.tap(find.byKey(const Key('deleteConfirm')));
      await t.pumpAndSettle();
      expect(auth.reauthed, true);
      expect(scan.deletedWith, '123456');
      expect(auth.signedOut, true);
    });

    testWidgets('wrong code shows an error and does not delete', (t) async {
      auth.failWith = 'WRONG_CODE';
      await open(t);
      await t.tap(find.byKey(const Key('deleteSend')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('deleteCode')), '000000');
      await t.pump();
      await t.tap(find.byKey(const Key('deleteConfirm')));
      await t.pumpAndSettle();
      expect(scan.deletedWith, isNull);
      expect(auth.signedOut, false);
      expect(find.textContaining('code'), findsWidgets);
    });

    testWidgets('SMS send failure is shown and stays on the warning step', (t) async {
      auth.failWith = 'SEND';
      await open(t);
      await t.tap(find.byKey(const Key('deleteSend')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('deleteCode')), findsNothing);
      expect(scan.deletedWith, isNull);
    });
  });

  group('edit profile', () {
    late FakeRepo repo;
    setUp(() => repo = FakeRepo());

    Future<void> open(WidgetTester t, {String name = 'Hana', String email = 'h@x.com'}) async {
      final router = GoRouter(routes: [GoRoute(path: '/', builder: (_, __) => const EditProfilePage())]);
      await t.pumpWidget(ProviderScope(
        overrides: [repoProvider.overrideWithValue(repo), userProvider.overrideWith((_) => Stream.value(testUser(name: name, email: email)))],
        child: Consumer(builder: (c, ref, _) => MaterialApp.router(
              routerConfig: router,
              locale: const Locale('en'),
              supportedLocales: const [Locale('en'), Locale('ja')],
              localizationsDelegates: localizationsForTest,
            )),
      ));
      await t.pumpAndSettle();
    }

    testWidgets('prefills and saves name, email and chosen avatar', (t) async {
      await open(t);
      expect(find.text('Hana'), findsOneWidget);
      await t.tap(find.byKey(const Key('avatar_a3')));
      await t.enterText(find.byKey(const Key('nameField')), 'Yuki');
      await t.tap(find.byKey(const Key('saveProfile')));
      await t.pumpAndSettle();
      expect(repo.updates.single, {'name': 'Yuki', 'email': 'h@x.com', 'avatar': 'a3'});
    });

    testWidgets('empty name and bad email are refused', (t) async {
      await open(t);
      await t.enterText(find.byKey(const Key('nameField')), '  ');
      await t.enterText(find.byKey(const Key('emailField')), 'nope');
      await t.tap(find.byKey(const Key('saveProfile')));
      await t.pump();
      expect(find.text('Name is required'), findsOneWidget);
      expect(find.text('Enter a valid email'), findsOneWidget);
      expect(repo.updates, isEmpty);
    });

    testWidgets('email may be left empty', (t) async {
      await open(t, email: '');
      await t.tap(find.byKey(const Key('saveProfile')));
      await t.pumpAndSettle();
      expect(repo.updates.length, 1);
    });

    testWidgets('phone field is read-only', (t) async {
      await open(t);
      final f = t.widgetList<TextFormField>(find.byType(TextFormField)).last;
      expect(f.enabled, false);
    });
  });

  group('legal and faq', () {
    testWidgets('terms and privacy show their draft text', (t) async {
      await pumpLocalized(t, const LegalPage(privacy: false));
      expect(find.text('Terms of use'), findsOneWidget);
      expect(find.text('Fair use'), findsOneWidget);
      await pumpLocalized(t, const LegalPage(privacy: true));
      expect(find.text('Privacy policy'), findsOneWidget);
      expect(find.text('Your location'), findsOneWidget);
    });

    testWidgets('faq opens an answer', (t) async {
      await pumpLocalized(t, const FaqPage());
      expect(find.text('How does the discount work?'), findsOneWidget);
      await t.tap(find.text('What is the minimum purchase?'));
      await t.pumpAndSettle();
      expect(find.textContaining('¥500 or ¥1,000'), findsOneWidget);
    });

    testWidgets('faq in Japanese', (t) async {
      await pumpLocalized(t, const FaqPage(), lang: 'ja');
      expect(find.text('割引はどう使いますか？'), findsOneWidget);
    });
  });
}
