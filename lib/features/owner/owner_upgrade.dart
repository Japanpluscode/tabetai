import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../../core/constants.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../services/providers.dart';
import 'app_widgets.dart';

/// "Unlimited menu items" bottom sheet: pick annual or monthly and buy in the store.
Future<void> showUpgradeSheet(BuildContext context) => showOwnerSheet<void>(context, (_) => const UpgradeSheet());

class UpgradeSheet extends ConsumerStatefulWidget {
  const UpgradeSheet({super.key});
  @override
  ConsumerState<UpgradeSheet> createState() => _UpgradeSheetState();
}

class _UpgradeSheetState extends ConsumerState<UpgradeSheet> {
  String _selected = K.restaurantYearlyProductId;
  bool _busy = false, _pending = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final products = ref.watch(restaurantProductsProvider);
    Widget off() => Padding(padding: const EdgeInsets.all(8), child: Center(child: Text(l.planStoreOff, key: const Key('planSoon'), style: const TextStyle(color: T.mute))));
    Widget check(String t) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(children: [
            Container(width: 24, height: 24, decoration: const BoxDecoration(color: T.okL, shape: BoxShape.circle), child: const Icon(Icons.check_rounded, size: 15, color: T.ok)),
            const SizedBox(width: 12),
            Expanded(child: Text(t, style: const TextStyle(fontSize: 14.5))),
          ]),
        );
    return products.when(
      loading: () => const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
      error: (_, __) => off(),
      data: (list) {
        if (list.isEmpty) return off();
        ProductDetails? find(String id) => list.where((p) => p.id == id).firstOrNull;
        Widget card(String id, String title, String sub, String per, {String? badge}) {
          final p = find(id);
          if (p == null) return const SizedBox.shrink();
          final on = _selected == id;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              key: Key('plan_$id'),
              borderRadius: BorderRadius.circular(20),
              onTap: () => setState(() => _selected = id),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: on ? T.pinkL : Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: on ? T.pink : kFieldBorder, width: 2)),
                child: Row(children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: on ? T.pink : Colors.transparent, border: Border.all(color: on ? T.pink : T.dotOff, width: 2)),
                    child: on ? const Center(child: CircleAvatar(radius: 4, backgroundColor: Colors.white)) : null,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5)),
                        if (badge != null) ...[const SizedBox(width: 8), StatusPill(badge, fg: T.ok, bg: T.okL)],
                      ]),
                      Text(sub, style: const TextStyle(color: T.rMut, fontSize: 12.5)),
                    ]),
                  ),
                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text(p.price, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                    Text(per, style: const TextStyle(color: T.rMut, fontSize: 12)),
                  ]),
                ]),
              ),
            ),
          );
        }

        final sel = find(_selected);
        final yearly = _selected == K.restaurantYearlyProductId;
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SheetTitle(l.upTitle, sub: l.upSub),
          check(l.upChk1),
          check(l.upChk2),
          const SizedBox(height: 12),
          card(K.restaurantYearlyProductId, l.upAnnual, l.upAnnualSub, l.upPerYear, badge: l.upFree2),
          card(K.restaurantMonthlyProductId, l.upMonthly, l.upMonthlySub, l.upPerMonth),
          const SizedBox(height: 4),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              key: const Key('upgradeBuy'),
              style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5)),
              onPressed: _busy || sel == null
                  ? null
                  : () async {
                      setState(() => _busy = true);
                      try {
                        await ref.read(paywallServiceProvider).buy(sel);
                        if (mounted) setState(() => _pending = true);
                      } catch (_) {}
                      if (mounted) setState(() => _busy = false);
                    },
              child: Text(sel == null ? l.planUpgrade : (yearly ? l.upBtn(sel.price) : l.upBtnM(sel.price))),
            ),
          ),
          if (_pending) Padding(padding: const EdgeInsets.only(top: 8), child: Text(l.planPending, textAlign: TextAlign.center, style: const TextStyle(color: T.muted, fontSize: 12))),
          TextButton(key: const Key('upgradeRestore'), onPressed: () => ref.read(paywallServiceProvider).restore().catchError((_) {}), child: Text(l.planRestore, style: const TextStyle(color: T.rMut, fontWeight: FontWeight.w700, fontSize: 13))),
        ]);
      },
    );
  }
}
