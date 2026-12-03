import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabetai/features/auth/auth_pages.dart';
import 'package:tabetai/features/owner/owner_report_page.dart';
import 'package:tabetai/features/owner/owner_support_pages.dart';
import 'package:tabetai/models/owner_models.dart';

import 'package:tabetai/services/providers.dart';
import 'helpers/fakes.dart';
import 'helpers/pump.dart';

void main() {
  late FakeAuth auth;
  late FakeScan scan;
  late FakeRepo repo;
  List<Override> ov() => [
        authServiceProvider.overrideWithValue(auth),
        scanServiceProvider.overrideWithValue(scan),
        repoProvider.overrideWithValue(repo),
        userProvider.overrideWith((_) => Stream.value(testUser())),
      ];
  setUp(() {
    auth = FakeAuth()..email = 'o@x.com';
    scan = FakeScan();
    repo = FakeRepo();
  });

  testWidgets('settings: toggles save, password reset, delete sheet', (t) async {
    await pumpRouted(t, const OwnerSettingsPage(), overrides: ov());
    await t.pumpAndSettle();
    expect(find.text('New visits'), findsOneWidget);
    await t.tap(find.byKey(const Key('pref_reviews')));
    await t.pumpAndSettle();
    expect(repo.prefsSaved.last['reviews'], false);
    await t.tap(find.byKey(const Key('changePw')));
    await t.pumpAndSettle();
    expect(auth.resets, ['o@x.com']);
    await t.tap(find.byKey(const Key('settingsDelete')));
    await t.pumpAndSettle();
    expect(find.text('Delete account?'), findsOneWidget);
    await t.tap(find.byKey(const Key('deleteKeep')));
    await t.pumpAndSettle();
    expect(find.text('Delete account?'), findsNothing);
    expect(scan.deletedWith, isNull);
    await t.tap(find.byKey(const Key('settingsLogout')));
    await t.pumpAndSettle();
    expect(find.text('Log out'), findsWidgets);
  });

  testWidgets('delete without a phone deletes at once', (t) async {
    auth.phone = null;
    await pumpRouted(t, const OwnerSettingsPage(), overrides: ov());
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('settingsDelete')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('deleteGo')));
    await t.pumpAndSettle();
    expect(scan.deletedWith, '');
    expect(auth.signedOut, true);
  });

  testWidgets('help: accordion opens one answer', (t) async {
    await pumpRouted(t, const OwnerHelpPage(), overrides: ov());
    expect(find.byKey(const Key('faqA_0')), findsOneWidget);
    await t.tap(find.byKey(const Key('faq_3')));
    await t.pump();
    expect(find.byKey(const Key('faqA_0')), findsNothing);
    expect(find.textContaining('6 menu dishes'), findsOneWidget);
    expect(find.text('Still need help? Contact us'), findsOneWidget);
  });

  testWidgets('contact: sends the chosen topic', (t) async {
    await pumpRouted(t, const OwnerContactPage(), overrides: ov());
    expect(t.widget<FilledButton>(find.byKey(const Key('contactSend'))).onPressed, isNull);
    await t.tap(find.byKey(const Key('cat_suggestion')));
    await t.enterText(find.byKey(const Key('contactText')), 'Add a map');
    await t.pump();
    await t.tap(find.byKey(const Key('contactSend')));
    await t.pumpAndSettle();
    expect(scan.reports, ['null:suggestion:Add a map']);
  });

  testWidgets('legal pages show their sections', (t) async {
    await pumpRouted(t, const OwnerLegalPage(OwnerLegal.partner), overrides: ov());
    expect(find.text('Restaurant partner agreement'), findsOneWidget);
    expect(find.text('Last updated November 1, 2026'), findsOneWidget);
    expect(find.text('Ending the agreement'), findsOneWidget);
  });

  test('month report numbers', () {
    final now = DateTime.now().toUtc();
    final y = now.year, m = now.month;
    OwnerVisit v(String id, String uid, DateTime d, {String status = 'approved', int bill = 1000, int disc = 200, String kind = 'discount', bool stamped = false}) =>
        OwnerVisit(id, status, kind, bill, disc, false, d, customerId: uid, stamped: stamped);
    final d = DateTime.utc(y, m, 3, 3);
    final prev = DateTime.utc(y, m - 1 <= 0 ? 12 : m - 1, 10, 3);
    final list = [
      v('1', 'a', d, stamped: true),
      v('2', 'b', d),
      v('3', 'b', DateTime.utc(y, m, 20, 3), status: 'edited'),
      v('4', 'c', d, status: 'cancelled'),
      v('5', 'a', prev),
    ];
    final r = MonthReport.build(list, const [], y, m);
    expect(r.customers, 2);
    expect(r.returning, 1);
    expect(r.newCustomers, 1);
    expect(r.returnRate, 50);
    expect(r.transactions, 3);
    expect(r.revenue, 2400);
    expect(r.given, 600);
    expect(r.stamps, 1);
    expect(r.corrected, 1);
    expect(r.cancelled, 1);
    expect(r.unchanged, 2);
    expect(r.weeks[0], 2);
    expect(r.weeks[2], 1);
  });

  testWidgets('report page shows the month and previous months', (t) async {
    await pumpRouted(t, const OwnerReportPage(rid: 'r1'), overrides: [
      ...ov(),
      ownerVisitsProvider('r1').overrideWith((_) => Stream.value(<OwnerVisit>[])),
      ownerReviewsProvider('r1').overrideWith((_) => Stream.value(<OwnerReview>[])),
      restaurantProvider('r1').overrideWith((_) => Stream.value(testRestaurant(days: const [2, 4]))),
    ]);
    await t.pumpAndSettle();
    expect(find.text('Export PDF'), findsOneWidget);
    expect(find.textContaining('(month in progress)'), findsOneWidget);
    expect(find.text('Discount this month'), findsOneWidget);
    expect(find.text('20%'), findsNWidgets(2));
    await t.tap(find.byKey(const Key('month_1')));
    await t.pump();
    expect(find.textContaining('(month in progress)'), findsNothing);
  });
}
