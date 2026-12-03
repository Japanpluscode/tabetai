import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tabetai/core/app_gates.dart';
import 'package:tabetai/features/home/shell.dart';
import 'package:tabetai/services/app_state_providers.dart';
import 'helpers/pump.dart';

/// The bottom bar once grew to the full screen height and left the page with no room (blank screen).
void main() {
  for (final (size, scale) in const [
    (Size(1080, 2460), 1.0),
    (Size(720, 1280), 1.0),
    (Size(1280, 800), 1.0),
    (Size(1080, 2460), 2.0)
  ]) {
    testWidgets(
        'main shell: page fills the screen above a slim bottom bar (${size.width.toInt()}x${size.height.toInt()}, text x$scale)',
        (t) async {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 2.75;
      addTearDown(t.view.reset);
      final router = GoRouter(initialLocation: '/home', routes: [
        ShellRoute(
          builder: (_, s, child) =>
              MainShell(location: s.matchedLocation, child: child),
          routes: [
            GoRoute(
                path: '/home',
                builder: (_, __) => const Center(child: Text('HOME BODY')))
          ],
        ),
      ]);
      await t.pumpWidget(ProviderScope(
        overrides: [
          onlineProvider.overrideWith((_) => Stream.value(true)),
          forceUpdateProvider.overrideWith((_) async => false)
        ],
        child: MaterialApp.router(
          routerConfig: router,
          supportedLocales: const [Locale('en'), Locale('ja')],
          localizationsDelegates: localizationsForTest,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: AppGates(
                child: Stack(children: [
              child ?? const SizedBox.shrink(),
              const SizedBox.shrink()
            ])),
          ),
        ),
      ));
      await t.pumpAndSettle();
      final screen = t.view.physicalSize / t.view.devicePixelRatio;
      final body = t.getCenter(find.text('HOME BODY'));
      final bar = t.getCenter(find.text('Restaurants'));
      expect(body.dy, greaterThan(screen.height * 0.3),
          reason: 'the page has room');
      expect(body.dy, lessThan(screen.height * 0.7));
      expect(bar.dy, greaterThan(screen.height - 100),
          reason: 'the bar sits at the bottom');
      expect(t.getSize(find.text('HOME BODY')).height, greaterThan(0));
    });
  }
}
