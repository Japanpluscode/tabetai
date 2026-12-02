import 'package:flutter_riverpod/flutter_riverpod.dart';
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
