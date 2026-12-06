import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:tabetai/features/paywall/paywall_page.dart';
import 'package:tabetai/models/models.dart';
import 'package:tabetai/services/paywall_service.dart';
import 'package:tabetai/services/providers.dart';
import 'helpers/pump.dart';

class _FakeWall extends PaywallService {
  @override
  Future<bool> wallSeenBefore() async => false;
  @override
  Future<List<ProductDetails>> products() async => [];
}

void main() {
  final user = AppUser(uid: 'u1', name: 'B', phone: '', email: 'b@b.com', lang: 'en', role: 'customer', avatar: '', freeViews: 0, subStatus: 'none', subExpires: null, notifPrefs: const {}, trustedDeviceIds: const []);

  Future<ProviderContainer> pump(WidgetTester t, {required String size}) async {
    final sizes = {'small': const Size(360, 640), 'big': const Size(412, 915)};
    t.view.physicalSize = sizes[size]!;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final c = ProviderContainer(overrides: [userProvider.overrideWith((_) => Stream.value(user)), paywallServiceProvider.overrideWithValue(_FakeWall())]);
    addTearDown(c.dispose);
    await t.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        locale: const Locale('en'),
        supportedLocales: const [Locale('en'), Locale('ja')],
        localizationsDelegates: localizationsForTest,
        home: const Scaffold(body: Stack(children: [Center(child: Text('APP')), PaywallOverlay()])),
      ),
    ));
    await t.pump();
    return c;
  }

  for (final size in ['small', 'big']) {
    testWidgets('paywall opens on request and fits the $size screen', (t) async {
      PaywallService.dismissedThisSession = false;
      final c = await pump(t, size: size);
      expect(find.byKey(const Key('pwNotNow')), findsNothing);
      c.read(wallVisibleProvider.notifier).state = true;
      await t.pump();
      await t.pump();
      expect(t.takeException(), isNull);
      expect(find.byKey(const Key('pwNotNow')), findsOneWidget);
    });
  }

  testWidgets('after "Not now" it still opens when the user asks again (menu or scan)', (t) async {
    PaywallService.dismissedThisSession = false;
    final c = await pump(t, size: 'big');
    c.read(wallVisibleProvider.notifier).state = true;
    await t.pump();
    await t.tap(find.byKey(const Key('pwNotNow')));
    await t.pump();
    expect(find.byKey(const Key('pwNotNow')), findsNothing);
    openPaywall(c.read);
    await t.pump();
    await t.pump();
    expect(find.byKey(const Key('pwNotNow')), findsOneWidget);
  });
}
