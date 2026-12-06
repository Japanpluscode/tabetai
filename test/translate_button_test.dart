import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabetai/core/demo.dart';
import 'package:tabetai/features/detail/restaurant_detail_page.dart';
import 'package:tabetai/models/models.dart';
import 'package:tabetai/services/providers.dart';
import 'helpers/pump.dart';

void main() {
  final user = AppUser(uid: 'u1', name: 'Hana Sato', phone: '+819012345678', email: 'h@x.com', lang: 'en', role: 'customer', avatar: '', freeViews: 0, subStatus: 'active', subExpires: null, notifPrefs: const {}, trustedDeviceIds: const []);
  List<Override> ov() => [...demoOverrides(), userProvider.overrideWith((_) => Stream.value(user))];

  testWidgets('English: "See menu in English" translates on tap and can show the original again', (t) async {
    await pumpRouted(t, const RestaurantDetailPage(id: demoRid), overrides: ov());
    await t.pumpAndSettle();
    final btn = find.byKey(const Key('translate_menu'));
    await t.scrollUntilVisible(btn, 300, scrollable: find.byType(Scrollable).first);
    expect(find.text('See menu in English'), findsOneWidget);
    expect(find.textContaining('(EN)'), findsNothing);
    await t.tap(btn);
    await t.pump();
    expect(find.text('Translating…'), findsOneWidget);
    await t.pumpAndSettle();
    expect(find.textContaining('(EN)'), findsWidgets);
    expect(find.text('Show original'), findsOneWidget);
    await t.tap(btn);
    await t.pumpAndSettle();
    expect(find.textContaining('(EN)'), findsNothing);
  });

  testWidgets('Japanese: no translate button', (t) async {
    await pumpRouted(t, const RestaurantDetailPage(id: demoRid), overrides: [...ov(), localeProvider.overrideWith((_) => LocaleNotifier()..state = const Locale('ja'))], lang: 'ja');
    await t.pumpAndSettle();
    expect(find.byKey(const Key('translate_menu')), findsNothing);
    expect(find.byKey(const Key('translate_reviews')), findsNothing);
  });
}
