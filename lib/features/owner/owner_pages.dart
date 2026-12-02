import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/errors.dart';
import '../../core/jst.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/owner_models.dart';
import '../../services/providers.dart';
import 'owner_discount.dart';
import 'owner_menu.dart';
import 'owner_tx.dart';
import 'register_restaurant_page.dart';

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
              actions: [
                PopupMenuButton<String>(
                  key: const Key('ownerMenu'),
                  tooltip: l.menuMore,
                  onSelected: (v) => context.push('/owner/$v?rid=$id'),
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'profile', child: Text(l.restProfile)),
                    PopupMenuItem(value: 'staff', child: Text(l.staffTitle)),
                    PopupMenuItem(value: 'plan', child: Text(l.planTitle)),
                  ],
                ),
              ],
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
        final banner = r == null ? '' : statusBanner(l, r);
        return ListView(padding: const EdgeInsets.all(16), children: [
          if (banner.isNotEmpty) AppCard(child: Row(children: [const Icon(Icons.info_outline, color: T.orange), const SizedBox(width: 8), Expanded(child: Text(banner, key: const Key('statusBanner')))])),
          if (r != null && (r.status == 'approved' || r.status == 'paused'))
            AppCard(child: SwitchListTile(
              key: const Key('pauseSwitch'),
              contentPadding: EdgeInsets.zero,
              title: Text(l.pauseDiscounts),
              subtitle: Text(l.pauseHint),
              value: r.status == 'paused',
              activeThumbColor: T.orange,
              onChanged: (v) => ref.read(ownerServiceProvider).setPaused(rid, v),
            )),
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

  Future<String?> _ask(BuildContext context, String title, String hint, int max) async {
    final l = AppLocalizations.of(context)!;
    final c = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(title),
        content: TextField(key: const Key('askText'), controller: c, maxLength: max, maxLines: 3, decoration: InputDecoration(hintText: hint, border: const OutlineInputBorder())),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: Text(l.cancel)),
          TextButton(key: const Key('askSend'), onPressed: () => Navigator.pop(d, true), child: Text(l.submit)),
        ],
      ),
    );
    // Not disposed here: the dialog is still animating out. Without listeners it is garbage collected.
    final t = c.text.trim();
    return ok == true && t.isNotEmpty ? t : null;
  }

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
                  Row(children: [
                    for (var i = 0; i < r.stars; i++) const Icon(Icons.star_rounded, color: Colors.amber, size: 18),
                    const Spacer(),
                    IconButton(
                      key: Key('report_${r.id}'),
                      tooltip: l.reportReview,
                      icon: const Icon(Icons.flag_outlined, size: 20),
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        final t = await _ask(context, l.reportReview, l.reportReviewHint, 300);
                        if (t == null) return;
                        try {
                          await ref.read(ownerServiceProvider).reportReview(r.id, t);
                          messenger.showSnackBar(SnackBar(content: Text(l.reportReviewSent)));
                        } catch (e) {
                          if (context.mounted) messenger.showSnackBar(SnackBar(content: Text(errorText(context, e))));
                        }
                      },
                    ),
                  ]),
                  if (r.comment.isNotEmpty) Text(r.comment),
                  if (r.reply.isNotEmpty)
                    Padding(padding: const EdgeInsets.only(top: 8), child: Text('${l.yourReply}: ${r.reply}', key: Key('reply_${r.id}'), style: const TextStyle(color: T.mute)))
                  else
                    TextButton(
                      key: Key('replyBtn_${r.id}'),
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        final t = await _ask(context, l.replyReview, l.replyHint, 200);
                        if (t == null) return;
                        try {
                          await ref.read(ownerServiceProvider).replyToReview(r.id, t);
                        } catch (e) {
                          if (context.mounted) messenger.showSnackBar(SnackBar(content: Text(errorText(context, e))));
                        }
                      },
                      child: Text(l.replyReview),
                    ),
                ])),
            ]);
          },
        );
  }
}
