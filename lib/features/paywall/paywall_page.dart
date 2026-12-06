import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../../core/constants.dart';
import '../../core/router.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../services/paywall_service.dart';
import '../../services/providers.dart';

/// Opens the paywall now, even if the user pressed "Not now" earlier in this session
/// (used by the menu, the Scan button and anything else the user taps on purpose).
void openPaywall(T Function<T>(ProviderListenable<T>) read) {
  PaywallService.dismissedThisSession = false;
  read(wallVisibleProvider.notifier).state = true;
}

/// Overlay above every screen. Rules (blueprint section 4):
/// - Shows after 5 restaurant detail opens, and on every app open until subscribed.
/// - "Not now" hides it for this session only.
/// - Never shown to subscribers. Access is decided by the server field users.subscription.
class PaywallOverlay extends ConsumerStatefulWidget {
  const PaywallOverlay({super.key});
  @override
  ConsumerState<PaywallOverlay> createState() => _PaywallOverlayState();
}

class _PaywallOverlayState extends ConsumerState<PaywallOverlay> with WidgetsBindingObserver {
  DateTime? _backgroundedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onAppOpen());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.paused) _backgroundedAt = DateTime.now();
    if (s == AppLifecycleState.resumed && _backgroundedAt != null) {
      // Resume after 30 minutes counts as a new app open.
      if (DateTime.now().difference(_backgroundedAt!).inMinutes >= 30) {
        PaywallService.dismissedThisSession = false;
        _onAppOpen();
      }
    }
  }

  Future<void> _onAppOpen() async {
    final seen = await ref.read(paywallServiceProvider).wallSeenBefore();
    if (seen) ref.read(wallVisibleProvider.notifier).state = true;
  }

  @override
  Widget build(BuildContext context) {
    // Payment went through: close the wall and show the happy "you are in" page.
    ref.listen(userProvider, (prev, next) {
      final was = prev?.valueOrNull?.subscribed == true;
      if (!was && next.valueOrNull?.subscribed == true && ref.read(wallVisibleProvider)) {
        ref.read(wallVisibleProvider.notifier).state = false;
        ref.read(wallFromProfileProvider.notifier).state = false;
        ref.read(routerProvider).push('/subscription');
      }
    });
    final visible = ref.watch(wallVisibleProvider);
    final user = ref.watch(userProvider).valueOrNull;
    if (kDebugMode) debugPrint('PAYWALL visible=$visible dismissed=${PaywallService.dismissedThisSession} subscribed=${user?.subscribed}');
    if (user?.subscribed == true || !visible || PaywallService.dismissedThisSession) {
      return const SizedBox.shrink();
    }
    final plansMode = ref.watch(wallFromProfileProvider);
    return Positioned.fill(
        child: _PaywallBody(
      plansMode: plansMode,
      views: user?.freeViews ?? 0,
      onNotNow: () {
        PaywallService.dismissedThisSession = true;
        ref.read(wallVisibleProvider.notifier).state = false;
      },
      onBack: () {
        ref.read(wallFromProfileProvider.notifier).state = false;
        ref.read(wallVisibleProvider.notifier).state = false;
      },
    ));
  }
}

class _PaywallBody extends ConsumerStatefulWidget {
  final VoidCallback onNotNow, onBack;
  final bool plansMode;
  final int views;
  const _PaywallBody({required this.onNotNow, required this.onBack, required this.plansMode, required this.views});
  @override
  ConsumerState<_PaywallBody> createState() => _PaywallBodyState();
}

class _PaywallBodyState extends ConsumerState<_PaywallBody> {
  List<ProductDetails> _products = [];
  String _selected = K.yearlyProductId;
  bool _busy = false;
  bool _buyFailed = false;

  @override
  void initState() {
    super.initState();
    ref.read(paywallServiceProvider).products().then((p) {
      if (mounted) setState(() => _products = p);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    ProductDetails? find(String id) => _products.where((p) => p.id == id).cast<ProductDetails?>().firstWhere((_) => true, orElse: () => null);
    String sub(String id) {
      if (id != K.yearlyProductId) return l.pwCancelAny;
      final y = find(K.yearlyProductId), m = find(K.monthlyProductId);
      if (y == null || m == null || m.rawPrice <= 0) return l.pwCancelAny;
      final perMonth = y.rawPrice / 12;
      final pct = ((1 - y.rawPrice / (m.rawPrice * 12)) * 100).round();
      final shown = '${y.currencySymbol}${perMonth.round()}';
      return pct > 0 ? l.pwAboutMonth(pct, shown) : l.pwCancelAny;
    }

    Widget plan(String id, String title, {bool best = false}) {
      final p = find(id);
      final sel = _selected == id;
      return Expanded(
        child: GestureDetector(
          onTap: () => setState(() => _selected = id),
          child: Stack(clipBehavior: Clip.none, children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
              decoration: BoxDecoration(color: sel ? T.pinkDim : Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: sel ? T.pink : T.border, width: 2)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: T.muted)),
                const SizedBox(height: 4),
                // Always the store's localized price string, never hard-coded.
                Text.rich(TextSpan(children: [
                  TextSpan(text: p?.price ?? '—', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 24, letterSpacing: -.5)),
                  TextSpan(text: id == K.yearlyProductId ? l.pwPerYear : l.pwPerMonth, style: const TextStyle(fontSize: 13, color: T.muted)),
                ])),
                const SizedBox(height: 4),
                Text(sub(id), style: const TextStyle(fontSize: 11.5, color: T.muted, height: 1.35)),
              ]),
            ),
            if (best)
              Positioned(
                top: -10,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: T.pink, borderRadius: BorderRadius.circular(99)),
                  child: Text(l.bestValue.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
                ),
              ),
          ]),
        ),
      );
    }

    Widget benefit(String t) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(children: [
            Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: const Icon(Icons.check_rounded, size: 17, color: T.pink),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(t, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white))),
          ]),
        );

    final top = MediaQuery.of(context).padding.top;
    final ja = Localizations.localeOf(context).languageCode == 'ja';
    return Material(
      color: T.pink,
      child: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFFE8197A), Color(0xFFF2509E), Color(0xFFF68AB8)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
        child: Column(children: [
          // Top: the promise, the proof (a real bill), and why.
          Expanded(
            child: Stack(children: [
              Positioned(right: -50, top: -30, child: Container(width: 190, height: 190, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .1)))),
              Positioned(left: -60, bottom: 10, child: Container(width: 150, height: 150, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .08)))),
              Padding(
                padding: EdgeInsets.fromLTRB(24, top + 14, 24, 8),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width - 48,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        if (widget.plansMode)
                          Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: InkWell(
                              key: const Key('pwBack'),
                              onTap: widget.onBack,
                              borderRadius: BorderRadius.circular(12),
                              child: Container(width: 38, height: 38, decoration: BoxDecoration(color: Colors.white.withValues(alpha: .25), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.chevron_left_rounded, color: Colors.white, size: 26)),
                            ),
                          ),
                        Text('tabetai', style: logoStyle(size: 26, color: Colors.white)),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(color: Colors.white.withValues(alpha: .25), borderRadius: BorderRadius.circular(8)),
                          child: const Text('PREMIUM', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 10.5, letterSpacing: 1.4)),
                        ),
                      ]),
                      const SizedBox(height: 18),
                      Text(l.pwHeadline, style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w900, letterSpacing: -1, height: 1.08)),
                      const SizedBox(height: 18),
                      Transform.rotate(
                        angle: -0.025,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 24, offset: Offset(0, 10))]),
                          child: Row(children: [
                            const Text('🍜', style: TextStyle(fontSize: 30)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(ja ? '2人分のラーメンセット' : 'Ramen set for two', style: const TextStyle(fontSize: 12, color: T.muted, fontWeight: FontWeight.w600)),
                                Text.rich(TextSpan(children: [
                                  const TextSpan(text: '¥3,200', style: TextStyle(fontSize: 14, color: T.muted2, decoration: TextDecoration.lineThrough)),
                                  const TextSpan(text: '  ¥2,400', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: T.pink)),
                                ])),
                              ]),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                              decoration: BoxDecoration(color: T.green, borderRadius: BorderRadius.circular(11)),
                              child: const Text('-25%', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
                            ),
                          ]),
                        ),
                      ),
                      const SizedBox(height: 16),
                      benefit(l.pwB1T),
                      benefit(l.pwB2T),
                      benefit(l.pwB3T),
                    ]),
                  ),
                ),
              ),
            ]),
          ),
          // Bottom: choose and go.
          Container(
            padding: EdgeInsets.fromLTRB(20, 18, 20, MediaQuery.of(context).padding.bottom + 6),
            decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(32)), boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 24, offset: Offset(0, -6))]),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [plan(K.yearlyProductId, l.yearly, best: true), const SizedBox(width: 10), plan(K.monthlyProductId, l.monthly)])),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: _busy || find(_selected) == null
                    ? null
                    : () async {
                        setState(() {
                          _busy = true;
                          _buyFailed = false;
                        });
                        try {
                          await ref.read(paywallServiceProvider).buy(find(_selected)!);
                        } catch (_) {
                          _buyFailed = true;
                        }
                        if (mounted) setState(() => _busy = false);
                      },
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 58), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), elevation: 10, shadowColor: const Color(0x99E8197A)),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Flexible(child: Text(_selected == K.yearlyProductId ? l.pwActivateAnnual : l.pwActivateMonthly, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17.5))),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded, size: 22),
                ]),
              ),
              ValueListenableBuilder<bool>(
                valueListenable: PaywallService.verifyFailed,
                builder: (_, failed, __) => (failed || _buyFailed)
                    ? Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(failed ? l.pwVerifyFailed : l.errGeneric, key: const Key('pwError'), textAlign: TextAlign.center, style: const TextStyle(color: T.error, fontSize: 12.5, fontWeight: FontWeight.w600)),
                      )
                    : const SizedBox.shrink(),
              ),
              const SizedBox(height: 6),
              Text(l.pwCancelAny, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: T.muted, fontWeight: FontWeight.w600)),
              if (!widget.plansMode) TextButton(key: const Key('pwNotNow'), onPressed: widget.onNotNow, child: Text(l.notNow, style: const TextStyle(color: T.muted2, fontWeight: FontWeight.w700, fontSize: 13.5))),
              Wrap(alignment: WrapAlignment.center, children: [
                TextButton(onPressed: () => ref.read(paywallServiceProvider).restore(), style: TextButton.styleFrom(minimumSize: const Size(0, 28), tapTargetSize: MaterialTapTargetSize.shrinkWrap), child: Text(l.restore, style: const TextStyle(fontSize: 11.5, color: T.muted2))),
                TextButton(onPressed: () => _legal(ref, '/terms'), style: TextButton.styleFrom(minimumSize: const Size(0, 28), tapTargetSize: MaterialTapTargetSize.shrinkWrap), child: Text(l.terms, style: const TextStyle(fontSize: 11.5, color: T.muted2))),
                TextButton(onPressed: () => _legal(ref, '/privacy'), style: TextButton.styleFrom(minimumSize: const Size(0, 28), tapTargetSize: MaterialTapTargetSize.shrinkWrap), child: Text(l.privacyPolicy, style: const TextStyle(fontSize: 11.5, color: T.muted2))),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// The paywall is an overlay: close it, then open the page on top of the app.
void _legal(WidgetRef ref, String path) {
  ref.read(wallVisibleProvider.notifier).state = false;
  ref.read(routerProvider).push(path);
}
