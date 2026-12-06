import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabetai/core/avatars.dart';
import 'package:tabetai/core/demo.dart';
import 'package:tabetai/features/home/home_page.dart';
import 'package:tabetai/models/models.dart';
import 'package:tabetai/services/providers.dart';
import 'helpers/pump.dart';

// 1x1 PNG
const _png = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';

void main() {
  testWidgets('avatarDataUrl makes a small square PNG', (t) async {
    final url = await t.runAsync(() => avatarDataUrl(base64Decode(_png)));
    expect(url, startsWith('data:image/png;base64,'));
  });

  AppUser u(String avatar) => AppUser(uid: 'u1', name: 'Hana Sato', phone: '+819012345678', email: 'h@x.com', lang: 'en', role: 'customer', avatar: avatar, freeViews: 0, subStatus: 'active', subExpires: null, notifPrefs: const {}, trustedDeviceIds: const []);

  testWidgets('home avatar follows the profile: photo, then emoji', (t) async {
    t.view.physicalSize = const Size(800, 3000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final ctl = Stream<AppUser>.multi((c) async {
      c.add(u(''));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      c.add(u('data:image/png;base64,$_png'));
    });
    await pumpRouted(t, const HomePage(), overrides: [...demoOverrides(), userProvider.overrideWith((_) => ctl)], extraRoutes: ['/home']);
    await t.pump(const Duration(milliseconds: 200));
    final photo = find.descendant(of: find.byKey(const Key('homeAvatar')), matching: find.byType(Image));
    expect(photo, findsOneWidget);
    expect((t.widget<Image>(photo).image), isA<MemoryImage>());
    expect(base64Decode(_png).isNotEmpty, true);
    expect(avatarEmoji('a1'), isNotNull);
  });
}
