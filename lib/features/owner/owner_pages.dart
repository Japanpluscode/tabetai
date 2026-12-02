import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/jst.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/owner_models.dart';
import '../../services/providers.dart';
import 'owner_discount.dart';
import 'owner_menu.dart';
import 'owner_tx.dart';

/// Restaurant side. Tabs: Overview, Menu, Discount, Transactions, Reviews.
class OwnerDashboard extends ConsumerWidget {
  const OwnerDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final rid = ref.watch(ownerRestaurantIdProvider);
    return rid.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, __) => Scaffold(appBar: AppBar(title: Text(l.ownerTitle)), body: EmptyState(icon: Icons.error_outline, text: l.errGeneric, action: l.retry, onAction: () => ref.invalidate(ownerRestaurantIdProvider))),
      data: (id) {
        if (id == null) return Scaffold(appBar: AppBar(title: Text(l.ownerTitle)), body: EmptyState(icon: Icons.store_outlined, text: l.ownerNoRestaurant));
        return DefaultTabController(
          length: 5,
          child: Scaffold(
            appBar: AppBar(
              title: Text(l.ownerTitle),
              bottom: TabBar(isScrollable: true, tabs: [
                Tab(text: l.ownerOverview), Tab(text: l.ownerMenu), Tab(text: l.ownerDiscount), Tab(text: l.ownerTx), Tab(text: l.ownerReviews),
              ]),
            ),
            body: TabBarView(children: [
              OwnerOverview(rid: id),
              OwnerMenuTab(rid: id),
              OwnerDiscountTab(rid: id),
              OwnerTxTab(rid: id),
              OwnerReviewsTab(rid: id),
            ]),
          ),
        );
      },
    );
  }
}

class OwnerOverview extends ConsumerWidget {
  final String rid;
  const OwnerOverview({super.key, required this.rid});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final visits = ref.watch(ownerVisitsProvider(rid));
    final r = ref.watch(restaurantProvider(rid)).valueOrNull;
    return visits.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => EmptyState(icon: Icons.error_outline, text: l.errGeneric, action: l.retry, onAction: () => ref.invalidate(ownerVisitsProvider(rid))),
      data: (list) {
        final st = OwnerStats.from(list, jstNow());
        Widget stat(String t, String v) => Expanded(child: AppCard(child: Column(children: [Text(v, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22, color: T.orange)), Text(t, style: const TextStyle(fontSize: 12, color: T.mute), textAlign: TextAlign.center)])));
        return ListView(padding: const EdgeInsets.all(16), children: [
          if (r?.pendingChange != null)
            AppCard(child: Row(children: [const Icon(Icons.schedule, color: T.orange), const SizedBox(width: 8), Expanded(child: Text('${l.pendingChangeLabel}: ${r!.pendingChange!['percent']}% · ${r.pendingChange!['effectiveOn']}'))])),
          Row(children: [stat(l.visitsToday, '${st.today}'), const SizedBox(width: 8), stat(l.discountGiven, yen(st.discountGiven))]),
          Row(children: [stat(l.flaggedLabel, '${st.flagged}'), const SizedBox(width: 8), stat(l.visitsLatest, '${list.length}')]),
          AppCard(
            child: Column(children: [
              Text(l.qrTitle, style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              ElevatedButton(key: const Key('showQr'), onPressed: () => context.push('/owner/qr?rid=$rid'), child: Text(l.showQr)),
            ]),
          ),
        ]);
      },
    );
  }
}

class OwnerReviewsTab extends ConsumerWidget {
  final String rid;
  const OwnerReviewsTab({super.key, required this.rid});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    return ref.watch(ownerReviewsProvider(rid)).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => EmptyState(icon: Icons.error_outline, text: l.errGeneric, action: l.retry, onAction: () => ref.invalidate(ownerReviewsProvider(rid))),
          data: (list) {
            final shown = list.where((r) => !r.hidden).toList();
            if (shown.isEmpty) return EmptyState(icon: Icons.star_border, text: l.noItems);
            return ListView(padding: const EdgeInsets.all(16), children: [
              for (final r in shown)
                AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [for (var i = 0; i < r.stars; i++) const Icon(Icons.star_rounded, color: Colors.amber, size: 18)]),
                  if (r.comment.isNotEmpty) Text(r.comment),
                ])),
            ]);
          },
        );
  }
}
