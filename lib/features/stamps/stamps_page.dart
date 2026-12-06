import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/constants.dart';
import '../../core/errors.dart';
import '../../core/icons.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../services/providers.dart';
import '../restaurants/restaurant_card.dart';

class StampSlots extends StatelessWidget {
  final int count;
  const StampSlots(this.count, {super.key});
  @override
  Widget build(BuildContext context) => Row(children: [
        for (var i = 0; i < K.stampsForCoupon; i++)
          Expanded(
            child: Container(
              margin: EdgeInsets.only(right: i < K.stampsForCoupon - 1 ? 8 : 0),
              height: 48,
              decoration: BoxDecoration(
                color: i < count ? T.pink : T.pinkL,
                borderRadius: BorderRadius.circular(12),
                border: i < count ? null : Border.all(color: T.border),
              ),
              alignment: Alignment.center,
              child: i < count
                  ? Text('t', style: logoStyle(size: 28, color: Colors.white))
                  : Container(width: 6, height: 6, decoration: const BoxDecoration(color: Color(0xFFF6B5D3), shape: BoxShape.circle)),
            ),
          ),
      ]);
}

class StampsPage extends ConsumerStatefulWidget {
  const StampsPage({super.key});
  @override
  ConsumerState<StampsPage> createState() => _StampsPageState();
}

class _StampsPageState extends ConsumerState<StampsPage> {
  String _q = '';
  int? _filter; // null = all, else exact count (4 = coupons)

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final lang = ref.watch(localeProvider).languageCode;
    final cards = ref.watch(stampsProvider);
    final coupons = ref.watch(couponsProvider).valueOrNull ?? const <Coupon>[];
    final rests = ref.watch(restaurantsProvider).valueOrNull ?? const <Restaurant>[];
    Restaurant? rest(String rid) => rests.where((r) => r.id == rid).firstOrNull;
    final month = DateFormat('MMMM yyyy', lang).format(jstNow());
    return Scaffold(
      backgroundColor: T.bg,
      body: cards.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorRetry(message: loadErrorText(context, e), retry: l.retry, onRetry: () => ref.invalidate(stampsProvider)),
        data: (all) {
          final ready = coupons.where((c) => c.isAvailable).toList();
          final progress = all.where((c) => c.count > 0 && c.count < K.stampsForCoupon).toList();
          bool match(String name, int n) =>
              (_q.isEmpty || name.toLowerCase().contains(_q.toLowerCase())) && (_filter == null || _filter == n);
          final readyShown = ready.where((c) => match(c.restaurantName, K.stampsForCoupon)).toList();
          final progShown = progress.where((c) => match(c.restaurantName, c.count)).toList()
            ..sort((a, b) => b.count.compareTo(a.count));
          Widget counter(int n, String label, {bool pink = false}) => Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .6), borderRadius: BorderRadius.circular(16), border: Border.all(color: T.border)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('$n', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: pink ? T.pink : T.ink)),
                    Text(label, style: const TextStyle(fontSize: 11, color: T.muted)),
                  ]),
                ),
              );
          Widget chip(String label, int? v, {int? n}) {
            final on = _filter == v;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: InkWell(
                onTap: () => setState(() => _filter = v),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                      color: on ? T.pink : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: on ? T.pink : T.pinkM)),
                  child: Row(children: [
                    Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: on ? Colors.white : T.ink)),
                    if (n != null) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(color: on ? Colors.white.withValues(alpha: .25) : T.pinkL, borderRadius: BorderRadius.circular(10)),
                        child: Text('$n', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: on ? Colors.white : T.pink)),
                      ),
                    ],
                  ]),
                ),
              ),
            );
          }

          return ListView(padding: EdgeInsets.zero, children: [
            Container(
              padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 20, 20, 20),
              decoration: const BoxDecoration(gradient: T.headerGradient),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.stampsHeader, style: const TextStyle(fontSize: 11, color: T.muted, letterSpacing: 1.5, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(month, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: -.5)),
                const SizedBox(height: 6),
                Text(l.stampsRule, style: const TextStyle(fontSize: 13, color: T.muted)),
                const SizedBox(height: 14),
                Row(children: [
                  counter(ready.length, l.stampsCounterCoupons, pink: true),
                  const SizedBox(width: 10),
                  counter(progress.length, l.stampsCounterProgress),
                  const SizedBox(width: 10),
                  counter(all.length, l.stampsCounterRestaurants),
                ]),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: TextField(
                onChanged: (v) => setState(() => _q = v),
                decoration: InputDecoration(
                  prefixIcon: const Padding(padding: EdgeInsets.all(14), child: Icn(Ic.search, size: 18)),
                  hintText: l.stampsSearch,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                ),
              ),
            ),
            SizedBox(
              height: 36,
              child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), children: [
                chip(l.stampsAll, null),
                chip('4 ★ ${l.stampsCounterCoupons}', K.stampsForCoupon, n: ready.length),
                for (var n = K.stampsForCoupon - 1; n >= 1; n--)
                  chip('$n ${l.stamps.toLowerCase()}', n, n: progress.where((c) => c.count == n).length),
              ]),
            ),
            if (all.isEmpty && ready.isEmpty)
              EmptyState(icon: Icons.local_activity, text: l.noStamps, action: l.findRestaurant, onAction: () => context.go('/restaurants')),
            if (readyShown.isNotEmpty) ...[
              _Label(l.stampsCouponsReady),
              SizedBox(
                height: 226 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.4),
                child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), children: [
                  for (final c in readyShown)
                    Container(
                      width: 300,
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: T.pinkM, width: 1.5)),
                      child: InkWell(
                        onTap: () => context.push('/coupon/${c.id}'),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            _Avatar(rest(c.rid)),
                            const SizedBox(width: 12),
                            Expanded(child: _Title(c.restaurantName, rest(c.rid)?.category ?? '')),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(color: T.pink, borderRadius: BorderRadius.circular(12)),
                              child: Text(l.stampsCouponTag, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
                            ),
                          ]),
                          const SizedBox(height: 14),
                          const StampSlots(K.stampsForCoupon),
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: const Color(0xFFFFF3E3), borderRadius: BorderRadius.circular(12)),
                            child: Text(
                              '${l.stampsUnlocked} — ${l.stampsLeft(c.expiresAt.difference(DateTime.now()).inDays)}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFFB86E00)),
                            ),
                          ),
                        ]),
                      ),
                    ),
                ]),
              ),
            ],
            if (progShown.isNotEmpty) ...[
              _Label(l.stampsInProgress),
              for (final c in progShown)
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                  child: InkWell(
                    onTap: () => context.push('/restaurant/${c.rid}'),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        _Avatar(rest(c.rid)),
                        const SizedBox(width: 12),
                        Expanded(child: _Title(c.restaurantName, rest(c.rid)?.category ?? '')),
                        Text('${c.count}/${K.stampsForCoupon}', style: const TextStyle(color: T.muted, fontWeight: FontWeight.w700)),
                      ]),
                      const SizedBox(height: 12),
                      StampSlots(c.count),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                            value: c.count / K.stampsForCoupon, minHeight: 4, color: T.pink, backgroundColor: T.track),
                      ),
                      const SizedBox(height: 6),
                      Text(l.stampsMoreVisit(K.stampsForCoupon - c.count), style: const TextStyle(fontSize: 11, color: T.muted)),
                    ]),
                  ),
                ),
            ],
            const SizedBox(height: 16),
          ]);
        },
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
        child: Text(text, style: const TextStyle(fontSize: 13, color: T.muted, fontWeight: FontWeight.w800, letterSpacing: .8)),
      );
}

class _Avatar extends StatelessWidget {
  final Restaurant? r;
  const _Avatar(this.r);
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 44,
          height: 44,
          child: (r == null || r!.photo.isEmpty)
              ? Container(color: T.pinkDim)
              : Image.network(r!.photo, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: T.pinkDim)),
        ),
      );
}

class _Title extends StatelessWidget {
  final String name, sub;
  const _Title(this.name, this.sub);
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        if (sub.isNotEmpty) Text(sub, style: const TextStyle(fontSize: 12, color: T.muted)),
      ]);
}
