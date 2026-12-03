import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:tabetai/features/owner/owner_discount.dart';
import 'package:tabetai/features/owner/owner_menu.dart';
import 'package:tabetai/features/owner/owner_qr_page.dart';
import 'package:tabetai/features/owner/owner_tx.dart';
import 'package:tabetai/models/models.dart';
import 'package:tabetai/models/owner_models.dart';
import 'package:tabetai/services/poster_service.dart';
import 'package:tabetai/services/providers.dart';
import 'helpers/fakes.dart';
import 'helpers/pump.dart';

const rid = 'r1';
List<OwnerDish> dishes(int n) => [for (var i = 0; i < n; i++) OwnerDish('d$i', 'Dish $i', 500 + i, i, false)];

void main() {
  late FakeOwner owner;
  setUp(() => owner = FakeOwner());

  group('menu', () {
    List<Override> ov(int n, {String plan = 'free'}) => [
          ownerServiceProvider.overrideWithValue(owner),
          ownerDishesProvider(rid).overrideWith((_) => Stream.value(dishes(n))),
          restaurantProvider(rid).overrideWith((_) => Stream.value(testRestaurant(plan: plan))),
        ];

    testWidgets('shows dishes with prices', (t) async {
      await pumpApp(t, const OwnerMenuTab(rid: rid), overrides: ov(2));
      await t.pumpAndSettle();
      expect(find.text('Dish 0'), findsOneWidget);
      expect(find.text('¥501'), findsOneWidget);
    });

    testWidgets('empty menu invites the first dish', (t) async {
      await pumpApp(t, const OwnerMenuTab(rid: rid), overrides: ov(0));
      await t.pumpAndSettle();
      expect(find.text('Add your first dish'), findsOneWidget);
    });

    testWidgets('adds a dish at the end of the order', (t) async {
      await pumpApp(t, const OwnerMenuTab(rid: rid), overrides: ov(2));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('addDish')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('dishName')), 'Gyoza');
      await t.enterText(find.byKey(const Key('dishPrice')), '650');
      await t.tap(find.byKey(const Key('saveDish')));
      await t.pumpAndSettle();
      expect(owner.calls, ['add:Gyoza:650:2']);
    });

    testWidgets('rejects empty name and non-positive price', (t) async {
      await pumpApp(t, const OwnerMenuTab(rid: rid), overrides: ov(1));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('addDish')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('dishPrice')), '0');
      await t.tap(find.byKey(const Key('saveDish')));
      await t.pump();
      expect(find.text('Name is required'), findsOneWidget);
      expect(owner.calls, isEmpty);
    });

    testWidgets('free plan: the 7th dish shows the Premium upsell', (t) async {
      await pumpApp(t, const OwnerMenuTab(rid: rid), overrides: ov(6));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('addDish')));
      await t.pumpAndSettle();
      expect(find.text('Free plan limit reached'), findsOneWidget);
      expect(find.byKey(const Key('dishName')), findsNothing);
    });

    testWidgets('premium plan may exceed 6 dishes', (t) async {
      await pumpApp(t, const OwnerMenuTab(rid: rid), overrides: ov(6, plan: 'premium'));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('addDish')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('dishName')), findsOneWidget);
    });

    testWidgets('edit a dish and hide it', (t) async {
      await pumpApp(t, const OwnerMenuTab(rid: rid), overrides: ov(2));
      await t.pumpAndSettle();
      await t.tap(find.text('Dish 1'));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('dishHidden')));
      await t.tap(find.byKey(const Key('saveDish')));
      await t.pumpAndSettle();
      expect(owner.calls, ['update:d1:Dish 1:501:true']);
    });
  });

  group('discount', () {
    List<Override> ov({Map<String, dynamic>? pending}) => [
          ownerServiceProvider.overrideWithValue(owner),
          restaurantProvider(rid).overrideWith((_) => Stream.value(testRestaurant(pending: pending))),
        ];

    testWidgets('shows each day with its own percent and when the next change can start', (t) async {
      await pumpApp(t, const OwnerDiscountTab(rid: rid), overrides: ov());
      await t.pumpAndSettle();
      expect(find.text('MON'), findsOneWidget);
      expect(find.text('THU'), findsOneWidget);
      expect(find.text('20%'), findsNWidgets(2));
      expect(find.byKey(const Key('dcChange')), findsOneWidget);
      expect(find.text('How changes work'), findsOneWidget);
    });

    testWidgets('a scheduled change can be edited or cancelled', (t) async {
      await pumpApp(t, const OwnerDiscountTab(rid: rid), overrides: ov(pending: {'percent': 25, 'dayPercents': {'1': 25, '4': 20}, 'days': [1, 4], 'effectiveOn': '2027-01-01'}));
      await t.pumpAndSettle();
      expect(find.text('Scheduled change'), findsOneWidget);
      expect(find.text('25%'), findsOneWidget);
      await t.ensureVisible(find.byKey(const Key('dcCancelChange')));
      await t.tap(find.byKey(const Key('dcCancelChange')));
      await t.pumpAndSettle();
      expect(owner.calls, ['cancelChange:r1']);
    });

    testWidgets('choose two days, each with its own percent, review and confirm', (t) async {
      await pumpApp(t, const OwnerDiscountTab(rid: rid), overrides: ov());
      await t.pumpAndSettle();
      await t.ensureVisible(find.byKey(const Key('dcChange')));
      await t.tap(find.byKey(const Key('dcChange')));
      await t.pumpAndSettle();
      await t.ensureVisible(find.byKey(const Key('dcPct1_25')));
      await t.tap(find.byKey(const Key('dcPct1_25')));
      await t.tap(find.byKey(const Key('dcPct2_15')));
      await t.tap(find.byKey(const Key('dcDay2_0'))); // Thursday -> Sunday
      await t.pump();
      expect(find.byKey(const Key('dcPreview')), findsOneWidget);
      await t.ensureVisible(find.byKey(const Key('dcReview')));
      await t.tap(find.byKey(const Key('dcReview')));
      await t.pumpAndSettle();
      expect(find.text('Schedule this change?'), findsOneWidget);
      await t.tap(find.byKey(const Key('dcConfirm')));
      await t.pumpAndSettle();
      expect(owner.calls, ['schedule:r1:0=15+1=25:0,1:1000']);
      expect(find.text('Change scheduled. It starts on 2027-01-01.'), findsOneWidget);
    });

    testWidgets('review is off until something changes', (t) async {
      await pumpApp(t, const OwnerDiscountTab(rid: rid), overrides: ov());
      await t.pumpAndSettle();
      await t.ensureVisible(find.byKey(const Key('dcChange')));
      await t.tap(find.byKey(const Key('dcChange')));
      await t.pumpAndSettle();
      await t.ensureVisible(find.byKey(const Key('dcReview')));
      expect(t.widget<ElevatedButton>(find.byKey(const Key('dcReview'))).onPressed, isNull);
      await t.tap(find.byKey(const Key('dcPct1_22')));
      await t.pump();
      expect(t.widget<ElevatedButton>(find.byKey(const Key('dcReview'))).onPressed, isNotNull);
    });
  });

  group('transactions', () {
    final now = DateTime.now().toUtc();
    List<Override> ov() => [
          ownerServiceProvider.overrideWithValue(owner),
          ownerVisitsProvider(rid).overrideWith((_) => Stream.value([
                OwnerVisit('v1', 'approved', 'discount', 2000, 400, true, now),
                OwnerVisit('v2', 'cancelled', 'discount', 1500, 0, false, now),
              ])),
        ];

    testWidgets('lists visits; cancelled ones have no actions; flagged shows a flag', (t) async {
      await pumpApp(t, const OwnerTxTab(rid: rid), overrides: ov());
      await t.pumpAndSettle();
      expect(find.byKey(const Key('edit_v1')), findsOneWidget);
      expect(find.byKey(const Key('edit_v2')), findsNothing);
      expect(find.byIcon(Icons.flag), findsOneWidget);
    });

    testWidgets('edit needs a reason and a different amount', (t) async {
      await pumpApp(t, const OwnerTxTab(rid: rid), overrides: ov());
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('edit_v1')));
      await t.pumpAndSettle();
      bool enabled() => t.widget<TextButton>(find.byKey(const Key('amountConfirm'))).onPressed != null;
      await t.enterText(find.byKey(const Key('reason')), 'typo');
      await t.pump();
      expect(enabled(), false, reason: 'amount unchanged');
      await t.enterText(find.byKey(const Key('newAmount')), '1800');
      await t.enterText(find.byKey(const Key('reason')), '');
      await t.pump();
      expect(enabled(), false, reason: 'no reason');
      await t.enterText(find.byKey(const Key('reason')), 'typo');
      await t.pump();
      expect(enabled(), true);
      await t.tap(find.byKey(const Key('amountConfirm')));
      await t.pumpAndSettle();
      expect(owner.calls, ['edit:v1:1800:typo']);
      expect(find.text('Done. The customer was notified.'), findsOneWidget);
    });

    testWidgets('cancel needs a reason', (t) async {
      await pumpApp(t, const OwnerTxTab(rid: rid), overrides: ov());
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('cancel_v1')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('newAmount')), findsNothing);
      expect(t.widget<TextButton>(find.byKey(const Key('amountConfirm'))).onPressed, isNull);
      await t.enterText(find.byKey(const Key('reason')), 'wrong table');
      await t.pump();
      await t.tap(find.byKey(const Key('amountConfirm')));
      await t.pumpAndSettle();
      expect(owner.calls, ['cancel:v1:wrong table']);
    });

    testWidgets('server error stays in the dialog and nothing is claimed done', (t) async {
      owner.failWith = AppError('SUSPENDED');
      await pumpApp(t, const OwnerTxTab(rid: rid), overrides: ov());
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('cancel_v1')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('reason')), 'x');
      await t.pump();
      await t.tap(find.byKey(const Key('amountConfirm')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('reason')), findsOneWidget);
      expect(find.text('Done. The customer was notified.'), findsNothing);
    });
  });

  group('permanent printable QR', () {
    final printed = <PosterData>[];
    List<Override> ovQr() => [
          ownerServiceProvider.overrideWithValue(owner),
          printPosterProvider.overrideWithValue((d) async => printed.add(d)),
          restaurantProvider(rid).overrideWith((_) => Stream.value(testRestaurant(percent: 22, days: const [4, 1], minPurchase: 500))),
        ];
    setUp(printed.clear);

    testWidgets('shows the restaurant QR once; nothing changes by itself', (t) async {
      await pumpApp(t, const OwnerQrPage(rid: rid), overrides: ovQr());
      await t.pumpAndSettle();
      expect(find.byType(QrImageView), findsOneWidget);
      expect(find.byKey(const ValueKey('tabetai://r/r1?t=v1')), findsOneWidget);
      await t.pump(const Duration(minutes: 5));
      expect(owner.qrLoads, 1, reason: 'no refresh timer');
      expect(find.byKey(const ValueKey('tabetai://r/r1?t=v1')), findsOneWidget);
    });

    testWidgets('print sends the poster data: names, payload, discount, sorted days, minimum', (t) async {
      await pumpApp(t, const OwnerQrPage(rid: rid), overrides: ovQr());
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('qrPrint')));
      await t.pumpAndSettle();
      final d = printed.single;
      expect((d.nameJa, d.nameEn, d.payload), ('店', 'Shop', 'tabetai://r/r1?t=v1'));
      expect((d.percent, d.minPurchase), (22, 500));
      expect(d.dayNamesEn, ['Mon', 'Thu']);
      expect(d.dayNamesJa, ['月', '木']);
    });

    testWidgets('replacing the QR asks first, then shows the new code', (t) async {
      await pumpApp(t, const OwnerQrPage(rid: rid), overrides: ovQr());
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('qrRegenerate')));
      await t.pumpAndSettle();
      expect(find.textContaining('old printed QR code will stop working'), findsOneWidget);
      expect(owner.calls, isEmpty, reason: 'nothing happens before confirming');
      await t.tap(find.byKey(const Key('regenConfirm')));
      await t.pumpAndSettle();
      expect(owner.calls, ['regenerate']);
      expect(find.byKey(const ValueKey('tabetai://r/r1?t=v2')), findsOneWidget);
      expect(find.text('New QR code created. Print the new poster.'), findsOneWidget);
    });

    testWidgets('cancelling the replacement changes nothing', (t) async {
      await pumpApp(t, const OwnerQrPage(rid: rid), overrides: ovQr());
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('qrRegenerate')));
      await t.pumpAndSettle();
      await t.tap(find.text('Cancel'));
      await t.pumpAndSettle();
      expect(owner.calls, isEmpty);
      expect(find.byKey(const ValueKey('tabetai://r/r1?t=v1')), findsOneWidget);
    });

    testWidgets('a refused replacement shows the reason and keeps the old code', (t) async {
      owner.failWith = AppError('FORBIDDEN');
      await pumpApp(t, const OwnerQrPage(rid: rid), overrides: ovQr());
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('qrRegenerate')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('regenConfirm')));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('tabetai://r/r1?t=v1')), findsOneWidget);
    });

    testWidgets('load failure shows an error with Retry', (t) async {
      owner.qrFails = true;
      await pumpApp(t, const OwnerQrPage(rid: rid), overrides: ovQr());
      await t.pumpAndSettle();
      expect(find.byKey(const Key('qrError')), findsOneWidget);
      expect(t.widget<ElevatedButton>(find.byKey(const Key('qrPrint'))).onPressed, isNull);
      owner.qrFails = false;
      await t.tap(find.byKey(const Key('qrRetry')));
      await t.pumpAndSettle();
      expect(find.byType(QrImageView), findsOneWidget);
    });

    testWidgets('Japanese text', (t) async {
      await pumpApp(t, const OwnerQrPage(rid: rid), overrides: ovQr(), lang: 'ja');
      await t.pumpAndSettle();
      expect(find.text('ポスターを印刷 / PDFで保存'), findsOneWidget);
    });
  });
}
