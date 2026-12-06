import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../services/providers.dart';


class CouponsPage extends ConsumerStatefulWidget {
  const CouponsPage({super.key});
  @override
  ConsumerState<CouponsPage> createState() => _CouponsPageState();
}

class _CouponsPageState extends ConsumerState<CouponsPage> {
  bool _used = false;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final coupons = ref.watch(couponsProvider);
    return Scaffold(
      backgroundColor: T.bg,
      body: coupons.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => SafeArea(child: ErrorRetry(message: loadErrorText(context, e), retry: l.retry, onRetry: () => ref.invalidate(couponsProvider))),
        data: (all) {
          final avail = all.where((c) => c.isAvailable).toList()..sort((a, b) => a.expiresAt.compareTo(b.expiresAt));
          final used = all.where((c) => !c.isAvailable).toList();
          final nextDays = avail.isEmpty ? null : avail.first.expiresAt.difference(DateTime.now()).inDays;
          Widget box(String label, String value, {bool pink = false}) => Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: .6), borderRadius: BorderRadius.circular(16)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(label, style: const TextStyle(fontSize: 10, color: T.muted, fontWeight: FontWeight.w800, letterSpacing: 1)),
                    const SizedBox(height: 2),
                    Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: pink ? T.pink : T.ink)),
                  ]),
                ),
              );
          Widget seg(String label, int n, bool on, VoidCallback tap) => Expanded(
                child: InkWell(
                  onTap: tap,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(color: on ? Colors.white : Colors.transparent, borderRadius: BorderRadius.circular(12)),
                    alignment: Alignment.center,
                    child: Text.rich(TextSpan(style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: on ? T.ink : T.muted), children: [
                      TextSpan(text: '$label '),
                      TextSpan(text: '$n', style: TextStyle(color: on ? T.pink : T.muted)),
                    ])),
                  ),
                ),
              );
          final shown = _used ? used : avail;
          return ListView(padding: EdgeInsets.zero, children: [
            Container(
              clipBehavior: Clip.hardEdge,
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [Color(0xFFF8C9E1), Color(0xFFF4B1D3)], begin: Alignment(-.34, -.94), end: Alignment(.34, .94)),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
              ),
              child: Stack(children: [
                Positioned(right: -24, top: 20, child: Opacity(opacity: .28, child: Transform.rotate(angle: -.2, child: const Text('🍜', style: TextStyle(fontSize: 130))))),
                SafeArea(
                bottom: false,
                child: Column(children: [
                  PageHeader(title: l.cpnTitle, sub: l.cpnSub, onBack: () => context.canPop() ? context.pop() : context.go('/home')),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
                    child: Row(children: [
                      box(l.cpnReady, '${avail.length}', pink: true),
                      const SizedBox(width: 10),
                      box(l.cpnNext, nextDays == null ? '–' : l.cpnIn(nextDays)),
                    ]),
                  ),
                ]),
              ),
              ]),
            ),
            Container(
              margin: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: T.card2, borderRadius: BorderRadius.circular(16)),
              child: Row(children: [
                seg(l.available, avail.length, !_used, () => setState(() => _used = false)),
                seg(l.used, used.length, _used, () => setState(() => _used = true)),
              ]),
            ),
            if (shown.isEmpty) EmptyState(icon: Icons.confirmation_number_outlined, text: l.noCoupons),
            for (final c in shown) _CouponTile(c: c, past: _used),
            const SizedBox(height: 24),
          ]);
        },
      ),
    );
  }
}

class _CouponTile extends ConsumerWidget {
  final Coupon c;
  final bool past;
  const _CouponTile({required this.c, required this.past});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final lang = ref.watch(localeProvider).languageCode;
    final r = (ref.watch(restaurantsProvider).valueOrNull ?? const <Restaurant>[]).where((x) => x.id == c.rid).firstOrNull;
    final days = c.expiresAt.difference(DateTime.now()).inDays;
    final frac = (days / 30).clamp(0.0, 1.0);
    final color = past ? T.muted : (days <= 7 ? T.error : T.green);
    final until = l.cpnUntil(DateFormat(lang == 'ja' ? 'M/d' : 'MMM d', lang).format(c.expiresAt.toUtc().add(const Duration(hours: 9))));
    Widget notch(bool top) => Positioned(
          left: 112 - 8,
          top: top ? -8 : null,
          bottom: top ? null : -8,
          child: Container(width: 16, height: 16, decoration: const BoxDecoration(color: T.bg, shape: BoxShape.circle)),
        );
    return InkWell(
      onTap: () => context.push('/coupon/${c.id}'),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        height: 104 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [BoxShadow(color: Color(0x0FE8197A), blurRadius: 12, offset: Offset(0, 3))],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(children: [
          Row(children: [
            Container(
              width: 112,
              decoration: BoxDecoration(
                gradient: past
                    ? const LinearGradient(colors: [Color(0xFFC9C0C5), Color(0xFFB8AEB4)])
                    : const LinearGradient(colors: [T.pink, T.pinkLight], begin: Alignment.topCenter, end: Alignment.bottomCenter),
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text.rich(TextSpan(children: [
                  TextSpan(text: '${c.percent}', style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -1)),
                  const TextSpan(text: '%', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
                ])),
                Text(l.cpnOff, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 1.5)),
              ]),
            ),
            Expanded(
              child: Opacity(
                opacity: past ? .7 : 1,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                    Row(children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: SizedBox(
                          width: 38,
                          height: 38,
                          child: (r == null || r.photo.isEmpty)
                              ? Container(color: T.pinkDim)
                              : Image.network(r.photo, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: T.pinkDim)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(c.restaurantName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                          Text([if (r != null && r.category.isNotEmpty) r.category, l.cpnWholeBill].join(' · '),
                              maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: T.muted, fontSize: 12)),
                        ]),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    if (past)
                      Text(c.status == 'used' ? l.cpnRedeemed : l.expired, style: const TextStyle(color: T.muted, fontWeight: FontWeight.w800, fontSize: 12))
                    else ...[
                      Row(children: [
                        Expanded(child: Text(l.cpnDaysLeft(days), style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 12))),
                        Text(until, style: const TextStyle(color: T.muted, fontSize: 11)),
                      ]),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(value: frac, minHeight: 4, color: color, backgroundColor: T.card2),
                      ),
                    ],
                  ]),
                ),
              ),
            ),
          ]),
          notch(true),
          notch(false),
        ]),
      ),
    );
  }
}

class CouponDetailPage extends ConsumerWidget {
  final String id;
  const CouponDetailPage({super.key, required this.id});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final lang = ref.watch(localeProvider).languageCode;
    final all = ref.watch(couponsProvider).valueOrNull ?? const <Coupon>[];
    final m = all.where((c) => c.id == id);
    if (m.isEmpty) return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    final c = m.first;
    final r = (ref.watch(restaurantsProvider).valueOrNull ?? const <Restaurant>[]).where((x) => x.id == c.rid).firstOrNull;
    final name = r?.name(lang) ?? c.restaurantName;
    final days = c.expiresAt.difference(DateTime.now()).inDays;
    final color = days <= 7 ? T.error : T.green;
    final until = DateFormat(lang == 'ja' ? 'M/d' : 'MMM d', lang).format(c.expiresAt.toUtc().add(const Duration(hours: 9)));
    Widget step(int n, String t, String d) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 30,
              height: 30,
              decoration: const BoxDecoration(color: T.pinkL, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: Text('$n', style: const TextStyle(color: T.pink, fontWeight: FontWeight.w900, fontSize: 13)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                const SizedBox(height: 2),
                Text(d, style: const TextStyle(color: T.muted, fontSize: 13, height: 1.35)),
              ]),
            ),
          ]),
        );
    Widget bullet(String t) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Padding(padding: EdgeInsets.only(top: 6), child: Icon(Icons.circle, size: 5, color: T.pink)),
            const SizedBox(width: 10),
            Expanded(child: Text(t, style: const TextStyle(fontSize: 13, color: T.muted))),
          ]),
        );
    const amberBg = Color(0xFFFAEBDD), amberFg = Color(0xFF8A4B00);
    return Scaffold(
      backgroundColor: T.bg,
      body: Column(children: [
        Expanded(
          child: ListView(padding: EdgeInsets.zero, children: [
            Stack(children: [
              SizedBox(
                height: 190,
                width: double.infinity,
                child: Container(
                  clipBehavior: Clip.hardEdge,
                  decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFFF8C9E1), Color(0xFFF4B1D3)], begin: Alignment(-.34, -.94), end: Alignment(.34, .94))),
                  child: Stack(children: [
                    Positioned(right: -20, top: 40, child: Opacity(opacity: .3, child: Transform.rotate(angle: -.2, child: const Text('🍜', style: TextStyle(fontSize: 130))))),
                  ]),
                ),
              ),
              Positioned(
                left: 16,
                top: MediaQuery.of(context).padding.top + 8,
                child: InkWell(
                  key: const Key('couponBack'),
                  onTap: () => context.canPop() ? context.pop() : context.go('/home'),
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(color: Color(0xE6FFFFFF), shape: BoxShape.circle),
                    child: const Icon(Icons.arrow_back, size: 20, color: T.ink),
                  ),
                ),
              ),
            ]),
            Transform.translate(
              offset: const Offset(0, -46),
              child: Column(children: [
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: const [BoxShadow(color: Color(0x1AE8197A), blurRadius: 24, offset: Offset(0, 8))],
                  ),
                  child: Column(children: [
                    Text(name.toUpperCase(), style: const TextStyle(fontSize: 13, color: T.muted, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
                    const SizedBox(height: 2),
                    Text.rich(TextSpan(children: [
                      TextSpan(text: '${c.percent}', style: const TextStyle(fontSize: 96, fontWeight: FontWeight.w900, color: T.pink, letterSpacing: -4, height: 1.1)),
                      const TextSpan(text: '%', style: TextStyle(fontSize: 38, fontWeight: FontWeight.w900, color: T.pink)),
                    ])),
                    Text(l.cpnOffWhole, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
                    const SizedBox(height: 16),
                    Row(children: [
                      Flexible(child: Text(l.cpnDaysLeft(days), style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 14))),
                      const SizedBox(width: 8),
                      Expanded(child: Text(l.validUntil(until), textAlign: TextAlign.right, style: const TextStyle(color: T.muted, fontSize: 13))),
                    ]),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(value: (days / 30).clamp(0.0, 1.0), minHeight: 6, color: color, backgroundColor: T.card2),
                    ),
                  ]),
                ),
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                  width: double.infinity,
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l.cpnHow, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
                    const SizedBox(height: 6),
                    step(1, l.cpnS1t, l.cpnS1d),
                    step(2, l.cpnS2t, l.cpnS2d),
                    step(3, l.cpnS3t, l.cpnS3d(c.percent)),
                    step(4, l.cpnS4t, l.cpnS4d),
                  ]),
                ),
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  padding: const EdgeInsets.all(18),
                  width: double.infinity,
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l.cpnKnow, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: amberBg, borderRadius: BorderRadius.circular(14)),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Padding(padding: EdgeInsets.only(top: 2), child: Icon(Icons.block_rounded, size: 20, color: amberFg)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(l.cpnNoStampT, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: amberFg)),
                            const SizedBox(height: 2),
                            Text(l.cpnNoStampD(name), style: const TextStyle(fontSize: 13, color: amberFg, height: 1.35)),
                          ]),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(14),
                      width: double.infinity,
                      decoration: BoxDecoration(color: amberBg, borderRadius: BorderRadius.circular(14)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(l.cpnNoComboT, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: amberFg)),
                        const SizedBox(height: 2),
                        Text(l.cpnNoComboD(name, r?.percent ?? 0), style: const TextStyle(fontSize: 13, color: amberFg, height: 1.35)),
                        if (r != null && r.discountDays.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Wrap(crossAxisAlignment: WrapCrossAlignment.center, runSpacing: 6, children: [
                            Padding(padding: const EdgeInsets.only(right: 8), child: Text(l.cpnDaysLbl, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: amberFg))),
                            for (final d in r.discountDays)
                              Container(
                                margin: const EdgeInsets.only(right: 6),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                decoration: BoxDecoration(color: const Color(0xFFF6DCD6), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFEBC4BD))),
                                child: Text(dayNames(l, [d]), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: Color(0xFF8A4B4B))),
                              ),
                          ]),
                        ],
                      ]),
                    ),
                    const SizedBox(height: 14),
                    bullet(l.cpnOnce),
                    bullet(l.cpnOnlyAt(name)),
                    bullet(l.cpnCheck),
                  ]),
                ),
              ]),
            ),
          ]),
        ),
        // Same checks as a normal scan except the day rule. Opens the same QR + bill flow.
        if (c.isAvailable)
          Container(
            decoration: const BoxDecoration(color: T.bg, border: Border(top: BorderSide(color: T.border))),
            padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + MediaQuery.of(context).padding.bottom),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                key: const Key('useCouponNow'),
                onPressed: () => context.push('/scan?rid=${c.rid}&coupon=${c.id}'),
                style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)), elevation: 6, shadowColor: const Color(0x66E8197A)),
                icon: const Icon(Icons.qr_code_scanner_rounded),
                label: Text(l.useCouponNow, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              ),
            ),
          ),
      ]),
    );
  }
}
