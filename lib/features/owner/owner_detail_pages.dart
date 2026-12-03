import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/jst.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/owner_models.dart';
import '../../services/providers.dart';
import 'owner_tx.dart';

/// One transaction: what the customer paid and the actions that fix it.
class OwnerTxDetailPage extends ConsumerWidget {
  final String rid, id;
  const OwnerTxDetailPage({super.key, required this.rid, required this.id});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final list = ref.watch(ownerVisitsProvider(rid)).valueOrNull ?? const <OwnerVisit>[];
    final m = list.where((v) => v.id == id);
    if (m.isEmpty) return PageScaffold(title: l.txDetail, child: const Center(child: CircularProgressIndicator()));
    final v = m.first;
    final t = toJst(v.createdAt);
    final when = DateFormat('MMM d, yyyy · HH:mm').format(t);
    final paid = v.billTotal - v.discountAmount;
    Widget row(String a, String b) => Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: T.rLine))),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(a, style: const TextStyle(color: T.rMut)),
            Text(b, style: const TextStyle(fontWeight: FontWeight.w800)),
          ]),
        );
    return PageScaffold(
      title: l.txDetail,
      child: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [T.pink, T.pinkLight], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.txPaid, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1)),
            Text(yen(paid), style: TextStyle(color: Colors.white, fontSize: 46, fontWeight: FontWeight.w900, letterSpacing: -1.5, decoration: v.cancelled ? TextDecoration.lineThrough : null)),
            Text(when, style: const TextStyle(color: Colors.white)),
          ]),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
          child: Column(children: [
            row(l.txBill, yen(v.billTotal)),
            row(l.txDiscount, '-${yen(v.discountAmount)}'),
            row(l.txHistory, statusText(l, v.status)),
          ]),
        ),
        if (v.flagged && v.counts)
          Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: T.warnL, borderRadius: BorderRadius.circular(16)),
            child: Text(l.txReview, style: const TextStyle(color: T.warn, fontWeight: FontWeight.w800)),
          ),
        if (v.canEdit) ...[
          const SizedBox(height: 16),
          ElevatedButton(onPressed: () => showAmountDialog(context, v, cancel: false), child: Text(l.editAmount)),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => showAmountDialog(context, v, cancel: true),
            style: OutlinedButton.styleFrom(foregroundColor: T.error),
            child: Text(l.cancelVisit),
          ),
        ],
      ]),
    );
  }
}

/// Monthly report for the restaurant, from the latest visits.
class OwnerReportPage extends ConsumerStatefulWidget {
  final String rid;
  const OwnerReportPage({super.key, required this.rid});
  @override
  ConsumerState<OwnerReportPage> createState() => _OwnerReportPageState();
}

class _OwnerReportPageState extends ConsumerState<OwnerReportPage> {
  late int _month = jstNow().month;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final now = jstNow();
    final all = ref.watch(ownerVisitsProvider(widget.rid)).valueOrNull ?? const <OwnerVisit>[];
    final inMonth = all.where((v) {
      final t = toJst(v.createdAt);
      return t.year == now.year && t.month == _month;
    }).toList();
    final ok = inMonth.where((v) => v.counts).toList();
    final revenue = ok.fold<int>(0, (a, v) => a + v.billTotal - v.discountAmount);
    final given = ok.fold<int>(0, (a, v) => a + v.discountAmount);
    final avg = ok.isEmpty ? 0 : (revenue / ok.length).round();
    final cancelled = inMonth.where((v) => v.cancelled).length;
    final corrected = inMonth.where((v) => v.status == 'edited').length;
    Widget kpi(String t, String v) => Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t, style: const TextStyle(fontSize: 12, color: T.rMut, fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(v, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            ]),
          ),
        );
    return PageScaffold(
      title: l.mrTitle2,
      sub: l.mrOwnerSub,
      child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
        SizedBox(
          height: 44,
          child: ListView(scrollDirection: Axis.horizontal, children: [
            for (var m = 1; m <= now.month; m++)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: InkWell(
                  onTap: () => setState(() => _month = m),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: m == _month ? T.pink : T.card2, borderRadius: BorderRadius.circular(20)),
                    child: Text(DateFormat('MMM').format(DateTime(now.year, m)), style: TextStyle(fontWeight: FontWeight.w800, color: m == _month ? Colors.white : T.ink)),
                  ),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 12),
        Row(children: [kpi(l.rdCustomers, '${ok.length}'), const SizedBox(width: 10), kpi(l.rdRevenue, yen(revenue))]),
        const SizedBox(height: 10),
        Row(children: [kpi(l.mrDiscountMonth, yen(given)), const SizedBox(width: 10), kpi(l.rdAvgBill, yen(avg))]),
        const SizedBox(height: 10),
        Row(children: [kpi(l.mrCorrected, '$corrected'), const SizedBox(width: 10), kpi(l.mrCancelled, '$cancelled')]),
      ]),
    );
  }
}
