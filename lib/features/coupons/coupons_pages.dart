import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../services/providers.dart';

String _d(DateTime d) {
  final j = d.toUtc().add(const Duration(hours: 9));
  return '${j.year}/${j.month.toString().padLeft(2, '0')}/${j.day.toString().padLeft(2, '0')}';
}

class CouponsPage extends ConsumerWidget {
  const CouponsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final coupons = ref.watch(couponsProvider);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(title: Text(l.coupons), bottom: TabBar(tabs: [Tab(text: l.available), Tab(text: l.used)])),
        body: coupons.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ErrorRetry(message: loadErrorText(context, e), retry: l.retry, onRetry: () => ref.invalidate(couponsProvider)),
          data: (all) {
            final avail = all.where((c) => c.isAvailable).toList();
            final used = all.where((c) => !c.isAvailable).toList();
            return TabBarView(children: [_list(context, l, avail, false), _list(context, l, used, true)]);
          },
        ),
      ),
    );
  }

  Widget _list(BuildContext context, AppLocalizations l, List<Coupon> list, bool past) => list.isEmpty
      ? EmptyState(icon: Icons.confirmation_number_outlined, text: l.noCoupons)
      : ListView(padding: const EdgeInsets.all(16), children: [
          for (final c in list)
            AppCard(
              onTap: () => context.push('/coupon/${c.id}'),
              child: Row(children: [
                Container(width: 64, height: 64, decoration: BoxDecoration(color: (past ? T.mute : T.orange).withOpacity(.12), borderRadius: BorderRadius.circular(16)), child: Center(child: Text('${c.percent}%', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: past ? T.mute : T.orange)))),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(c.restaurantName, style: const TextStyle(fontWeight: FontWeight.w800)),
                  Text(l.validUntil(_d(c.expiresAt)), style: const TextStyle(color: T.mute, fontSize: 12)),
                ])),
                if (past) Pill(c.status == 'used' ? l.used : l.expired, color: T.mute),
              ]),
            ),
        ]);
}

class CouponDetailPage extends ConsumerWidget {
  final String id;
  const CouponDetailPage({super.key, required this.id});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final all = ref.watch(couponsProvider).valueOrNull ?? const <Coupon>[];
    final m = all.where((c) => c.id == id);
    if (m.isEmpty) return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    final c = m.first;
    return Scaffold(
      appBar: AppBar(title: Text(l.coupons)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        AppCard(child: Column(children: [
          Text('${c.percent}%', style: const TextStyle(fontSize: 64, fontWeight: FontWeight.w900, color: T.orange)),
          Text(c.restaurantName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
          Text(l.validUntil(_d(c.expiresAt)), style: const TextStyle(color: T.mute)),
          const Divider(height: 28),
          Text(l.couponRules, textAlign: TextAlign.center),
        ])),
        // Same checks as a normal scan except the day rule. Opens the same QR + bill flow.
        if (c.isAvailable) ElevatedButton(onPressed: () => context.push('/scan?rid=${c.rid}&coupon=${c.id}'), child: Text(l.useCoupon)),
      ]),
    );
  }
}
