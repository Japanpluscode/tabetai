import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabetai/core/widgets.dart';
import 'helpers/pump.dart';

void main() {
  test('yen() edge cases', () {
    expect(yen(300), '¥300');
    expect(yen(200000), '¥200,000');
  });

  test('discount math: floor, never rounds up', () {
    int d(int bill, int pct) => (bill * pct / 100).floor();
    for (final pct in [15, 18, 20, 22, 25]) {
      for (final bill in [300, 999, 1000, 2380, 12345, 200000]) {
        final disc = d(bill, pct);
        expect(disc, lessThanOrEqualTo(bill * pct / 100));
        expect(disc, greaterThan(bill * pct / 100 - 1));
        expect(bill - disc, greaterThan(0));
      }
    }
    expect(d(780, 20), 156);
  });

  testWidgets('EmptyState shows text and runs its action', (t) async {
    var taps = 0;
    await pumpLocalized(t, EmptyState(icon: Icons.search, text: 'Nothing here', action: 'Find', onAction: () => taps++));
    expect(find.text('Nothing here'), findsOneWidget);
    await t.tap(find.text('Find'));
    expect(taps, 1);
  });

  testWidgets('EmptyState without action has no button', (t) async {
    await pumpLocalized(t, const EmptyState(icon: Icons.search, text: 'Empty'));
    expect(find.byType(ElevatedButton), findsNothing);
  });

  testWidgets('Pill shows its text', (t) async {
    await pumpLocalized(t, const Pill('Minimum ¥1,000'));
    expect(find.text('Minimum ¥1,000'), findsOneWidget);
  });
}
