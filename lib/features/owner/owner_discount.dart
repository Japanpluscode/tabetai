import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../services/providers.dart';

const discountPercents = [15, 18, 20, 22, 25];
const minPurchaseOptions = [500, 1000];

class OwnerDiscountTab extends ConsumerStatefulWidget {
  final String rid;
  const OwnerDiscountTab({super.key, required this.rid});
  @override
  ConsumerState<OwnerDiscountTab> createState() => _OwnerDiscountTabState();
}

class _OwnerDiscountTabState extends ConsumerState<OwnerDiscountTab> {
  int? _percent, _min;
  Set<int>? _days;
  bool _busy = false;

  Future<void> _save() async {
    final l = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    try {
      final date = await ref.read(ownerServiceProvider).scheduleDiscountChange(widget.rid, _percent!, (_days!.toList()..sort()), _min!);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.changeScheduled(date))));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText(context, e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final r = ref.watch(restaurantProvider(widget.rid)).valueOrNull;
    if (r == null) return const Center(child: CircularProgressIndicator());
    _percent ??= discountPercents.contains(r.percent) ? r.percent : discountPercents.first;
    _min ??= minPurchaseOptions.contains(r.minPurchase) ? r.minPurchase : 1000;
    _days ??= {...r.discountDays};
    final dayLabels = [l.days_0, l.days_1, l.days_2, l.days_3, l.days_4, l.days_5, l.days_6];
    final canSave = !_busy && _days!.length == 2;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(l.ownerDiscount, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: -.5)),
      ),
      AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l.dcCurrent, style: const TextStyle(fontSize: 11, color: T.rMut, fontWeight: FontWeight.w800, letterSpacing: 1)),
        Text('${r.percent}%', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 28, color: T.orange)),
        Text(dayNames(l, r.discountDays)),
        Text('${l.minPurchaseSetting}: ${yen(r.minPurchase)}'),
        if (r.pendingChange != null) ...[
          const Divider(),
          Text('${l.pendingChangeLabel}: ${r.pendingChange!['percent']}% · ${r.pendingChange!['effectiveOn']}', style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ])),
      AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l.percentLabel, style: const TextStyle(fontWeight: FontWeight.w800)),
        Wrap(spacing: 8, children: [
          for (final p in discountPercents)
            ChoiceChip(key: Key('pct_$p'), label: Text('$p%'), selected: _percent == p, onSelected: (_) => setState(() => _percent = p)),
        ]),
        const SizedBox(height: 12),
        Text(l.discountDaysLabel, style: const TextStyle(fontWeight: FontWeight.w800)),
        Wrap(spacing: 8, children: [
          for (var d = 0; d < 7; d++)
            FilterChip(
              key: Key('day_$d'),
              label: Text(dayLabels[d]),
              selected: _days!.contains(d),
              onSelected: (on) => setState(() => on ? _days!.add(d) : _days!.remove(d)),
            ),
        ]),
        const SizedBox(height: 12),
        Text(l.minPurchaseLabel, style: const TextStyle(fontWeight: FontWeight.w800)),
        Wrap(spacing: 8, children: [
          for (final m in minPurchaseOptions)
            ChoiceChip(key: Key('min_$m'), label: Text(yen(m)), selected: _min == m, onSelected: (_) => setState(() => _min = m)),
        ]),
        const SizedBox(height: 8),
        Text(l.changeRule, style: const TextStyle(color: T.mute, fontSize: 12)),
        const SizedBox(height: 8),
        SizedBox(width: double.infinity, child: ElevatedButton(key: const Key('scheduleChange'), onPressed: canSave ? _save : null, child: Text(l.scheduleChange))),
      ])),
    ]);
  }
}
