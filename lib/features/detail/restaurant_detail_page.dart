import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants.dart';
import '../../core/errors.dart';
import '../../core/icons.dart';
import '../../core/theme.dart';
import '../stamps/stamps_page.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../services/local_prefs.dart';
import '../../services/providers.dart';
import '../restaurants/restaurant_card.dart';

/// Opening this page counts as one "view" for the paywall (blueprint P1).
class RestaurantDetailPage extends ConsumerStatefulWidget {
  final String id;
  const RestaurantDetailPage({super.key, required this.id});
  @override
  ConsumerState<RestaurantDetailPage> createState() => _RestaurantDetailPageState();
}

class _RestaurantDetailPageState extends ConsumerState<RestaurantDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _countView());
  }

  Future<void> _countView() async {
    final user = ref.read(userProvider).valueOrNull;
    if (user?.subscribed == true) return;
    final needs = await ref.read(paywallServiceProvider).registerView(widget.id);
    if (needs && mounted) ref.read(wallVisibleProvider.notifier).state = true;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final lang = ref.watch(localeProvider).languageCode;
    final rAsync = ref.watch(restaurantProvider(widget.id));
    final dishes = ref.watch(dishesProvider(widget.id)).valueOrNull ?? const <Dish>[];
    final stamps = ref.watch(stampsProvider).valueOrNull ?? const <StampCard>[];
    final coupons = ref.watch(couponsProvider).valueOrNull ?? const <Coupon>[];
    return rAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(appBar: AppBar(), body: ErrorRetry(message: loadErrorText(context, e), retry: l.retry, onRetry: () => ref.invalidate(restaurantProvider(widget.id)))),
      data: (r) {
        final today = r.isDiscountDay(jstNow());
        final my = stamps.where((s) => s.rid == r.id).fold<int>(0, (a, s) => a + s.count);
        final coupon = coupons.where((c) => c.rid == r.id && c.isAvailable).toList();
        final blocked = r.status != 'approved';
        final nowDow = jstNow().weekday % 7;
        int? nextDay;
        for (var i = 1; i <= 7; i++) {
          if (r.discountDays.contains((nowDow + i) % 7)) {
            nextDay = (nowDow + i) % 7;
            break;
          }
        }
        return Scaffold(
          backgroundColor: T.bg,
          body: ListView(padding: EdgeInsets.zero, children: [
            SizedBox(
              height: 200,
              child: Stack(fit: StackFit.expand, children: [
                r.photo.isEmpty
                    ? Container(color: T.pinkDim)
                    : Image.network(r.photo, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: T.pinkDim)),
                Container(
                    decoration: const BoxDecoration(
                        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x66000000), Color(0x00000000), Color(0x66000000)]))),
                Positioned(
                  left: 16,
                  top: MediaQuery.of(context).padding.top + 8,
                  child: InkWell(
                    onTap: () => context.canPop() ? context.pop() : context.go('/home'),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(color: Colors.black.withValues(alpha: .35), borderRadius: BorderRadius.circular(12)),
                      alignment: Alignment.center,
                      child: const Icn(Ic.back, color: Colors.white, size: 20, stroke: 2),
                    ),
                  ),
                ),
                Positioned(
                  right: 16,
                  top: MediaQuery.of(context).padding.top + 8,
                  child: Consumer(builder: (context, ref, _) {
                    final fav = ref.watch(favouritesProvider).contains(r.id);
                    return InkWell(
                      onTap: () => ref.read(favouritesProvider.notifier).toggle(r.id),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(color: Colors.black.withValues(alpha: .35), borderRadius: BorderRadius.circular(12)),
                        alignment: Alignment.center,
                        child: Icon(fav ? Icons.favorite : Icons.favorite_border, color: fav ? T.pink : Colors.white, size: 22),
                      ),
                    );
                  }),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(r.nameJa, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: -.5)),
                    const SizedBox(height: 2),
                    Text([if (r.nameEn.isNotEmpty) r.nameEn, if (r.category.isNotEmpty) r.category].join(' · '),
                        style: const TextStyle(fontSize: 14, color: T.muted)),
                  ]),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: T.card2, borderRadius: BorderRadius.circular(14), border: Border.all(color: T.border)),
                  child: Text('${r.percent}% ${l.rstOff}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: T.muted)),
                ),
              ]),
            ),
            Container(
              margin: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(l.detDiscountDays, style: const TextStyle(fontSize: 11, color: T.muted, fontWeight: FontWeight.w800, letterSpacing: .8))),
                  if (today)
                    Text(l.detTodayBanner, style: const TextStyle(fontSize: 12, color: T.green, fontWeight: FontWeight.w800))
                  else if (nextDay != null)
                    Text(l.detNext(dayNames(l, [nextDay])), style: const TextStyle(fontSize: 12, color: T.muted)),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                    child: Wrap(spacing: 8, runSpacing: 6, children: [
                      for (final d in r.discountDays)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                              color: d == nowDow ? T.pink : T.pinkL, borderRadius: BorderRadius.circular(12), border: Border.all(color: T.border)),
                          child: Text(dayNames(l, [d]), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: d == nowDow ? Colors.white : T.ink)),
                        ),
                    ]),
                  ),
                  InkWell(
                    onTap: () => launchUrl(Uri.parse('https://www.google.com/maps/search/?api=1&query=${r.lat},${r.lng}'), mode: LaunchMode.externalApplication),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(color: T.pinkL, borderRadius: BorderRadius.circular(12), border: Border.all(color: T.pinkM)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icn(Ic.pin, size: 14, color: T.pink),
                        const SizedBox(width: 6),
                        Text(l.detGoThere, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: T.pink)),
                      ]),
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  const Icon(Icons.shopping_bag_outlined, size: 16, color: T.pink),
                  const SizedBox(width: 8),
                  Expanded(child: Text(l.minPurchaseLong(yen(r.minPurchase)), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
                ]),
                if (r.address.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(children: [
                    const Icon(Icons.place_outlined, size: 16, color: T.pink),
                    const SizedBox(width: 8),
                    Expanded(child: Text(r.address, style: const TextStyle(fontSize: 12, color: T.muted))),
                  ]),
                ],
              ]),
            ),
            Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(r.name(lang), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
                  Text('${my.clamp(0, K.stampsForCoupon)}/${K.stampsForCoupon}', style: const TextStyle(color: T.muted, fontWeight: FontWeight.w700)),
                ]),
                const SizedBox(height: 12),
                StampSlots(my.clamp(0, K.stampsForCoupon)),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(value: my.clamp(0, K.stampsForCoupon) / K.stampsForCoupon, minHeight: 4, color: T.pink, backgroundColor: T.track),
                ),
                const SizedBox(height: 6),
                Text(my >= K.stampsForCoupon ? l.stampsUnlocked : l.stampsMoreVisit(K.stampsForCoupon - my),
                    style: const TextStyle(fontSize: 11, color: T.muted)),
                if (coupon.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  InkWell(
                    onTap: () => context.push('/coupon/${coupon.first.id}'),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(gradient: const LinearGradient(colors: [T.pink, T.pinkLight]), borderRadius: BorderRadius.circular(14)),
                      child: Text('${coupon.first.percent}% · ${l.couponRules}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
              child: Row(children: [
                Expanded(child: Text(l.detRatings, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: const Color(0xFFE4F6EC), borderRadius: BorderRadius.circular(12)),
                  child: Text('✓ ${l.detVerified}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: T.green)),
                ),
              ]),
            ),
            Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
              child: Row(children: [
                Column(children: [
                  Text(r.ratingCount == 0 ? '–' : r.ratingAvg.toStringAsFixed(1), style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w900, height: 1)),
                  const SizedBox(height: 6),
                  Row(children: [for (var i = 1; i <= 5; i++) Icon(Icons.star_rounded, size: 16, color: i <= r.ratingAvg.round() ? T.gold : T.track)]),
                  const SizedBox(height: 4),
                  Text(l.detRatingsCount(r.ratingCount), style: const TextStyle(fontSize: 11, color: T.muted)),
                ]),
              ]),
            ),
            if (dishes.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                child: Text(l.menu, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
              ),
              for (final d in dishes)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: T.border))),
                  child: Row(children: [
                    Expanded(child: Text(d.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15))),
                    Text(yen(d.price), style: const TextStyle(fontWeight: FontWeight.w800, color: T.pink)),
                  ]),
                ),
            ],
            if (!blocked)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                child: ElevatedButton(onPressed: () => context.push('/scan?rid=${r.id}'), child: Text(l.scanHere)),
              ),
          ]),
        );
      },
    );
  }
}
