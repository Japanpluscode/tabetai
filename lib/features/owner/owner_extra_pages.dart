import 'package:flutter/material.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/owner_models.dart';
import '../../services/providers.dart';
import 'owner_menu.dart';

/// Staff & access (blueprint 7.9). The owner invites by phone: manager or view-only staff, max 5.
class StaffPage extends ConsumerWidget {
  final String rid;
  const StaffPage({super.key, required this.rid});

  Future<void> _invite(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context)!;
    final phone = TextEditingController();
    var role = 'staff';
    final go = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => AlertDialog(
          title: Text(l.inviteStaff),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(key: const Key('staffPhone'), controller: phone, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: l.staffPhone, border: const OutlineInputBorder())),
            RadioListTile<String>(key: const Key('roleManager'), title: Text(l.roleManager), value: 'manager', groupValue: role, onChanged: (v) => set(() => role = v!)),
            RadioListTile<String>(key: const Key('roleStaff'), title: Text(l.roleStaff), value: 'staff', groupValue: role, onChanged: (v) => set(() => role = v!)),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
            TextButton(key: const Key('sendInvite'), onPressed: () => Navigator.pop(c, true), child: Text(l.confirm)),
          ],
        ),
      ),
    );
    // Not disposed here: the dialog is still animating out. Without listeners it is garbage collected.
    final number = phone.text.trim();
    if (go != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final status = await ref.read(ownerServiceProvider).inviteStaff(rid, number, role);
      messenger.showSnackBar(SnackBar(content: Text(status == 'added' ? l.staffAdded : l.staffInvited)));
    } catch (e) {
      if (context.mounted) messenger.showSnackBar(SnackBar(content: Text(errorText(context, e))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final staff = ref.watch(ownerStaffProvider(rid)).valueOrNull ?? const <OwnerStaff>[];
    return PageScaffold(
      title: l.staffTitle,
      fab: FloatingActionButton.extended(key: const Key('inviteStaff'), onPressed: () => _invite(context, ref), icon: const Icon(Icons.person_add), label: Text(l.inviteStaff)),
      child: staff.isEmpty
          ? EmptyState(icon: Icons.group_outlined, text: l.staffNone)
          : ListView(padding: const EdgeInsets.all(16), children: [
              for (final s in staff)
                AppCard(
                  child: Row(children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(s.name.isEmpty ? '•••• ${s.phoneLast4}' : s.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                      Text(s.role == 'manager' ? l.roleManager : l.roleStaff, style: const TextStyle(color: T.mute, fontSize: 12)),
                    ])),
                    TextButton(key: Key('remove_${s.uid}'), onPressed: () => ref.read(ownerServiceProvider).removeStaff(rid, s.uid), child: Text(l.staffRemove, style: const TextStyle(color: T.red))),
                  ]),
                ),
            ]),
    );
  }
}

/// Free vs Premium (blueprint 7.8). Premium price and billing are not decided yet, so no purchase button.
/// Request to open a dashboard tab (0 overview, 1 menu, 2 discount, 3 transactions, 4 reviews).
final ownerTabRequestProvider = StateProvider<int?>((_) => null);

Widget _kv(String a, String b) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(a, style: const TextStyle(color: T.muted)), Text(b, style: const TextStyle(fontWeight: FontWeight.w800))]),
    );

/// Buy Premium in the store (Google Play / App Store). The server verifies the purchase and sets the plan.
class _Upgrade extends ConsumerStatefulWidget {
  @override
  ConsumerState<_Upgrade> createState() => _UpgradeState();
}

class _UpgradeState extends ConsumerState<_Upgrade> {
  String _selected = K.restaurantYearlyProductId;
  bool _busy = false;
  bool _pending = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final products = ref.watch(restaurantProductsProvider);
    return products.when(
      loading: () => const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
      error: (_, __) => _off(l),
      data: (list) {
        if (list.isEmpty) return _off(l);
        ProductDetails? find(String id) => list.where((p) => p.id == id).firstOrNull;
        Widget card(String id, String label) {
          final p = find(id);
          if (p == null) return const SizedBox.shrink();
          final on = _selected == id;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              key: Key('plan_$id'),
              borderRadius: BorderRadius.circular(18),
              onTap: () => setState(() => _selected = id),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: on ? T.pink : T.border, width: on ? 2 : 1)),
                child: Row(children: [
                  Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w800))),
                  Text(p.price, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                ]),
              ),
            ),
          );
        }

        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SizedBox(height: 8),
          Text(l.planBuyTitle, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          const SizedBox(height: 10),
          card(K.restaurantYearlyProductId, l.planYearly),
          card(K.restaurantMonthlyProductId, l.planMonthly),
          ElevatedButton(
            key: const Key('upgradeBuy'),
            onPressed: _busy || find(_selected) == null
                ? null
                : () async {
                    setState(() => _busy = true);
                    try {
                      await ref.read(paywallServiceProvider).buy(find(_selected)!);
                      if (mounted) setState(() => _pending = true);
                    } catch (_) {}
                    if (mounted) setState(() => _busy = false);
                  },
            child: Text(l.planUpgrade),
          ),
          if (_pending) Padding(padding: const EdgeInsets.only(top: 8), child: Text(l.planPending, style: const TextStyle(color: T.muted, fontSize: 12))),
          TextButton(key: const Key('upgradeRestore'), onPressed: () => ref.read(paywallServiceProvider).restore().catchError((_) {}), child: Text(l.planRestore)),
        ]);
      },
    );
  }

  Widget _off(AppLocalizations l) => Padding(padding: const EdgeInsets.all(8), child: Center(child: Text(l.planStoreOff, key: const Key('planSoon'), style: const TextStyle(color: T.mute))));
}

class PlanPage extends ConsumerWidget {
  final String rid;
  const PlanPage({super.key, required this.rid});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final restaurant = ref.watch(restaurantProvider(rid)).valueOrNull;
    final plan = restaurant?.plan ?? 'free';
    final dishes = ref.watch(ownerDishesProvider(rid)).valueOrNull ?? const [];
    Widget check(String t) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(children: [
            Container(width: 22, height: 22, decoration: const BoxDecoration(color: T.okL, shape: BoxShape.circle), child: const Icon(Icons.check, size: 14, color: T.ok)),
            const SizedBox(width: 10),
            Expanded(child: Text(t)),
          ]),
        );
    if (plan == 'premium') {
      return PageScaffold(
        title: l.planPremium,
        child: ListView(key: const Key('premiumPage'), padding: const EdgeInsets.all(16), children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(gradient: T.headerGradient, borderRadius: BorderRadius.circular(22)),
            child: Row(children: [
              Container(width: 52, height: 52, decoration: BoxDecoration(color: Colors.white.withValues(alpha: .22), borderRadius: BorderRadius.circular(16)), child: const Icon(Icons.star_border_rounded, color: Colors.white, size: 28)),
              const SizedBox(width: 14),
              Expanded(child: Text(l.planPremium, style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: .25), borderRadius: BorderRadius.circular(14)),
                child: Text(l.planActive, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          if (restaurant != null && (restaurant.premiumPlan.isNotEmpty || restaurant.premiumExpires != null))
            AppCard(
              child: Column(children: [
                if (restaurant.premiumPlan.isNotEmpty)
                  _kv(l.planPlanLabel, restaurant.premiumPlan == 'yearly' ? l.planYearly : l.planMonthly),
                if (restaurant.premiumExpires != null) _kv(l.planRenews, DateFormat.yMMMd(Localizations.localeOf(context).languageCode).format(restaurant.premiumExpires!)),
              ]),
            ),
          AppCard(
            child: Row(children: [
              Expanded(child: Text(l.planYourMenu, style: const TextStyle(fontWeight: FontWeight.w900))),
              Text(l.planPremiumNoLimit(dishes.length), key: const Key('premiumDishes'), style: const TextStyle(color: T.muted, fontSize: 12)),
            ]),
          ),
          AppCard(child: Column(children: [check(l.planBenefit2), check(l.planBenefit1), check(l.planBenefit3)])),
          const SizedBox(height: 4),
          ElevatedButton(
            key: const Key('manageMenu'),
            onPressed: () {
              ref.read(ownerTabRequestProvider.notifier).state = 1;
              context.canPop() ? context.pop() : context.go('/owner');
            },
            child: Text(l.planManageMenu),
          ),
          TextButton(
            key: const Key('manageBilling'),
            onPressed: () => launchUrl(
              Uri.parse(Theme.of(context).platform == TargetPlatform.iOS ? 'https://apps.apple.com/account/subscriptions' : 'https://play.google.com/store/account/subscriptions'),
              mode: LaunchMode.externalApplication,
            ),
            child: Text(l.planManageBilling),
          ),
        ]),
      );
    }
    const limit = freeDishLimit;
    return PageScaffold(
      title: l.planTitle,
      child: ListView(padding: const EdgeInsets.all(16), children: [
        AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(l.planCurrentPlan, style: const TextStyle(fontWeight: FontWeight.w900))),
              Pill(l.planFree),
            ]),
            const SizedBox(height: 8),
            check(l.planBenefit1),
            check(l.planItemsIncluded(limit)),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: (dishes.length / limit).clamp(0.0, 1.0), minHeight: 6, color: T.pink, backgroundColor: T.track),
            ),
            const SizedBox(height: 6),
            Text(l.planItemsUsed(dishes.length, limit), style: const TextStyle(color: T.muted, fontSize: 12)),
          ]),
        ),
        _Upgrade(),
      ]),
    );
  }
}
