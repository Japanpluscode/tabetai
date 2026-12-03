import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/errors.dart';
import '../../core/jst.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/owner_models.dart';
import '../../services/providers.dart';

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
    final rid = widget.rid;
    return ref.watch(ownerVisitsProvider(rid)).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => EmptyState(
              icon: Icons.error_outline,
              text: l.errGeneric,
              action: l.retry,
              onAction: () => ref.invalidate(ownerVisitsProvider(rid))),
          data: (all) {
            if (all.isEmpty) {
              return EmptyState(icon: Icons.receipt_long, text: l.noItems);
            }
            final check = all.where((v) => v.flagged && v.counts).toList();
            final list = switch (_f) {
              1 => check,
              2 => all.where((v) => v.status == 'edited').toList(),
              _ => all
            };
            Widget seg(String label, int i) => Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _f = i),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                          color: _f == i ? T.pink : Colors.transparent,
                          borderRadius: BorderRadius.circular(16)),
                      alignment: Alignment.center,
                      child: Text(label,
                          style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: _f == i ? Colors.white : T.rMut)),
                    ),
                  ),
                );
            return ListView(padding: const EdgeInsets.all(16), children: [
              Text(l.txTitle,
                  style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -.5)),
              const SizedBox(height: 4),
              Text(l.txSub,
                  style: const TextStyle(color: T.rMut, fontSize: 13.5)),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20)),
                child: Row(children: [
                  seg(l.txAll, 0),
                  seg('${l.txToCheck} (${check.length})', 1),
                  seg(l.txFixed, 2)
                ]),
              ),
              const SizedBox(height: 12),
              for (final v in list) _TxCard(v: v),
            ]);
          },
        );
  }
}

String statusText(AppLocalizations l, String s) => switch (s) {
      'edited' => l.statusEdited,
      'cancelled' => l.statusCancelled,
      'approved' => l.statusApproved,
      _ => s,
    };

class _TxCard extends ConsumerWidget {
  final OwnerVisit v;
  const _TxCard({required this.v});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final t = toJst(v.createdAt);
    final time =
        '${t.month}/${t.day} ${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    final review = v.flagged && v.counts;
    return InkWell(
        onTap: () => context.push(
            '/owner/tx?rid=${ref.read(ownerRestaurantIdProvider).valueOrNull ?? ''}&id=${v.id}'),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(18)),
          child: Row(children: [
            Container(
              width: 40,
              height: 40,
              decoration:
                  const BoxDecoration(color: T.pinkL, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: Icon(v.flagged ? Icons.flag : Icons.receipt_long_outlined,
                  size: 18, color: v.flagged ? T.error : T.pink),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(yen(v.billTotal),
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            decoration: v.cancelled
                                ? TextDecoration.lineThrough
                                : null)),
                    Text('$time${v.kind == 'coupon' ? ' · ${l.coupons}' : ''}',
                        style: const TextStyle(color: T.rMut, fontSize: 12)),
                  ]),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                  color: review ? T.warnL : (v.cancelled ? T.card2 : T.okL),
                  borderRadius: BorderRadius.circular(10)),
              child: Text(review ? l.txReview : statusText(l, v.status),
                  style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: review ? T.warn : (v.cancelled ? T.rMut : T.ok))),
            ),
            if (v.canEdit) ...[
              IconButton(
                  key: Key('edit_${v.id}'),
                  tooltip: l.editAmount,
                  icon: const Icon(Icons.edit, size: 20),
                  onPressed: () => showAmountDialog(context, v, cancel: false)),
              IconButton(
                  key: Key('cancel_${v.id}'),
                  tooltip: l.cancelVisit,
                  icon: const Icon(Icons.cancel_outlined, size: 20),
                  onPressed: () => showAmountDialog(context, v, cancel: true)),
            ],
          ]),
        ));
  }
}

/// Edit the amount, or cancel the visit. A reason is always required (blueprint 7.5).
Future<void> showAmountDialog(BuildContext context, OwnerVisit v,
        {required bool cancel}) =>
    showDialog<void>(
      context: context,
      builder: (_) => UncontrolledProviderScope(
          container: ProviderScope.containerOf(context),
          child: AmountDialog(visit: v, cancel: cancel)),
    );

class AmountDialog extends ConsumerStatefulWidget {
  final OwnerVisit visit;
  final bool cancel;
  const AmountDialog({super.key, required this.visit, required this.cancel});
  @override
  ConsumerState<AmountDialog> createState() => _AmountDialogState();
}

class _AmountDialogState extends ConsumerState<AmountDialog> {
  late final _amount = TextEditingController(text: '${widget.visit.billTotal}');
  final _reason = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _reason.dispose();
    super.dispose();
  }

  int? get _newAmount => int.tryParse(_amount.text.trim());
  bool get _valid =>
      _reason.text.trim().isNotEmpty &&
      (widget.cancel ||
          ((_newAmount ?? 0) > 0 && _newAmount != widget.visit.billTotal));

  Future<void> _go() async {
    final l = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    final svc = ref.read(ownerServiceProvider);
    try {
      if (widget.cancel) {
        await svc.cancelVisit(widget.visit.id, _reason.text.trim());
      } else {
        await svc.editVisitAmount(
            widget.visit.id, _newAmount!, _reason.text.trim());
      }
      if (!mounted) return;
      Navigator.pop(context);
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
    return AlertDialog(
      title: Text(widget.cancel ? l.cancelVisit : l.editAmount),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        if (!widget.cancel) ...[
          TextField(
              key: const Key('newAmount'),
              controller: _amount,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                  labelText: l.newAmount, border: const OutlineInputBorder())),
          const SizedBox(height: 12),
        ],
        TextField(
            key: const Key('reason'),
            controller: _reason,
            maxLines: 2,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
                labelText: l.reasonLabel, border: const OutlineInputBorder())),
        if (_error != null)
          Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_error!, style: const TextStyle(color: T.red))),
      ]),
      actions: [
        TextButton(
            onPressed: _busy ? null : () => Navigator.pop(context),
            child: Text(l.back)),
        TextButton(
            key: const Key('amountConfirm'),
            onPressed: _busy || !_valid ? null : _go,
            child: Text(l.confirm, style: const TextStyle(color: T.red))),
      ],
    );
  }
}
