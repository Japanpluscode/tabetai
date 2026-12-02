import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabetai/l10n/app_localizations.dart';

const localizationsForTest = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

/// Pumps [child] inside a localized MaterialApp.
Future<void> pumpLocalized(WidgetTester t, Widget child, {String lang = 'en'}) {
  return t.pumpWidget(MaterialApp(
    locale: Locale(lang),
    supportedLocales: const [Locale('en'), Locale('ja')],
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: Scaffold(body: child),
  ));
}

/// Full app shell with Riverpod overrides, for pages that read providers.
Future<void> pumpApp(WidgetTester t, Widget child, {List<Override> overrides = const [], String lang = 'en'}) {
  return t.pumpWidget(ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      locale: Locale(lang),
      supportedLocales: const [Locale('en'), Locale('ja')],
      localizationsDelegates: localizationsForTest,
      home: Scaffold(body: child),
    ),
  ));
}


/// Like [pumpApp] but with a router (for pages that call context.go / pop) and a tall screen.
Future<void> pumpRouted(WidgetTester t, Widget child, {List<Override> overrides = const [], String lang = 'en', List<String> extraRoutes = const []}) async {
  t.view.physicalSize = const Size(800, 6000);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, __) => child),
    GoRoute(path: '/owner', builder: (_, __) => const Scaffold(body: Text('OWNER HOME'))),
    for (final r in extraRoutes) GoRoute(path: r, builder: (_, __) => Scaffold(body: Text('AT $r'))),
  ]);
  await t.pumpWidget(ProviderScope(
    overrides: overrides,
    child: MaterialApp.router(
      routerConfig: router,
      locale: Locale(lang),
      supportedLocales: const [Locale('en'), Locale('ja')],
      localizationsDelegates: localizationsForTest,
    ),
  ));
}
