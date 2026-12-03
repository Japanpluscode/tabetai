import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/errors.dart';
import '../../core/jst.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/owner_models.dart';
import '../../services/providers.dart';
import 'app_widgets.dart';
import 'owner_tx.dart';

final _billPhotoProvider = FutureProvider.family<Uint8List?, String>((ref, id) => ref.read(ownerServiceProvider).billPhoto(id));

/// One transaction: what the customer paid and the actions that fix it.
class OwnerTxDetailPage extends ConsumerStatefulWidget {
  final String rid, id;
  const OwnerTxDetailPage({super.key, required this.rid, required this.id});
  @override
  ConsumerState<OwnerTxDetailPage> createState() => _OwnerTxDetailPageState();
}

class _OwnerTxDetailPageState extends ConsumerState<OwnerTxDetailPage> {
  bool _busy = false;

  Future<void> _confirm(OwnerVisit v) async {
    final l = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(ownerServiceProvider).confirmVisit(v.id);
      messenger.showSnackBar(SnackBar(content: Text(l.actionDone)));
    } catch (e) {
      if (mounted) messenger.showSnackBar(SnackBar(content: Text(errorText(context, e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    final list = ref.watch(ownerVisitsProvider(widget.rid)).valueOrNull ?? const <OwnerVisit>[];
    final m = list.where((v) => v.id == widget.id);
    if (m.isEmpty) return PageScaffold(title: l.txDetail, child: const Center(child: CircularProgressIndicator()));
    final v = m.first;
    final b = visitBadge(l, v);
    final paid = v.billTotal - v.discountAmount;
    String when(DateTime t) {
      final label = dayLabel(l, t, lang);
      return '$label · ${hm(t)}';
    }

    String short(DateTime t) => dayLabel(l, t, lang);
    final events = ref.watch(visitHistoryProvider(v.id)).valueOrNull ?? const <VisitEvent>[];
    final review = v.flagged && v.counts;

    Widget card(Widget c, {double top = 12}) => Container(
          margin: EdgeInsets.only(top: top),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
          child: c,
        );
    Widget row(String a, String c, {bool first = false}) => Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(border: first ? null : const Border(top: BorderSide(color: T.rLine))),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(a, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
            Text(c, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
          ]),
        );
    Widget hist(String text) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(children: [
            Container(width: 22, height: 22, decoration: const BoxDecoration(color: T.pinkL, shape: BoxShape.circle), alignment: Alignment.center, child: Container(width: 4, height: 4, decoration: const BoxDecoration(color: T.pink, shape: BoxShape.circle))),
            const SizedBox(width: 12),
            Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
          ]),
        );
    final history = <(DateTime, String)>[
      for (final e in events)
        (
          e.at,
          switch (e.action) {
            'edit' => l.txHEdited(yen(e.from ?? 0), yen(e.to ?? 0), short(e.at)),
            'cancel' => l.txHCancelled(short(e.at)),
            _ => l.txHConfirmed(short(e.at)),
          }
        ),
      (v.createdAt, l.txHCreated(when(v.createdAt))),
    ];
    final asked = v.correctionAmount != null;
    if (asked) history.add((v.createdAt.add(const Duration(seconds: 1)), l.txHAsked(short(v.createdAt))));
    history.sort((a, c) => c.$1.compareTo(a.$1));

    return PageScaffold(
      title: l.txDetail,
      child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
        card(
            Row(children: [
              InitialDot(who(v), size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(who(v), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                  Text([if (v.ref.isNotEmpty) v.ref, when(v.createdAt)].join(' · '), style: const TextStyle(color: T.rMut, fontSize: 12.5)),
                ]),
              ),
              StatusPill(b.text, fg: b.fg, bg: b.bg),
            ]),
            top: 0),
        Container(
          margin: const EdgeInsets.only(top: 12),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(gradient: const LinearGradient(colors: [T.pink, T.pinkLight], begin: Alignment(-.34, -.94), end: Alignment(.34, .94)), borderRadius: BorderRadius.circular(22)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.txPaid2, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(yen(paid), key: const Key('txPaid'), style: TextStyle(color: Colors.white, fontSize: 46, fontWeight: FontWeight.w900, letterSpacing: -1.5, decoration: v.cancelled ? TextDecoration.lineThrough : null)),
            Text(l.txBillSub(yen(v.billTotal), '${v.percent}', yen(v.discountAmount)), style: const TextStyle(color: Colors.white, fontSize: 13)),
          ]),
        ),
        if (review || asked)
          Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: T.warnL, borderRadius: BorderRadius.circular(16)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Padding(padding: EdgeInsets.only(top: 2), child: Icon(Icons.bolt_rounded, size: 15, color: T.warn)),
              const SizedBox(width: 8),
              Expanded(child: Text(asked ? l.txCorrNote(yen(v.correctionAmount!)) : (v.hasBill ? l.txReview : l.txManualNote), key: const Key('txNote'), style: const TextStyle(color: T.warn, fontSize: 13.5, height: 1.35))),
            ]),
          ),
        card(Column(children: [
          row(l.txBill, v.hasBill ? l.txBillPhoto : l.txBillTyped, first: true),
          row(l.txDiscount, '${v.percent}%'),
          row(l.txStamp, v.stamped ? l.txStampGiven : l.txStampNot),
        ])),
        if (v.hasBill)
          card(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(l.txBillPhotoTitle, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
            const SizedBox(height: 12),
            ref.watch(_billPhotoProvider(v.id)).when(
                  loading: () => const SizedBox(height: 90, child: Center(child: CircularProgressIndicator())),
                  error: (_, __) => Text(l.txBillGone, style: const TextStyle(color: T.rMut)),
                  data: (bytes) => bytes == null
                      ? Text(l.txBillGone, key: const Key('billGone'), style: const TextStyle(color: T.rMut))
                      : ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.memory(bytes, key: const Key('billPhoto'), fit: BoxFit.cover, height: 220, width: double.infinity)),
                ),
          ])),
        card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.txHistory, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
          const SizedBox(height: 6),
          for (final h in history) hist(h.$2),
        ])),
        if (v.canEdit) ...[
          const SizedBox(height: 16),
          if (review || asked) ...[
            SizedBox(height: 52, child: ElevatedButton(key: const Key('confirmAmount'), style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5)), onPressed: _busy ? null : () => _confirm(v), child: Text(l.txCorrect))),
            const SizedBox(height: 8),
            SizedBox(
              height: 50,
              child: OutlinedButton(
                key: const Key('editAmount'),
                style: OutlinedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: T.ink, side: const BorderSide(color: kFieldBorder), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                onPressed: () => showEditAmountSheet(context, v),
                child: Text(l.editAmount),
              ),
            ),
          ] else
            SizedBox(height: 52, child: ElevatedButton(key: const Key('editAmount'), style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5)), onPressed: () => showEditAmountSheet(context, v), child: Text(l.editAmount))),
          const SizedBox(height: 8),
          SizedBox(
            height: 50,
            child: TextButton(
              key: const Key('cancelTx'),
              style: TextButton.styleFrom(backgroundColor: const Color(0xFFFDE4E8), foregroundColor: T.error, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
              onPressed: () => showCancelSheet(context, v),
              child: Text(l.txCancel),
            ),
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
