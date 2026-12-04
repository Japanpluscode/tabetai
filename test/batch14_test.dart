import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabetai/core/categories.dart';
import 'package:tabetai/core/demo.dart';
import 'package:tabetai/features/onboarding/setup_flow.dart';
import 'package:tabetai/features/restaurants/discount_chips.dart';
import 'package:tabetai/features/report/report_pdf.dart';
import 'package:tabetai/models/models.dart';
import 'helpers/pump.dart';

void main() {
  test('one category list feeds the taste picker', () {
    expect(tasteOptions, containsAll(['Ramen', 'Sushi', 'Cafe', 'Curry']));
    expect(cuisineNames.toSet().length, cuisineNames.length);
    expect(cuisineOf('Udon / Soba')?.en, 'Soba & Udon');
  });

  test('discount groups show both percents', () {
    final r = demoRestaurants.firstWhere((r) => r.dayPercents.values.toSet().length > 1, orElse: () => demoRestaurants.first);
    final g = discountGroups(r);
    expect(g.map((e) => e.$2).toSet().length, r.dayPercents.isEmpty ? 1 : r.dayPercents.values.toSet().length);
  });

  testWidgets('chips render one pill per percent', (t) async {
    final r = demoRestaurants.firstWhere((r) => r.dayPercents.values.toSet().length > 1);
    await pumpLocalized(t, DiscountChips(r));
    for (final (_, p) in discountGroups(r)) {
      expect(find.textContaining('$p%', findRichText: true), findsWidgets);
    }
  });

  test('customer report pdf builds', () async {
    final v = Visit(id: 'v', rid: 'r', uid: 'u', status: 'done', kind: 'normal', percent: 20, billTotal: 3000, discountAmount: 600, payable: 2400, createdAt: DateTime(2026, 3, 5), rated: false, restaurantName: 'Test');
    final bytes = await buildCustomerReportPdf(name: 'Aki', year: 2026, month: 3, visits: [v], lang: 'en');
    expect(bytes.length, greaterThan(1000));
  });
}
