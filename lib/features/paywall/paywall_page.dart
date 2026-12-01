import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../../core/constants.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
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
    return Positioned.fill(child: _PaywallBody(onNotNow: () {
      PaywallService.dismissedThisSession = true;
      ref.read(wallVisibleProvider.notifier).state = false;
    }));
  }
}

class _PaywallBody extends ConsumerStatefulWidget {
  final VoidCallback onNotNow;
  const _PaywallBody({required this.onNotNow});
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
    Widget plan(String id, String title, {bool best = false}) {
      final p = find(id);
      final sel = _selected == id;
      return GestureDetector(
        onTap: () => setState(() => _selected = id),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: sel ? T.orange : Colors.transparent, width: 2)),
          child: Row(children: [
            Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
            if (best) Padding(padding: const EdgeInsets.only(right: 8), child: Pill(l.bestValue)),
            // Always the store's localized price string, never hard-coded.
            Text(p?.price ?? '—', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
          ]),
        ),
      );
    }

    return Material(
      color: T.bg,
      child: SafeArea(
        child: ListView(padding: const EdgeInsets.all(24), children: [
          const SizedBox(height: 24),
          Text(l.paywallTitle, textAlign: TextAlign.center, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
          const SizedBox(height: 24),
          for (final b in [l.paywallB1, l.paywallB2, l.paywallB3])
            Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(children: [const Icon(Icons.check_circle, color: T.green), const SizedBox(width: 10), Expanded(child: Text(b))])),
          const SizedBox(height: 24),
          plan(K.monthlyProductId, l.monthly),
          plan(K.yearlyProductId, l.yearly, best: true),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: _busy || find(_selected) == null
                ? null
                : () async {
                    setState(() => _busy = true);
                    await ref.read(paywallServiceProvider).buy(find(_selected)!);
                    if (mounted) setState(() => _busy = false);
                  },
            child: Text(l.subscribe),
          ),
          const SizedBox(height: 8),
          Text(l.renewalText, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: T.mute)),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            TextButton(onPressed: () => ref.read(paywallServiceProvider).restore(), child: Text(l.restore)),
            TextButton(onPressed: () {}, child: Text(l.terms)),
            TextButton(onPressed: () {}, child: Text(l.privacyPolicy)),
          ]),
          TextButton(onPressed: widget.onNotNow, child: Text(l.notNow)),
        ]),
      ),
    );
  }
}
