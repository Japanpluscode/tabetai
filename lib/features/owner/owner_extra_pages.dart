import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/owner_models.dart';
import '../../services/providers.dart';
import 'app_widgets.dart';
import 'owner_menu.dart';
import 'owner_upgrade.dart';

/// Free vs Premium (blueprint 7.8). Premium price and billing are not decided yet, so no purchase button.
/// Request to open a dashboard tab (0 overview, 1 menu, 2 discount, 3 transactions, 4 reviews).
final ownerTabRequestProvider = StateProvider<int?>((_) => null);

class PlanPage extends ConsumerWidget {
  final String rid;
  const PlanPage({super.key, required this.rid});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    final restaurant = ref.watch(restaurantProvider(rid)).valueOrNull;
    final plan = restaurant?.plan ?? 'free';
    final dishes = ref.watch(ownerDishesProvider(rid)).valueOrNull ?? const <OwnerDish>[];
    Widget check(String t) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            Container(width: 24, height: 24, decoration: const BoxDecoration(color: T.okL, shape: BoxShape.circle), child: const Icon(Icons.check_rounded, size: 15, color: T.ok)),
            const SizedBox(width: 12),
            Expanded(child: Text(t, style: const TextStyle(fontSize: 14.5))),
          ]),
        );
    Widget card(Widget c) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
          child: c,
        );
    Widget kv(String a, String b, {bool first = false}) => Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(border: first ? null : const Border(top: BorderSide(color: T.rLine))),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(a, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
            Text(b, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
          ]),
        );
    if (plan == 'premium') {
      final yearly = restaurant?.premiumPlan == 'yearly';
      final renews = restaurant?.premiumExpires;
      final started = renews == null ? null : (yearly ? DateTime(renews.year - 1, renews.month, renews.day) : DateTime(renews.year, renews.month - 1, renews.day));
      final products = ref.watch(restaurantProductsProvider).valueOrNull ?? const [];
      final pid = yearly ? K.restaurantYearlyProductId : K.restaurantMonthlyProductId;
      final price = products.where((p) => p.id == pid).firstOrNull?.price ?? (yearly ? '¥9,800' : '¥980');
      int count(String c) => dishes.where((d) => d.category == c).length;
      Widget tile(String emoji, String label, String c) => Expanded(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: T.bg, borderRadius: BorderRadius.circular(16)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('$emoji $label', style: const TextStyle(color: T.rMut, fontSize: 12.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('${count(c)}', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
              ]),
            ),
          );
      return OwnerPage(
        title: l.planPremium,
        child: ListView(key: const Key('premiumPage'), padding: const EdgeInsets.all(16), children: [
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(gradient: T.headerGradient, borderRadius: BorderRadius.circular(22)),
            child: Row(children: [
              Container(width: 52, height: 52, decoration: BoxDecoration(color: Colors.white.withValues(alpha: .22), borderRadius: BorderRadius.circular(16)), child: const Icon(Icons.star_border_rounded, color: Colors.white, size: 28)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.planPremium, style: const TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w900, height: 1.1)),
                  Text(yearly ? l.pmYearlyPlan : l.pmMonthlyPlan, style: const TextStyle(color: Colors.white, fontSize: 13)),
                ]),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: .25), borderRadius: BorderRadius.circular(14)),
                child: Text(l.planActive, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
              ),
            ]),
          ),
          card(Column(children: [
            if (started != null) kv(l.pmStarted, DateFormat.yMMMd(lang).format(started), first: true),
            if (renews != null) kv(yearly ? l.pmRenewsYearly : l.pmRenewsMonthly, DateFormat.yMMMd(lang).format(renews), first: started == null),
            kv(l.pmPrice, yearly ? l.pmPerYear(price) : l.pmPerMonth(price), first: started == null && renews == null),
          ])),
          card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(l.planYourMenu, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15))),
              Text(l.planPremiumNoLimit(dishes.length), key: const Key('premiumDishes'), style: const TextStyle(color: T.rMut, fontSize: 12.5)),
            ]),
            const SizedBox(height: 12),
            Row(children: [tile('🍜', l.menuMain, 'main'), const SizedBox(width: 10), tile('🥟', l.menuStarter, 'starter')]),
            const SizedBox(height: 10),
            Row(children: [tile('🍨', l.menuDessert, 'dessert'), const SizedBox(width: 10), tile('🥤', l.menuDrinks, 'drinks')]),
          ])),
          card(Column(children: [check(l.planBenefit2), check(l.planBenefit1), check(l.planBenefit3)])),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              key: const Key('manageMenu'),
              style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5)),
              onPressed: () {
                ref.read(ownerTabRequestProvider.notifier).state = 1;
                context.canPop() ? context.pop() : context.go('/owner');
              },
              child: Text(l.planManageMenu),
            ),
          ),
          TextButton(
            key: const Key('manageBilling'),
            onPressed: () => launchUrl(
              Uri.parse(Theme.of(context).platform == TargetPlatform.iOS ? 'https://apps.apple.com/account/subscriptions' : 'https://play.google.com/store/account/subscriptions'),
              mode: LaunchMode.externalApplication,
            ),
            child: Text(l.planManageBilling, style: const TextStyle(color: T.ink, fontWeight: FontWeight.w900, fontSize: 15)),
          ),
        ]),
      );
    }
    const limit = freeDishLimit;
    return OwnerPage(
      title: l.planTitle,
      child: ListView(padding: const EdgeInsets.all(16), children: [
        card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(l.planCurrentPlan, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15))),
            StatusPill(l.planFree, fg: T.rMut, bg: T.card2),
          ]),
          const SizedBox(height: 8),
          check(l.planBenefit1),
          check(l.planItemsIncluded(limit)),
          const SizedBox(height: 6),
          ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: (dishes.length / limit).clamp(0.0, 1.0), minHeight: 8, color: T.pink, backgroundColor: T.track)),
          const SizedBox(height: 8),
          Text(l.planItemsUsed(dishes.length, limit), style: const TextStyle(color: T.rMut, fontSize: 13)),
        ])),
        SizedBox(
          height: 52,
          child: ElevatedButton(
            key: const Key('planGetUnlimited'),
            style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5)),
            onPressed: () => showUpgradeSheet(context),
            child: Text(l.pmGetUnlimited),
          ),
        ),
      ]),
    );
  }
}
