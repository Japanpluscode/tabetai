import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabetai/core/app_gates.dart';
import 'package:tabetai/core/version.dart';
import 'package:tabetai/services/app_state_providers.dart';
import 'package:tabetai/services/notification_service.dart';
import 'package:tabetai/services/push_service.dart';
import 'helpers/pump.dart';

void main() {
  group('isOlderVersion', () {
    test('compares numerically, not as text', () {
      expect(isOlderVersion('1.0.0', '1.0.1'), true);
      expect(isOlderVersion('1.9.0', '1.10.0'), true);
      expect(isOlderVersion('2.0.0', '1.99.99'), false);
    });
    test('equal or newer is fine', () {
      expect(isOlderVersion('1.2.3', '1.2.3'), false);
      expect(isOlderVersion('1.2.4', '1.2.3'), false);
    });
    test('ignores build suffix and short versions', () {
      expect(isOlderVersion('1.0.0+5', '1.0.0'), false);
      expect(isOlderVersion('1.0', '1.0.1'), true);
      expect(isOlderVersion('1.0.0', '0.0.0'), false);
      expect(isOlderVersion('1.0.0', ''), false);
    });
  });

  group('push helpers', () {
    test('safeLink accepts in-app paths only', () {
      expect(safeLink('/receipt/abc'), '/receipt/abc');
      expect(safeLink('https://evil.example'), isNull);
      expect(safeLink('//evil.example'), isNull);
      expect(safeLink(null), isNull);
      expect(safeLink(42), isNull);
    });
    test('channelFor falls back to account', () {
      expect(channelFor({'channel': 'coupons'}), 'coupons');
      expect(channelFor({'channel': 'nope'}), 'account');
      expect(channelFor({}), 'account');
    });
  });

  group('AppGates', () {
    Future<void> open(WidgetTester t, {required bool online, required bool update, String lang = 'en'}) => pumpApp(
          t,
          const AppGates(child: Text('APP')),
          lang: lang,
          overrides: [
            onlineProvider.overrideWith((_) => Stream.value(online)),
            forceUpdateProvider.overrideWith((_) async => update),
          ],
        );

    testWidgets('online and up to date: only the app', (t) async {
      await open(t, online: true, update: false);
      await t.pumpAndSettle();
      expect(find.text('APP'), findsOneWidget);
      expect(find.byKey(const Key('offlineBanner')), findsNothing);
      expect(find.byKey(const Key('openStore')), findsNothing);
    });

    testWidgets('offline: banner above the app, app still visible', (t) async {
      await open(t, online: false, update: false);
      await t.pumpAndSettle();
      expect(find.text("You're offline"), findsOneWidget);
      expect(find.text('APP'), findsOneWidget);
    });

    testWidgets('offline banner in Japanese', (t) async {
      await open(t, online: false, update: false, lang: 'ja');
      await t.pumpAndSettle();
      expect(find.text('オフラインです'), findsOneWidget);
    });

    testWidgets('update required: blocking screen with store button', (t) async {
      await open(t, online: true, update: true);
      await t.pumpAndSettle();
      expect(find.text('Update required'), findsOneWidget);
      expect(find.byKey(const Key('openStore')), findsOneWidget);
    });
  });
}
