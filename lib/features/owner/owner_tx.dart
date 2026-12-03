import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/errors.dart';
import '../../core/jst.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/owner_models.dart';
import '../../services/providers.dart';
import 'app_widgets.dart';

String statusText(AppLocalizations l, String s) => switch (s) {
      'edited' => l.statusEdited,
      'cancelled' => l.statusCancelled,
      'approved' => l.statusApproved,
      _ => s,
    };

/// Customer name for the restaurant: the two initials only.
String who(OwnerVisit v) => v.customer.isEmpty ? '·' : v.customer;

String hm(DateTime t) => DateFormat('HH:mm').format(toJst(t));

/// "Today", "Yesterday" or "Nov 22".
String dayLabel(AppLocalizations l, DateTime t, String lang) {
  final now = jstNow();
  final d = toJst(t);
  final a = DateTime(now.year, now.month, now.day), b = DateTime(d.year, d.month, d.day);
  final diff = a.difference(b).inDays;
  if (diff == 0) return l.txToday;
  if (diff == 1) return l.txYesterday;
  return DateFormat.MMMd(lang).format(d);
}

/// The label and colours of a visit's status chip.
({String text, Color fg, Color bg}) visitBadge(AppLocalizations l, OwnerVisit v) {
  if (v.cancelled) return (text: l.statusCancelled, fg: T.rMut, bg: T.card2);
  if (v.flagged && v.counts) return (text: l.txReview, fg: T.warn, bg: T.warnL);
  if (v.edited) return (text: l.txCorrected, fg: T.pink, bg: T.pinkL);
  return (text: l.txVerified, fg: T.ok, bg: T.okL);
}

class OwnerTxTab extends ConsumerStatefulWidget {
  final String rid;
  const OwnerTxTab({super.key, required this.rid});
  @override
  ConsumerState<OwnerTxTab> createState() => _OwnerTxTabState();
}

class _OwnerTxTabState extends ConsumerState<OwnerTxTab> {
  int _f = 0; // 0 all, 1 to check, 2 fixed

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    final rid = widget.rid;
    return ref.watch(ownerVisitsProvider(rid)).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => EmptyState(icon: Icons.error_outline, text: l.errGeneric, action: l.retry, onAction: () => ref.invalidate(ownerVisitsProvider(rid))),
          data: (all) {
            final check = all.where((v) => v.flagged && v.counts).toList();
            final list = switch (_f) {
              1 => check,
              2 => all.where((v) => v.edited).toList(),
              _ => all,
            };
            Widget seg(String label, int i, String k) => Expanded(
                  child: InkWell(
                    key: Key(k),
                    onTap: () => setState(() => _f = i),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(color: _f == i ? T.pink : Colors.transparent, borderRadius: BorderRadius.circular(16)),
                      alignment: Alignment.center,
                      child: Text(label, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: _f == i ? Colors.white : T.rMut)),
                    ),
                  ),
                );
            // Group by day, newest first (the list already is).
            final groups = <String, List<OwnerVisit>>{};
            for (final v in list) {
              groups.putIfAbsent(dayLabel(l, v.createdAt, lang), () => []).add(v);
            }
            return ListView(padding: const EdgeInsets.all(16), children: [
              const SizedBox(height: 4),
              Text(l.txTitle, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: -.5)),
              const SizedBox(height: 4),
              Text(l.txSub, style: const TextStyle(color: T.rMut, fontSize: 13.5, height: 1.35)),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                child: Row(children: [seg(l.txAll, 0, 'txAll'), seg(l.txToCheck('${check.length}'), 1, 'txCheck'), seg(l.txFixed, 2, 'txFixed')]),
              ),
              if (list.isEmpty) Padding(padding: const EdgeInsets.only(top: 40), child: EmptyState(icon: Icons.receipt_long, text: l.noItems)),
              for (final e in groups.entries) ...[
                Padding(padding: const EdgeInsets.fromLTRB(4, 18, 0, 8), child: Text(e.key, style: const TextStyle(color: T.rMut, fontWeight: FontWeight.w800, fontSize: 13.5))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                  child: Column(children: [
                    for (var i = 0; i < e.value.length; i++) _TxRow(v: e.value[i], rid: rid, first: i == 0),
                  ]),
                ),
              ],
            ]);
          },
        );
  }
}

class _TxRow extends StatelessWidget {
  final OwnerVisit v;
  final String rid;
  final bool first;
  const _TxRow({required this.v, required this.rid, required this.first});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final b = visitBadge(l, v);
    return InkWell(
      key: Key('tx_${v.id}'),
      onTap: () => context.push('/owner/tx?rid=$rid&id=${v.id}'),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(border: first ? null : const Border(top: BorderSide(color: T.rLine))),
        child: Row(children: [
          InitialDot(who(v)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(child: Text(who(v), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5))),
                if (v.kind == 'coupon') ...[const SizedBox(width: 8), StatusPill(l.ovCoupon, fg: T.pink, bg: T.pinkL)],
              ]),
              Text([if (v.ref.isNotEmpty) v.ref, hm(v.createdAt)].join(' · '), style: const TextStyle(color: T.rMut, fontSize: 12.5)),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(yen(v.billTotal - v.discountAmount), style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5, decoration: v.cancelled ? TextDecoration.lineThrough : null)),
            const SizedBox(height: 3),
            StatusPill(b.text, fg: b.fg, bg: b.bg),
          ]),
        ]),
      ),
    );
  }
}

/// "Edit amount" bottom sheet.
Future<void> showEditAmountSheet(BuildContext context, OwnerVisit v) => showOwnerSheet<void>(context, (_) => _EditAmount(visit: v));

/// "Cancel this transaction?" bottom sheet.
Future<void> showCancelSheet(BuildContext context, OwnerVisit v) => showOwnerSheet<void>(context, (_) => _CancelSheet(visit: v));

class _EditAmount extends ConsumerStatefulWidget {
  final OwnerVisit visit;
  const _EditAmount({required this.visit});
  @override
  ConsumerState<_EditAmount> createState() => _EditAmountState();
}

class _EditAmountState extends ConsumerState<_EditAmount> {
  late final _amount = TextEditingController(text: '${widget.visit.correctionAmount ?? widget.visit.billTotal}');
  final _note = TextEditingController();
  int _reason = 0; // 0, 1 preset, 2 other
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  int? get _newAmount => int.tryParse(_amount.text.trim());
  bool get _valid => (_newAmount ?? 0) > 0 && _newAmount != widget.visit.billTotal && (_reason != 2 || _note.text.trim().isNotEmpty);

  Future<void> _go() async {
    final l = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    final reason = [[l.eaR1, l.eaR2, l.eaOther][_reason], if (_note.text.trim().isNotEmpty) _note.text.trim()].join(': ');
    try {
      await ref.read(ownerServiceProvider).editVisitAmount(widget.visit.id, _newAmount!, reason);
      nav.pop();
      messenger.showSnackBar(SnackBar(content: Text(l.actionDone)));
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = errorText(context, e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final v = widget.visit;
    final n = _newAmount ?? 0;
    final disc = (n * v.percent / 100).floor();
    Widget chip(int i, String label) => InkWell(
          key: Key('reason_$i'),
          borderRadius: BorderRadius.circular(14),
          onTap: () => setState(() => _reason = i),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(color: _reason == i ? T.pink : T.bg, borderRadius: BorderRadius.circular(14)),
            child: Text(label, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: _reason == i ? Colors.white : T.rMut)),
          ),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SheetTitle(l.eaTitle, sub: l.eaSub(v.ref, who(v), yen(v.billTotal))),
      AField(fieldKey: const Key('newAmount'), label: l.eaTotal, hint: '', controller: _amount, keyboardType: TextInputType.number, onChanged: (_) => setState(() {})),
      Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: T.pinkL, borderRadius: BorderRadius.circular(14)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.eaDisc('${v.percent}', yen(disc)), key: const Key('eaDisc'), style: const TextStyle(color: T.pink, fontSize: 13.5)),
          const SizedBox(height: 4),
          Text(l.eaPays(yen(n - disc)), key: const Key('eaPays'), style: const TextStyle(color: T.pink, fontWeight: FontWeight.w900, fontSize: 17)),
        ]),
      ),
      Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(l.eaReason, style: const TextStyle(fontSize: 12, color: T.rMut, fontWeight: FontWeight.w800))),
      Wrap(spacing: 8, runSpacing: 8, children: [chip(0, l.eaR1), chip(1, l.eaR2), chip(2, l.eaOther)]),
      const SizedBox(height: 16),
      AField(fieldKey: const Key('reasonNote'), label: l.eaNote, hint: l.eaNoteHint, controller: _note, onChanged: (_) => setState(() {})),
      Text(l.eaInfo, style: const TextStyle(fontSize: 12.5, color: T.rMut)),
      if (_reason == 2 && _note.text.trim().isEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(l.eaNoteNeeded, style: const TextStyle(color: T.error, fontSize: 12.5, fontWeight: FontWeight.w600))),
      if (_error != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(_error!, key: const Key('sheetError'), style: const TextStyle(color: T.error, fontSize: 13, fontWeight: FontWeight.w600))),
      const SizedBox(height: 12),
      SheetButtons(
        secondary: l.eaCancel,
        secondaryKey: const Key('sheetCancel'),
        onSecondary: _busy ? null : () => Navigator.pop(context),
        primary: l.eaSave,
        primaryKey: const Key('amountConfirm'),
        busy: _busy,
        onPrimary: _valid ? _go : null,
      ),
    ]);
  }
}

class _CancelSheet extends ConsumerStatefulWidget {
  final OwnerVisit visit;
  const _CancelSheet({required this.visit});
  @override
  ConsumerState<_CancelSheet> createState() => _CancelSheetState();
}

class _CancelSheetState extends ConsumerState<_CancelSheet> {
  int _reason = 0;
  bool _busy = false;
  String? _error;

  Future<void> _go() async {
    final l = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(ownerServiceProvider).cancelVisit(widget.visit.id, [l.ccR1, l.ccR2, l.ccR3, l.eaOther][_reason]);
      nav.pop();
      messenger.showSnackBar(SnackBar(content: Text(l.actionDone)));
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = errorText(context, e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final v = widget.visit;
    Widget chip(int i, String label) => InkWell(
          key: Key('reason_$i'),
          borderRadius: BorderRadius.circular(14),
          onTap: () => setState(() => _reason = i),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(color: _reason == i ? T.pink : T.bg, borderRadius: BorderRadius.circular(14)),
            child: Text(label, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: _reason == i ? Colors.white : T.rMut)),
          ),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SheetTitle(l.ccTitle, sub: l.ccSub(v.ref, who(v), yen(v.billTotal - v.discountAmount))),
      Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(l.eaReason, style: const TextStyle(fontSize: 12, color: T.rMut, fontWeight: FontWeight.w800))),
      Wrap(spacing: 8, runSpacing: 8, children: [chip(0, l.ccR1), chip(1, l.ccR2), chip(2, l.ccR3), chip(3, l.eaOther)]),
      if (_error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_error!, key: const Key('sheetError'), style: const TextStyle(color: T.error, fontSize: 13, fontWeight: FontWeight.w600))),
      const SizedBox(height: 14),
      SheetButtons(
        secondary: l.ccKeep,
        secondaryKey: const Key('sheetCancel'),
        onSecondary: _busy ? null : () => Navigator.pop(context),
        primary: l.ccGo,
        primaryKey: const Key('amountConfirm'),
        danger: true,
        busy: _busy,
        onPrimary: _go,
      ),
    ]);
  }
}
