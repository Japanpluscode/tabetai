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

/// Staff & access (blueprint 7.9). The owner invites by email: manager or view-only staff, max 5.
class StaffPage extends ConsumerWidget {
  final String rid;
  const StaffPage({super.key, required this.rid});

  Future<void> _invite(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context)!;
    final email = TextEditingController();
    final messenger = ScaffoldMessenger.of(context);
    final res = await showOwnerSheet<(String, String)>(
      context,
      (sc) => StatefulBuilder(
        builder: (sc, set) {
          return _InviteBody(email: email, onSend: (role) => Navigator.pop(sc, (email.text.trim(), role)), set: set);
        },
      ),
    );
    if (res == null || res.$1.isEmpty) return;
    try {
      final status = await ref.read(ownerServiceProvider).inviteStaff(rid, res.$1, res.$2);
      messenger.showSnackBar(SnackBar(content: Text(status == 'added' ? l.staffAdded : l.staffInvited)));
    } catch (e) {
      if (context.mounted) messenger.showSnackBar(SnackBar(content: Text(errorText(context, e))));
    }
  }

  Future<void> _remove(BuildContext context, WidgetRef ref, OwnerStaff s) {
    final l = AppLocalizations.of(context)!;
    final name = s.name.isEmpty ? l.stInvitedName : s.name;
    return showOwnerSheet<void>(
      context,
      (sc) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SheetTitle(l.stRemoveQ(name), sub: l.stRemoveSub),
        SheetButtons(
          secondary: l.cancel,
          onSecondary: () => Navigator.pop(sc),
          primary: l.staffRemove,
          primaryKey: Key('remove_${s.uid}'),
          danger: true,
          onPrimary: () {
            Navigator.pop(sc);
            ref.read(ownerServiceProvider).removeStaff(rid, s.uid);
          },
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final staff = ref.watch(ownerStaffProvider(rid)).valueOrNull ?? const <OwnerStaff>[];
    Widget person(String name, String role, {VoidCallback? onTap, Key? k, bool first = false}) => InkWell(
          key: k,
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 13),
            decoration: BoxDecoration(border: first ? null : const Border(top: BorderSide(color: T.rLine))),
            child: Row(children: [
              InitialDot(name),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5)),
                Text(role, style: const TextStyle(color: T.rMut, fontSize: 13)),
              ])),
            ]),
          ),
        );
    return OwnerPage(
      title: l.staffTitle,
      child: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: T.pinkL, borderRadius: BorderRadius.circular(18)),
          child: Text.rich(boldSpans(l.stInfo, T.pink, T.pink), style: const TextStyle(fontSize: 13.5, height: 1.4)),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
          child: Column(children: [
            person(l.stYou, l.stOwner, first: true),
            for (final s in staff) person(s.name.isEmpty ? l.stInvitedName : s.name, s.role == 'manager' ? l.roleManager : l.roleStaff, k: Key('staff_${s.uid}'), onTap: () => _remove(context, ref, s)),
          ]),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 54,
          child: ElevatedButton.icon(
            key: const Key('inviteStaff'),
            style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)), textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
            onPressed: () => _invite(context, ref),
            icon: const Icon(Icons.add_rounded),
            label: Text(l.inviteStaff),
          ),
        ),
      ]),
    );
  }
}

class _InviteBody extends StatefulWidget {
  final TextEditingController email;
  final void Function(String role) onSend;
  final void Function(VoidCallback) set;
  const _InviteBody({required this.email, required this.onSend, required this.set});
  @override
  State<_InviteBody> createState() => _InviteBodyState();
}

class _InviteBodyState extends State<_InviteBody> {
  String _role = 'staff';
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    Widget role(String v, String label) => Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: v == 'manager' ? 8 : 0),
            child: InkWell(
              key: Key(v == 'manager' ? 'roleManager' : 'roleStaff'),
              borderRadius: BorderRadius.circular(16),
              onTap: () => setState(() => _role = v),
              child: Container(
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: _role == v ? T.pink : T.bg, borderRadius: BorderRadius.circular(16)),
                child: Text(label, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: _role == v ? Colors.white : T.rMut)),
              ),
            ),
          ),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SheetTitle(l.stInviteTitle),
      AField(fieldKey: const Key('staffEmail'), label: l.stEmail, hint: l.stEmailHint, controller: widget.email, keyboardType: TextInputType.emailAddress),
      Padding(padding: const EdgeInsets.only(bottom: 7), child: Text(l.stRole, style: const TextStyle(fontSize: 12, color: T.rMut, fontWeight: FontWeight.w800))),
      Row(children: [role('manager', l.roleManager), role('staff', l.roleStaff)]),
      const SizedBox(height: 18),
      SheetButtons(
        secondary: l.cancel,
        onSecondary: () => Navigator.pop(context),
        primary: l.stSend,
        primaryKey: const Key('sendInvite'),
        onPrimary: () => widget.onSend(_role),
      ),
    ]);
  }
}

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
