import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tabetai/features/home/drawer.dart';
import 'package:tabetai/services/providers.dart';
import 'package:tabetai/services/rate_service.dart';
import 'helpers/fakes.dart';
import 'helpers/pump.dart';

class _FakeRate extends RateService {
  int rated = 0;
  @override
  Future<void> rate() async => rated++;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('asks after the 3rd successful discount, then not again for 120 days', () async {
    final r = RateService();
    final t0 = DateTime(2026, 12, 1);
    expect(await r.visitDone(t0), false);
    expect(await r.visitDone(t0), false);
    expect(await r.visitDone(t0), true);
    await r.markAsked(t0);
    expect(await r.visitDone(t0.add(const Duration(days: 30))), false);
    expect(await r.visitDone(t0.add(const Duration(days: 119))), false);
    expect(await r.visitDone(t0.add(const Duration(days: 121))), true);
  });

  Future<(_FakeRate, FakeScan)> open(WidgetTester t) async {
    final rate = _FakeRate();
    final scan = FakeScan();
    await pumpApp(t, Builder(builder: (c) => Center(child: ElevatedButton(onPressed: () => showRateAppDialog(c), child: const Text('open')))),
        overrides: [rateServiceProvider.overrideWithValue(rate), scanServiceProvider.overrideWithValue(scan)]);
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    return (rate, scan);
  }

  testWidgets('5 stars: the in-app review card is requested, nothing goes to support', (t) async {
    final (rate, scan) = await open(t);
    expect(find.byKey(const Key('rateContinue')), findsOneWidget);
    await t.tap(find.byKey(const Key('star_5')));
    await t.pump();
    await t.tap(find.byKey(const Key('rateContinue')));
    await t.pumpAndSettle();
    expect(rate.rated, 1);
    expect(scan.reports, isEmpty);
  });

  testWidgets('2 stars: no store, a "What went wrong?" box that goes to support with the rating', (t) async {
    final (rate, scan) = await open(t);
    await t.tap(find.byKey(const Key('star_2')));
    await t.pump();
    await t.tap(find.byKey(const Key('rateContinue')));
    await t.pumpAndSettle();
    expect(rate.rated, 0);
    expect(find.text('What went wrong?'), findsOneWidget);
    expect(t.widget<ElevatedButton>(find.byKey(const Key('rateFeedbackSend'))).onPressed, isNull);
    await t.enterText(find.byKey(const Key('rateFeedback')), 'The discount was refused');
    await t.pump();
    await t.tap(find.byKey(const Key('rateFeedbackSend')));
    await t.pumpAndSettle();
    expect(rate.rated, 0);
    expect(scan.reports.single, contains('[App rating 2/5] The discount was refused'));
    expect(find.text('What went wrong?'), findsNothing);
  });
}
