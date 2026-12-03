import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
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
        return Scaffold(
          body: CustomScrollView(slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 220,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(r.name(lang), style: const TextStyle(shadows: [Shadow(blurRadius: 6, color: Colors.black54)])),
                background: r.photo.isEmpty ? Container(color: T.orange.withOpacity(.2)) : Image.network(r.photo, fit: BoxFit.cover),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(delegate: SliverChildListDelegate([
                Row(children: [
                  Pill(l.discountPercent(r.percent), color: today ? T.green : T.orange),
                  const SizedBox(width: 8),
                  Pill(l.minPurchase(yen(r.minPurchase)), color: T.mute),
                  const SizedBox(width: 8),
                  const Icon(Icons.star_rounded, color: Colors.amber, size: 18),
                  Text(' ${r.ratingAvg.toStringAsFixed(1)} (${r.ratingCount})'),
                ]),
                const SizedBox(height: 12),
                AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.discountDays, style: const TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Row(children: [
                    for (var d = 0; d < 7; d++)
                      Expanded(
                        child: Container(
                          margin: const EdgeInsets.all(2),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: r.discountDays.contains(d) ? (d == jstNow().weekday % 7 ? T.green : T.orange) : T.bg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(child: Text(dayNames(l, [d]), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: r.discountDays.contains(d) ? Colors.white : T.mute))),
                        ),
                      ),
                  ]),
                ])),
                AppCard(child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.shopping_bag_outlined, color: T.orange),
                  const SizedBox(width: 12),
                  Expanded(child: Text(l.minPurchaseLong(yen(r.minPurchase)), style: const TextStyle(fontWeight: FontWeight.w600))),
                ])),
                AppCard(
                  onTap: () => launchUrl(Uri.parse('https://www.google.com/maps/search/?api=1&query=${r.lat},${r.lng}'), mode: LaunchMode.externalApplication),
                  child: Row(children: [
                    const Icon(Icons.place, color: T.orange),
                    const SizedBox(width: 12),
                    Expanded(child: Text(r.address)),
                    Text(l.openInMaps, style: const TextStyle(color: T.orange, fontWeight: FontWeight.w700)),
                  ]),
                ),
                AppCard(child: Row(children: [
                  const Icon(Icons.local_activity, color: T.orange),
                  const SizedBox(width: 12),
                  Text(l.yourStamps(my.clamp(0, K.stampsForCoupon)), style: const TextStyle(fontWeight: FontWeight.w700)),
                ])),
                if (coupon.isNotEmpty)
                  AppCard(
                    onTap: () => context.push('/coupon/${coupon.first.id}'),
                    child: Row(children: [
                      const Icon(Icons.confirmation_number, color: T.green),
                      const SizedBox(width: 12),
                      Expanded(child: Text('${coupon.first.percent}% · ${l.couponRules}', style: const TextStyle(fontSize: 12))),
                    ]),
                  ),
                if (dishes.isNotEmpty) ...[
                  Text(l.menu, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                  const SizedBox(height: 8),
                  AppCard(child: Column(children: [
                    for (final d in dishes)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(children: [Expanded(child: Text(d.name)), Text(yen(d.price), style: const TextStyle(fontWeight: FontWeight.w700))]),
                      ),
                  ])),
                ],
                const SizedBox(height: 12),
                if (!blocked) ElevatedButton(onPressed: () => context.push('/scan?rid=${r.id}'), child: Text(l.scanHere)),
                const SizedBox(height: 32),
              ])),
            ),
          ]),
        );
      },
    );
  }
}
