import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../../core/constants.dart';
import '../../core/router.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../services/paywall_service.dart';
import '../../services/providers.dart';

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
    final visible = ref.watch(wallVisibleProvider);
    final user = ref.watch(userProvider).valueOrNull;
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
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: sel ? T.pink : T.border, width: 2)),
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

    Widget benefit(String emoji, String t, String d) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(color: T.pinkDim, borderRadius: BorderRadius.circular(13)),
              alignment: Alignment.center,
              child: Text(emoji, style: const TextStyle(fontSize: 21)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(d, style: const TextStyle(fontSize: 12.5, color: T.muted, height: 1.45)),
              ]),
            ),
          ]),
        );

    return Material(
      color: T.bg,
      child: Column(children: [
        Expanded(
          child: ListView(padding: EdgeInsets.zero, children: [
            Container(
              padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 24, 20, 28),
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [T.pink, T.pinkLight], begin: Alignment(-.34, -.94), end: Alignment(.34, .94)),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (widget.plansMode)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: InkWell(
                      key: const Key('pwBack'),
                      onTap: widget.onBack,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: .2), borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.chevron_left_rounded, color: Colors.white, size: 26),
                      ),
                    ),
                  ),
                Text(widget.plansMode ? l.pwKicker : l.pwKickerGate, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1)),
                const SizedBox(height: 6),
                Text(l.pwHeadline, style: const TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.w900, letterSpacing: -.6, height: 1.15)),
                const SizedBox(height: 8),
                Text(widget.plansMode ? l.pwSub : l.pwSubGate(widget.views), style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.45)),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                  child: Row(children: [
                    const Text('🍜', style: TextStyle(fontSize: 26)),
                    const SizedBox(width: 12),
                    Expanded(child: Text(l.pwExample, style: const TextStyle(fontSize: 13, color: T.muted, height: 1.45))),
                  ]),
                ),
                benefit('🏷️', l.pwB1T, l.pwB1),
                benefit('🎟️', l.pwB2T, l.pwB2),
                benefit('🏆', l.pwB3T, l.pwB3),
                benefit('⭐', l.pwB4T, l.pwB4),
                const SizedBox(height: 14),
                Row(children: [plan(K.yearlyProductId, l.yearly, best: true), const SizedBox(width: 10), plan(K.monthlyProductId, l.monthly)]),
              ]),
            ),
          ]),
        ),
        Container(
          decoration: const BoxDecoration(color: T.bg, border: Border(top: BorderSide(color: T.border))),
          padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(context).padding.bottom + 8),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ElevatedButton(
              onPressed: _busy || find(_selected) == null
                  ? null
                  : () async {
                      setState(() => _busy = true);
                      await ref.read(paywallServiceProvider).buy(find(_selected)!);
                      if (mounted) setState(() => _busy = false);
                    },
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 58), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), elevation: 6, shadowColor: const Color(0x66E8197A)),
              child: Text(_selected == K.yearlyProductId ? l.pwActivateAnnual : l.pwActivateMonthly, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
            ),
            if (!widget.plansMode) TextButton(key: const Key('pwNotNow'), onPressed: widget.onNotNow, child: Text(l.notNow, style: const TextStyle(color: T.muted, fontWeight: FontWeight.w800, fontSize: 15))),
            const SizedBox(height: 4),
            Text(l.pwRenews, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: T.muted, height: 1.5)),
            Wrap(alignment: WrapAlignment.center, children: [
              TextButton(onPressed: () => ref.read(paywallServiceProvider).restore(), child: Text(l.restore)),
              TextButton(onPressed: () => _legal(ref, '/terms'), child: Text(l.terms)),
              TextButton(onPressed: () => _legal(ref, '/privacy'), child: Text(l.privacyPolicy)),
            ]),
          ]),
        ),
      ]),
    );
  }
}

/// The paywall is an overlay: close it, then open the page on top of the app.
void _legal(WidgetRef ref, String path) {
  ref.read(wallVisibleProvider.notifier).state = false;
  ref.read(routerProvider).push(path);
}
