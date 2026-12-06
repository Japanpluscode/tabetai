import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/errors.dart';
import '../../core/jst.dart';
import '../../core/labels.dart';
import '../../core/categories.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../services/notification_service.dart';
import '../../services/providers.dart';
import '../../models/models.dart';
import '../../models/owner_models.dart';
import '../auth/auth_pages.dart';
import 'app_widgets.dart';
import 'owner_discount.dart';
import 'owner_extra_pages.dart' show ownerTabRequestProvider;
import 'owner_menu.dart';
import 'owner_qr_page.dart';
import 'owner_tx.dart';
import 'register_restaurant_page.dart';

/// Restaurant side. Tabs: Overview, Menu, Discount, Transactions, Reviews. Drawer for the rest.
class OwnerDashboard extends ConsumerStatefulWidget {
  const OwnerDashboard({super.key});
  @override
  ConsumerState<OwnerDashboard> createState() => _OwnerDashboardState();
}

class _OwnerDashboardState extends ConsumerState<OwnerDashboard> {
  int _tab = 0;
  final _key = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final rid = ref.watch(ownerRestaurantIdProvider);
    ref.listen<int?>(ownerTabRequestProvider, (_, v) {
      if (v != null) {
        setState(() => _tab = v);
        ref.read(ownerTabRequestProvider.notifier).state = null;
      }
    });
    return rid.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, __) => Scaffold(appBar: AppBar(title: Text(l.ownerTitle)), body: EmptyState(icon: Icons.error_outline, text: l.errGeneric, action: l.retry, onAction: () => ref.invalidate(ownerRestaurantIdProvider))),
      data: (id) {
        if (id == null) return Scaffold(appBar: AppBar(title: Text(l.ownerTitle)), body: EmptyState(icon: Icons.store_outlined, text: l.ownerNoRestaurant, action: l.resumeApplication, onAction: () => context.push('/owner/register')));
        final r = ref.watch(restaurantProvider(id)).valueOrNull;
        final lang = ref.watch(localeProvider).languageCode;
        final name = r?.name(lang) ?? l.ownerTitle;
        final premium = r?.plan == 'premium';
        if (r != null && (r.status == 'pending' || r.status == 'rejected')) {
          return OwnerStatusPage(rejected: r.status == 'rejected', restaurant: r);
        }
        final flagged = (ref.watch(ownerVisitsProvider(id)).valueOrNull ?? const []).where((v) => v.flagged && v.counts).length;
        Widget tab(int i, IconData icon, String label, {int badge = 0}) => Expanded(
              child: InkWell(
                onTap: () => setState(() => _tab = i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Stack(clipBehavior: Clip.none, children: [
                      Icon(icon, size: 24, color: _tab == i ? T.pink : T.rMut),
                      if (badge > 0)
                        Positioned(
                          right: -10,
                          top: -4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(color: T.pink, borderRadius: BorderRadius.circular(9)),
                            child: Text('$badge', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
                          ),
                        ),
                    ]),
                    const SizedBox(height: 3),
                    Text(label, maxLines: 1, style: TextStyle(fontSize: 11, fontWeight: _tab == i ? FontWeight.w800 : FontWeight.w600, color: _tab == i ? T.pink : T.rMut)),
                  ]),
                ),
              ),
            );
        return Scaffold(
          key: _key,
          backgroundColor: T.bg,
          drawer: OwnerDrawer(rid: id, name: name, premium: premium, rootContext: context),
          body: SafeArea(
            bottom: false,
            child: Column(children: [
              Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                decoration: const BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: T.rLine))),
                child: Row(children: [
                  InkWell(
                    key: const Key('ownerMenu'),
                    onTap: () => _key.currentState?.openDrawer(),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(color: T.bg, borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.menu, color: T.ink),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Flexible(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17))),
                        if (r?.status == 'approved') const Padding(padding: EdgeInsets.only(left: 6), child: Icon(Icons.verified_user_outlined, size: 16, color: T.pink)),
                      ]),
                      Text(l.rdDashboard, style: const TextStyle(color: T.rMut, fontSize: 13)),
                    ]),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: T.card2, borderRadius: BorderRadius.circular(14)),
                    child: Text(premium ? l.rdPremium : l.rdFree, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: T.rMut)),
                  ),
                ]),
              ),
              Expanded(
                child: IndexedStack(index: _tab, children: [
                  OwnerOverview(rid: id, onReview: () => setState(() => _tab = 3)),
                  OwnerMenuTab(rid: id),
                  OwnerDiscountTab(rid: id),
                  OwnerTxTab(rid: id),
                  OwnerReviewsTab(rid: id),
                ]),
              ),
              Container(
                decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: T.rLine))),
                padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
                child: Row(children: [
                  tab(0, Icons.dashboard_outlined, l.ownerOverview),
                  tab(1, Icons.restaurant_menu, l.ownerMenu),
                  tab(2, Icons.percent_rounded, l.ownerDiscount),
                  tab(3, Icons.receipt_long_outlined, l.ownerTx, badge: flagged),
                  tab(4, Icons.star_border_rounded, l.ownerReviews),
                ]),
              ),
            ]),
          ),
        );
      },
    );
  }
}

class OwnerDrawer extends ConsumerWidget {
  final String rid, name;
  final bool premium;
  /// The page under the drawer: sheets open on it after the drawer closes.
  final BuildContext rootContext;
  const OwnerDrawer({super.key, required this.rid, required this.name, required this.premium, required this.rootContext});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    Widget row(IconData i, String t, String path, {Color? color}) => InkWell(
          onTap: () {
            Navigator.of(context).pop();
            context.push(path);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            child: Row(children: [
              Icon(i, size: 22, color: color ?? T.rMut),
              const SizedBox(width: 18),
              Expanded(child: Text(t, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15.5, color: color ?? T.ink))),
            ]),
          ),
        );
    Widget action(IconData i, String t, VoidCallback onTap, {Color? color, Key? k}) => InkWell(
          key: k,
          onTap: () {
            Navigator.of(context).pop();
            onTap();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            child: Row(children: [
              Icon(i, size: 22, color: color ?? T.rMut),
              const SizedBox(width: 18),
              Expanded(child: Text(t, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15.5, color: color ?? T.ink))),
            ]),
          ),
        );
    Widget line() => const Padding(padding: EdgeInsets.symmetric(horizontal: 24, vertical: 6), child: Divider(height: 1, color: T.rLine));
    final initials = name.characters.take(2).toString();
    return Drawer(
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 18),
            child: Row(children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(color: T.pink, borderRadius: BorderRadius.circular(14)),
                alignment: Alignment.center,
                child: Text(initials, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Flexible(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17))),
                    const Padding(padding: EdgeInsets.only(left: 6), child: Icon(Icons.verified_user_outlined, size: 16, color: T.pink)),
                  ]),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(color: T.card2, borderRadius: BorderRadius.circular(12)),
                    child: Text(premium ? l.rdPremium : l.rdFree, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: T.rMut)),
                  ),
                ]),
              ),
            ]),
          ),
          const Divider(height: 1, color: T.rLine),
          Expanded(
            child: ListView(padding: const EdgeInsets.only(top: 8), children: [
              row(Icons.storefront_outlined, l.rdProfile, '/owner/profile?rid=$rid'),
              action(Icons.qr_code_2_rounded, l.rdQr, () => showQrSheet(rootContext, rid), k: const Key('drawerQr')),
              row(Icons.credit_card_outlined, l.rdPlan, '/owner/plan?rid=$rid'),
              row(Icons.bar_chart_rounded, l.mrTitle2, '/owner/report?rid=$rid'),
              line(),
              row(Icons.settings_outlined, l.settings, '/owner/settings'),
              row(Icons.help_outline, l.rdHelp, '/owner/help'),
              row(Icons.mail_outline, l.rdContact, '/owner/contact'),
              line(),
              row(Icons.shield_outlined, l.privacyPolicy, '/owner/privacy'),
              row(Icons.description_outlined, l.terms, '/owner/terms'),
              line(),
              action(Icons.logout, l.rdLogout, () => showLogoutSheet(rootContext, ref), color: T.error, k: const Key('drawerLogout')),
            ]),
          ),
          Padding(padding: const EdgeInsets.all(20), child: Align(alignment: Alignment.centerLeft, child: Text(l.rdFooter, style: const TextStyle(fontSize: 12, color: T.rMut)))),
        ]),
      ),
    );
  }
}

class OwnerOverview extends ConsumerStatefulWidget {
  final String rid;
  final VoidCallback? onReview;
  const OwnerOverview({super.key, required this.rid, this.onReview});
  @override
  ConsumerState<OwnerOverview> createState() => _OwnerOverviewState();
}

class _OwnerOverviewState extends ConsumerState<OwnerOverview> {
  int _days = 7; // 1, 7, 30 or 0 = all time

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final rid = widget.rid;
    final visits = ref.watch(ownerVisitsProvider(rid));
    final r = ref.watch(restaurantProvider(rid)).valueOrNull;
    return visits.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => EmptyState(icon: Icons.error_outline, text: l.errGeneric, action: l.retry, onAction: () => ref.invalidate(ownerVisitsProvider(rid))),
      data: (list) {
        final now = jstNow();
        final since = _days == 0 ? DateTime(2000) : _days == 1 ? DateTime(now.year, now.month, now.day) : now.subtract(Duration(days: _days));
        final inRange = list.where((v) => v.counts && toJst(v.createdAt).isAfter(since)).toList();
        final before = _days == 1
            ? now.subtract(const Duration(days: 1))
            : now.subtract(Duration(days: (_days == 0 ? 1 : _days) * 2));
        final beforeEnd = _days == 1 ? DateTime(now.year, now.month, now.day) : since;
        final prevCount = list.where((v) => v.counts && toJst(v.createdAt).isAfter(_days == 1 ? DateTime(before.year, before.month, before.day) : before) && toJst(v.createdAt).isBefore(beforeEnd)).length;
        final trend = (prevCount == 0 || _days == 0) ? null : (((inRange.length - prevCount) / prevCount) * 100).round();
        final since30 = now.subtract(const Duration(days: 30));
        final last30 = list.where((v) => v.counts && toJst(v.createdAt).isAfter(since30)).toList();
        final todayStart = DateTime(now.year, now.month, now.day);
        final todays = list.where((v) => v.counts && !toJst(v.createdAt).isBefore(todayStart)).toList();
        final near = ref.watch(nearCouponProvider(rid)).valueOrNull ?? 0;
        final revenue = inRange.fold<int>(0, (a, v) => a + v.billTotal - v.discountAmount);
        final given = inRange.fold<int>(0, (a, v) => a + v.discountAmount);
        final avg = inRange.isEmpty ? 0 : (revenue / inRange.length).round();
        final flagged = list.where((v) => v.flagged && v.counts).length;
        final stampsGiven = last30.where((v) => v.stamped).length;
        final couponsIssued = last30.where((v) => v.createdCoupon).length;
        final couponsUsed = last30.where((v) => v.kind == 'coupon').length;
        final byDow = List<int>.filled(7, 0);
        for (final v in inRange) {
          byDow[toJst(v.createdAt).weekday % 7]++;
        }
        final maxN = byDow.fold<int>(1, (a, b) => b > a ? b : a);
        final banner = r == null ? '' : statusBanner(l, r);
        Widget kpi(String t, String v, String s, {Widget? extra}) => Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t, style: const TextStyle(fontSize: 13, color: T.rMut, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(v, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: -.5)),
                  if (extra != null) extra else Text(s, style: const TextStyle(fontSize: 12.5, color: T.rMut)),
                ]),
              ),
            );
        Widget seg(String label, int d) => Expanded(
              child: InkWell(
                onTap: () => setState(() => _days = d),
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(color: _days == d ? T.pink : Colors.transparent, borderRadius: BorderRadius.circular(18)),
                  alignment: Alignment.center,
                  child: Text(label, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: _days == d ? Colors.white : T.rMut)),
                ),
              ),
            );
        return ListView(padding: const EdgeInsets.all(16), children: [
          if (banner.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
              child: Row(children: [const Icon(Icons.info_outline, color: T.pink), const SizedBox(width: 8), Expanded(child: Text(banner, key: const Key('statusBanner')))]),
            ),
          if (flagged > 0)
            InkWell(
              onTap: widget.onReview,
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: T.pink, borderRadius: BorderRadius.circular(18)),
                child: Row(children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(10)),
                    alignment: Alignment.center,
                    child: Text('$flagged', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(l.rdAttention(flagged), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                      Text(l.rdAttentionSub, style: const TextStyle(color: Colors.white, fontSize: 12.5)),
                    ]),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.white),
                ]),
              ),
            ),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
            child: Row(children: [seg(l.rdToday, 1), seg(l.rd7, 7), seg(l.rd30, 30), seg(l.rdAll, 0)]),
          ),
          const SizedBox(height: 12),
          Row(children: [
            kpi(l.rdCustomers, '${inRange.length}', '',
                extra: trend == null
                    ? const SizedBox(height: 16)
                    : Row(children: [
                        Icon(trend >= 0 ? Icons.arrow_drop_up_rounded : Icons.arrow_drop_down_rounded, size: 22, color: trend >= 0 ? T.ok : T.error),
                        Text('${trend >= 0 ? '+' : ''}$trend%', key: const Key('trend'), style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: trend >= 0 ? T.ok : T.error)),
                        Flexible(child: Text(' ${l.ovVsBefore}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, color: T.rMut))),
                      ])),
            const SizedBox(width: 12), kpi(l.rdRevenue, yen(revenue), l.rdAfterDisc)]),
          const SizedBox(height: 12),
          Row(children: [kpi(l.rdDiscGiven, yen(given), l.rdCostOffer), const SizedBox(width: 12), kpi(l.rdAvgBill, yen(avg), l.rdPerCustomer)]),
          _AudienceCard(visits: inRange),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(l.rdVisitsPerDay, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
                Text(l.rdVisitsN(inRange.length), style: const TextStyle(color: T.rMut, fontSize: 13)),
              ]),
              const SizedBox(height: 14),
              if (inRange.isEmpty)
                Padding(padding: const EdgeInsets.symmetric(vertical: 24), child: Center(child: Text(l.noRestaurants.isEmpty ? '' : '–', style: const TextStyle(color: T.rMut))))
              else
              SizedBox(
                height: 130,
                child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  for (final d in [1, 2, 3, 4, 5, 6, 0].where((d) => byDow[d] > 0))
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                          Text('${byDow[d]}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 3),
                          Container(
                            height: 8 + 80 * byDow[d] / maxN,
                            decoration: BoxDecoration(
                              color: (r?.discountDays.contains(d) ?? false) ? T.pink : T.pinkM,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(dayNames(l, [d]), style: const TextStyle(fontSize: 11, color: T.rMut)),
                        ]),
                      ),
                    ),
                ]),
              ),
              const SizedBox(height: 8),
              Row(children: [
                Container(width: 10, height: 10, decoration: BoxDecoration(color: T.pink, borderRadius: BorderRadius.circular(3))),
                const SizedBox(width: 6),
                Text(l.rdDiscDay, style: const TextStyle(fontSize: 12, color: T.rMut)),
                const SizedBox(width: 16),
                Container(width: 10, height: 10, decoration: BoxDecoration(color: T.pinkM, borderRadius: BorderRadius.circular(3))),
                const SizedBox(width: 6),
                Text(l.rdOtherDay, style: const TextStyle(fontSize: 12, color: T.rMut)),
              ]),
            ]),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
            child: Column(children: [
              Row(children: [
                Expanded(child: Text(l.ovStamps, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
                Text(l.ovLast30, style: const TextStyle(color: T.rMut, fontSize: 13)),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                for (final (v, t) in [('$stampsGiven', l.ovStampsGiven), ('$couponsIssued', l.ovCouponsIssued), ('$couponsUsed', l.ovCouponsUsed)])
                  Expanded(child: Column(children: [Text(v, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 24)), Text(t, style: const TextStyle(fontSize: 12.5, color: T.rMut))])),
              ]),
              if (near > 0)
                Container(
                  key: const Key('nearCoupon'),
                  margin: const EdgeInsets.only(top: 14),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: T.pinkL, borderRadius: BorderRadius.circular(14)),
                  child: Row(children: [
                    const Icon(Icons.bolt_rounded, size: 16, color: T.pink),
                    const SizedBox(width: 10),
                    Expanded(child: Text(l.ovNear('$near'), style: const TextStyle(color: T.pink, fontSize: 13.5, height: 1.35))),
                  ]),
                ),
            ]),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
            child: Column(children: [
              Row(children: [
                Expanded(child: Text(l.ovTodayVisits, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
                Text(l.ovSoFar('${todays.length}'), style: const TextStyle(color: T.rMut, fontSize: 13)),
              ]),
              const SizedBox(height: 4),
              for (var i = 0; i < todays.length; i++)
                InkWell(
                  key: Key('todayVisit_${todays[i].id}'),
                  onTap: () => context.push('/owner/tx?rid=$rid&id=${todays[i].id}'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(border: i == 0 ? null : const Border(top: BorderSide(color: T.rLine))),
                    child: Row(children: [
                      InitialDot(who(todays[i])),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Flexible(child: Text(who(todays[i]), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5))),
                            if (todays[i].kind == 'coupon') ...[const SizedBox(width: 8), StatusPill(l.ovCoupon, fg: T.pink, bg: T.pinkL)],
                            if (todays[i].flagged) ...[const SizedBox(width: 8), StatusPill(l.ovCheck, fg: T.warn, bg: T.warnL)],
                          ]),
                          Text('${hm(todays[i].createdAt)} · ${l.ovBill(yen(todays[i].billTotal))}', style: const TextStyle(color: T.rMut, fontSize: 12.5)),
                        ]),
                      ),
                      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Text(yen(todays[i].billTotal - todays[i].discountAmount), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5)),
                        Text('−${yen(todays[i].discountAmount)}', style: const TextStyle(color: T.ok, fontWeight: FontWeight.w800, fontSize: 12.5)),
                      ]),
                    ]),
                  ),
                ),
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

  /// Reply or report: a title, a hint and a text box in a bottom sheet. Returns the trimmed text, or null.
  Future<String?> _ask(BuildContext context, {required String title, required String sub, required String button, required int max}) async {
    final c = TextEditingController();
    final text = await showOwnerSheet<String>(
      context,
      (sc) => StatefulBuilder(
        builder: (sc, set) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SheetTitle(title, sub: sub),
          TextField(
            key: const Key('askText'),
            controller: c,
            maxLength: max,
            maxLines: 4,
            onChanged: (_) => set(() {}),
            decoration: InputDecoration(counterText: '', filled: true, fillColor: Colors.white, contentPadding: const EdgeInsets.all(14), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: kFieldBorder)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: T.pink))),
          ),
          const SizedBox(height: 12),
          SheetButtons(
            secondary: AppLocalizations.of(sc)!.cancel,
            secondaryKey: const Key('askCancel'),
            onSecondary: () => Navigator.pop(sc),
            primary: button,
            primaryKey: const Key('askSend'),
            onPrimary: c.text.trim().isEmpty ? null : () => Navigator.pop(sc, c.text.trim()),
          ),
        ]),
      ),
    );
    return text == null || text.isEmpty ? null : text;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final r = ref.watch(restaurantProvider(rid)).valueOrNull;
    return ref.watch(ownerReviewsProvider(rid)).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => EmptyState(icon: Icons.error_outline, text: l.errGeneric, action: l.retry, onAction: () => ref.invalidate(ownerReviewsProvider(rid))),
          data: (list) {
            final shown = list.where((x) => !x.hidden).toList();
            final count = r != null && r.ratingCount > 0 ? r.ratingCount : shown.length;
            final avg = r != null && r.ratingCount > 0 ? r.ratingAvg : (shown.isEmpty ? 0.0 : shown.fold<int>(0, (a, x) => a + x.stars) / shown.length);
            final now = DateTime.now();
            Widget bar(String tag) {
              final n = r?.tagCounts[tag] ?? 0;
              final pct = count == 0 ? 0 : (n * 100 / count).round().clamp(0, 100);
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(children: [
                  SizedBox(width: 108, child: Text(ratingTagLabel(l, tag), style: const TextStyle(color: T.rMut, fontSize: 13.5))),
                  Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(5), child: LinearProgressIndicator(value: pct / 100, minHeight: 8, color: T.pink, backgroundColor: T.bg))),
                  SizedBox(width: 44, child: Text('$pct%', textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5))),
                ]),
              );
            }

            Widget action(String label, VoidCallback onTap, {bool pink = false, Key? k}) => InkWell(
                  key: k,
                  onTap: onTap,
                  child: Padding(padding: const EdgeInsets.only(right: 16, top: 6, bottom: 4), child: Text(label, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5, color: pink ? T.pink : T.rMut))),
                );
            return ListView(padding: const EdgeInsets.all(16), children: [
              const SizedBox(height: 4),
              Text(l.ownerReviews, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: -.5)),
              const SizedBox(height: 4),
              Text(l.rvSub, style: const TextStyle(color: T.rMut, fontSize: 13.5)),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
                child: Column(children: [
                  Row(children: [
                    Text(avg.toStringAsFixed(1), key: const Key('ratingAvg'), style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900, height: 1, letterSpacing: -1.5)),
                    const SizedBox(width: 16),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [for (var i = 1; i <= 5; i++) Icon(Icons.star_rounded, size: 17, color: i <= avg.round() ? T.gold : T.track)]),
                      const SizedBox(height: 2),
                      Text(l.rvVerifiedRatings('$count'), style: const TextStyle(color: T.rMut, fontSize: 13)),
                    ]),
                  ]),
                  const SizedBox(height: 12),
                  for (final tag in const ['great_food', 'good_value', 'fast_service', 'friendly_staff']) bar(tag),
                ]),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.rvRecent, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                  const SizedBox(height: 10),
                  if (shown.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 16), child: Text(l.noItems, style: const TextStyle(color: T.rMut))),
                  for (var i = 0; i < shown.length; i++)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: const BoxDecoration(border: Border(top: BorderSide(color: T.rLine))),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Text(shown[i].who.isEmpty ? '·' : shown[i].who, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5)),
                          const SizedBox(width: 8),
                          StatusPill(l.rvVerified, fg: T.ok, bg: T.okL),
                          const Spacer(),
                          if (shown[i].createdAt != null) Text(timeAgo(l, shown[i].createdAt!, now), style: const TextStyle(color: T.rMut, fontSize: 13)),
                        ]),
                        const SizedBox(height: 6),
                        Row(children: [for (var s = 1; s <= 5; s++) Icon(Icons.star_rounded, size: 17, color: s <= shown[i].stars ? T.gold : T.track)]),
                        if (shown[i].comment.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(shown[i].comment, style: const TextStyle(fontSize: 14.5, height: 1.35))),
                        if (shown[i].reply.isNotEmpty)
                          Container(
                            key: Key('reply_${shown[i].id}'),
                            width: double.infinity,
                            margin: const EdgeInsets.only(top: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: T.bg, borderRadius: BorderRadius.circular(14)),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(l.rvYourReply, style: const TextStyle(color: T.rMut, fontWeight: FontWeight.w900, fontSize: 12.5)),
                              const SizedBox(height: 2),
                              Text(shown[i].reply, style: const TextStyle(fontSize: 14)),
                            ]),
                          ),
                        Row(children: [
                          if (shown[i].reply.isEmpty)
                            action(l.rvReply, () async {
                              final messenger = ScaffoldMessenger.of(context);
                              final t = await _ask(context, title: l.rvReplyTo(shown[i].who.isEmpty ? '' : shown[i].who), sub: l.rvReplySub, button: l.rvSendReply, max: 200);
                              if (t == null) return;
                              try {
                                await ref.read(ownerServiceProvider).replyToReview(shown[i].id, t);
                              } catch (e) {
                                if (context.mounted) messenger.showSnackBar(SnackBar(content: Text(errorText(context, e))));
                              }
                            }, pink: true, k: Key('replyBtn_${shown[i].id}')),
                          action(l.rvReport, () async {
                            final messenger = ScaffoldMessenger.of(context);
                            final t = await _ask(context, title: l.reportReview, sub: l.reportReviewHint, button: l.submit, max: 300);
                            if (t == null) return;
                            try {
                              await ref.read(ownerServiceProvider).reportReview(shown[i].id, t);
                              messenger.showSnackBar(SnackBar(content: Text(l.reportReviewSent)));
                            } catch (e) {
                              if (context.mounted) messenger.showSnackBar(SnackBar(content: Text(errorText(context, e))));
                            }
                          }, k: Key('report_${shown[i].id}')),
                        ]),
                      ]),
                    ),
                ]),
              ),
              const SizedBox(height: 8),
            ]);
          },
        );
  }
}

/// Application status: shown instead of the dashboard until the restaurant is approved.
class OwnerStatusPage extends ConsumerWidget {
  final bool rejected;
  final Restaurant? restaurant;
  const OwnerStatusPage({super.key, required this.rejected, this.restaurant});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final r = restaurant;
    final lang = ref.watch(localeProvider).languageCode;
    final ref6 = r == null ? '' : 'TB-APP-${(r.id.codeUnits.fold<int>(0, (a, c) => (a * 31 + c) % 100000)).toString().padLeft(5, '0')}';
    final sent = r?.createdAt == null ? '' : DateFormat.yMMMd(lang).format(r!.createdAt!);
    final steps = <(String, String)>[
      (l.stsSent, sent),
      (l.stsReview, l.stsReviewSub),
      (l.stsApproved, l.stsApprovedSub),
      (l.stsLive, l.stsLiveSub),
    ];
    const done = 1;
    final days = (r?.dayPercents.keys.toList() ?? <int>[])..sort((a, b) => (a == 0 ? 7 : a).compareTo(b == 0 ? 7 : b));
    Widget card(Widget c) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
          child: c,
        );
    return Scaffold(
      backgroundColor: T.bg,
      body: SafeArea(
        child: Column(children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
            decoration: const BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: T.rLine))),
            child: Text(l.stsTitle, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
          ),
          Expanded(
            child: ListView(padding: const EdgeInsets.all(16), children: [
              const SizedBox(height: 14),
              Center(child: Container(width: 68, height: 68, decoration: BoxDecoration(color: rejected ? T.pinkL : T.okL, shape: BoxShape.circle), child: Icon(rejected ? Icons.edit_note_rounded : Icons.check_rounded, size: 32, color: rejected ? T.pink : T.ok))),
              const SizedBox(height: 14),
              Text(rejected ? l.stNeedsChanges : l.stsReceived, textAlign: TextAlign.center, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900, letterSpacing: -.6)),
              const SizedBox(height: 6),
              Text(rejected ? l.statusRejected : l.stsThanks, key: const Key('statusBanner'), textAlign: TextAlign.center, style: const TextStyle(color: T.rMut, fontSize: 13.5)),
              const SizedBox(height: 18),
              if (ref6.isNotEmpty)
                card(Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l.stsRef, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5)),
                    Text(l.stsKeep, style: const TextStyle(color: T.rMut, fontSize: 12.5)),
                  ])),
                  Text(ref6, key: const Key('appRef'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5)),
                ])),
              card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.stsNext, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5)),
                const SizedBox(height: 10),
                for (var i = 0; i < steps.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(color: i < done ? T.ok : Colors.transparent, shape: BoxShape.circle, border: i < done ? null : Border.all(color: T.dotOff, width: 1.5)),
                        child: i < done ? const Icon(Icons.check, size: 15, color: Colors.white) : null,
                      ),
                      const SizedBox(width: 14),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(steps[i].$1, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5)),
                        if (steps[i].$2.isNotEmpty) Text(steps[i].$2, style: const TextStyle(color: T.rMut, fontSize: 12.5, height: 1.35)),
                      ])),
                    ]),
                  ),
              ])),
              card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.stsOwnership, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5)),
                const SizedBox(height: 12),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(width: 48, height: 48, decoration: BoxDecoration(color: T.card2, borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.verified_user_outlined, color: T.rMut)),
                  const SizedBox(width: 14),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l.stsVerified, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5)),
                    Text(l.stsVerifiedSub, style: const TextStyle(color: T.rMut, fontSize: 12.5, height: 1.35)),
                  ])),
                ]),
              ])),
              if (r != null) ...[
                Padding(padding: const EdgeInsets.fromLTRB(4, 6, 0, 10), child: Text(l.stsPreview, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5))),
                PagePreview(
                  name: r.name(lang),
                  cuisine: r.cuisines.isEmpty ? r.category : [for (final c in r.cuisines) cuisineLabel(context, c)].join(', '),
                  price: r.priceRange,
                  chips: [for (final d in days) (r.dayPercents[d]!, dayNames(l, [d]))],
                  address: r.address,
                  heroUrl: r.photos.isNotEmpty ? r.photos.first : null,
                ),
              ],
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () async {
                  await NotificationService.removeToken();
                  await ref.read(authServiceProvider).signOut();
                },
                child: Text(l.rdLogout),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// "Log out?" bottom sheet.
Future<void> showLogoutSheet(BuildContext context, WidgetRef ref) {
  final l = AppLocalizations.of(context)!;
  return showOwnerSheet<void>(
    context,
    (c) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SheetTitle(l.rdLogoutQ, sub: l.rdLogoutSub),
      SheetButtons(
        secondary: l.cancel,
        secondaryKey: const Key('logoutCancel'),
        onSecondary: () => Navigator.pop(c),
        primary: l.rdLogout,
        primaryKey: const Key('logoutConfirm'),
        onPrimary: () async {
          Navigator.pop(c);
          await NotificationService.removeToken();
          await ref.read(authServiceProvider).signOut();
        },
      ),
    ]),
  );
}

/// "Who comes to your restaurant": anonymous gender and age totals from customers who chose to share them.
class _AudienceCard extends StatelessWidget {
  final List<OwnerVisit> visits;
  const _AudienceCard({required this.visits});
  @override
  Widget build(BuildContext context) {
    final ja = Localizations.localeOf(context).languageCode == 'ja';
    String tr(String en, String jp) => ja ? jp : en;
    final withAge = visits.where((v) => v.ageRange.isNotEmpty).toList();
    final withGender = visits.where((v) => v.gender.isNotEmpty).toList();
    if (withAge.isEmpty && withGender.isEmpty) return const SizedBox.shrink();
    final ages = [('u20', tr('Under 20', '20歳未満')), ('20s', tr('20s', '20代')), ('30s', tr('30s', '30代')), ('40s', tr('40s', '40代')), ('50s', tr('50s', '50代')), ('60p', tr('60+', '60歳以上'))];
    final genders = [('f', tr('Women', '女性')), ('m', tr('Men', '男性')), ('o', tr('Other', 'その他'))];
    int count(List<OwnerVisit> l, bool Function(OwnerVisit) f) => l.where(f).length;
    final topAge = withAge.isEmpty ? null : ages.reduce((a, b) => count(withAge, (v) => v.ageRange == a.$1) >= count(withAge, (v) => v.ageRange == b.$1) ? a : b);
    final topGender = withGender.isEmpty ? null : genders.reduce((a, b) => count(withGender, (v) => v.gender == a.$1) >= count(withGender, (v) => v.gender == b.$1) ? a : b);
    Widget bar(String label, int n, int total) {
      final pct = total == 0 ? 0.0 : n / total;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          SizedBox(width: 70, child: Text(label, style: const TextStyle(fontSize: 12.5, color: T.rMut))),
          Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(6), child: LinearProgressIndicator(value: pct, minHeight: 10, color: T.pink, backgroundColor: T.pinkL))),
          SizedBox(width: 44, child: Text('${(pct * 100).round()}%', textAlign: TextAlign.right, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800))),
        ]),
      );
    }
    return Container(
      key: const Key('audienceCard'),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(tr('Who comes to you', 'お客様の層'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 4),
        Text(
          [
            if (topAge != null) tr('Mostly ${topAge.$2}', '${topAge.$2}が中心'),
            if (topGender != null) tr('mainly ${topGender.$2.toLowerCase()}', '${topGender.$2}が多い'),
          ].join(ja ? '・' : ', '),
          key: const Key('audienceSummary'),
          style: const TextStyle(fontSize: 13, color: T.pink, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        for (final a in ages) if (withAge.isNotEmpty) bar(a.$2, count(withAge, (v) => v.ageRange == a.$1), withAge.length),
        if (withGender.isNotEmpty) const SizedBox(height: 8),
        for (final g in genders) if (withGender.isNotEmpty) bar(g.$2, count(withGender, (v) => v.gender == g.$1), withGender.length),
        const SizedBox(height: 6),
        Text(tr('Anonymous. Based on customers who chose to share.', '匿名の集計です。共有を選んだお客様のみ。'), style: const TextStyle(fontSize: 11, color: T.rMut)),
      ]),
    );
  }
}
