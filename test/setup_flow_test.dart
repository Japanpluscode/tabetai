import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tabetai/features/onboarding/setup_flow.dart';
import 'helpers/pump.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('after the account: tastes, location, alerts, how it works (5 steps in total)', (t) async {
    t.view.physicalSize = const Size(800, 1600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(ProviderScope(child: MaterialApp(
      locale: const Locale('en'),
      supportedLocales: const [Locale('en'), Locale('ja')],
      localizationsDelegates: localizationsForTest,
      home: const SetupFlow(),
    )));
    await t.pumpAndSettle();
    expect(find.text('STEP 2 OF 6 · TASTES'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    await t.tap(find.byKey(const Key('taste_Ramen')));
    await t.tap(find.byKey(const Key('taste_Cafe')));
    await t.pump();
    expect(find.text('Continue (2)'), findsOneWidget);
    await t.tap(find.byKey(const Key('setupNext')));
    await t.pumpAndSettle();
    expect(find.text('STEP 3 OF 6 · LOCATION'), findsOneWidget);
    expect(find.text('Where are you eating?'), findsOneWidget);
    await t.tap(find.byKey(const Key('setupCity_Osaka')));
    await t.pump();
    expect(find.text('Continue with Osaka'), findsOneWidget);
    await t.enterText(find.byKey(const Key('setupCitySearch')), 'Kyo');
    await t.pump();
    expect(find.text('Kyoto'), findsOneWidget);
    expect(find.text('Tokyo'), findsOneWidget);
    expect(find.text('Yokohama'), findsNothing);
    await t.tap(find.byKey(const Key('setupNext')));
    await t.pumpAndSettle();
    expect(find.text('STEP 4 OF 6 · ALERTS'), findsOneWidget);
    expect(find.text('Maybe later'), findsOneWidget);
    await t.tap(find.byKey(const Key('setupLater')));
    await t.pumpAndSettle();
    expect(find.text('STEP 5 OF 6 · ABOUT YOU'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    await t.tap(find.byKey(const Key('setupSkip')));
    await t.pumpAndSettle();
    expect(find.text('STEP 6 OF 6 · HOW IT WORKS'), findsOneWidget);
    expect(find.text('Scan the restaurant QR'), findsOneWidget);
    await t.tap(find.byKey(const Key('setupNext')));
    await t.pumpAndSettle();
    expect(find.text('Photograph your bill'), findsOneWidget);
    await t.tap(find.byKey(const Key('setupNext')));
    await t.pumpAndSettle();
    expect(find.text('Get started'), findsOneWidget);
  });
}
