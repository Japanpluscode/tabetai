import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'core/app_gates.dart';
import 'core/router.dart';
import 'services/push_service.dart';
import 'core/theme.dart';
import 'features/paywall/paywall_page.dart';
import 'features/splash/splash_overlay.dart';
import 'l10n/app_localizations.dart';
import 'services/providers.dart';

class TabetaiApp extends ConsumerStatefulWidget {
  const TabetaiApp({super.key});
  @override
  ConsumerState<TabetaiApp> createState() => _TabetaiAppState();
}

class _TabetaiAppState extends ConsumerState<TabetaiApp> {
  StreamSubscription<List<PurchaseDetails>>? _purchases;

  @override
  void initState() {
    super.initState();
    // Verify every store purchase on the server (blueprint P7).
    _purchases = ref.read(paywallServiceProvider).listen();
    PushService.init(ref.read(routerProvider)).catchError((_) {});
  }

  @override
  void dispose() {
    _purchases?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'tabetai',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(locale),
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('ja')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
      // The paywall is an overlay above every screen, not a route.
      builder: (context, child) => AppGates(
        child: Stack(children: [
          child ?? const SizedBox.shrink(),
          const PaywallOverlay(),
          const Positioned.fill(child: SplashOverlay()),
        ]),
      ),
    );
  }
}
