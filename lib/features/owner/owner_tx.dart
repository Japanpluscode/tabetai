import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/errors.dart';
import '../../core/jst.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/owner_models.dart';
import '../../services/providers.dart';

class OwnerTxTab extends ConsumerWidget {
  final String rid;
  const OwnerTxTab({super.key, required this.rid});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    return ref.watch(ownerVisitsProvider(rid)).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => EmptyState(icon: Icons.error_outline, text: l.errGeneric, action: l.retry, onAction: () => ref.invalidate(ownerVisitsProvider(rid))),
          data: (list) {
            if (list.isEmpty) return EmptyState(icon: Icons.receipt_long, text: l.noItems);
            return ListView(padding: const EdgeInsets.all(16), children: [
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
    final time = '${t.month}/${t.day} ${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    return AppCard(
      child: Row(children: [
        if (v.flagged) const Padding(padding: EdgeInsets.only(right: 8), child: Icon(Icons.flag, color: T.red)),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(yen(v.billTotal), style: TextStyle(fontWeight: FontWeight.w800, decoration: v.cancelled ? TextDecoration.lineThrough : null)),
            Text('$time · ${statusText(l, v.status)}${v.kind == 'coupon' ? ' · ${l.coupons}' : ''}', style: const TextStyle(color: T.mute, fontSize: 12)),
          ]),
        ),
        if (v.canEdit) ...[
          IconButton(key: Key('edit_${v.id}'), tooltip: l.editAmount, icon: const Icon(Icons.edit), onPressed: () => showAmountDialog(context, v, cancel: false)),
          IconButton(key: Key('cancel_${v.id}'), tooltip: l.cancelVisit, icon: const Icon(Icons.cancel_outlined), onPressed: () => showAmountDialog(context, v, cancel: true)),
        ],
      ]),
    );
  }
}

/// Edit the amount, or cancel the visit. A reason is always required (blueprint 7.5).
Future<void> showAmountDialog(BuildContext context, OwnerVisit v, {required bool cancel}) => showDialog<void>(
      context: context,
      builder: (_) => UncontrolledProviderScope(container: ProviderScope.containerOf(context), child: AmountDialog(visit: v, cancel: cancel)),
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
  bool get _valid => _reason.text.trim().isNotEmpty && (widget.cancel || ((_newAmount ?? 0) > 0 && _newAmount != widget.visit.billTotal));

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
        await svc.editVisitAmount(widget.visit.id, _newAmount!, _reason.text.trim());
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
          TextField(key: const Key('newAmount'), controller: _amount, keyboardType: TextInputType.number, onChanged: (_) => setState(() {}), decoration: InputDecoration(labelText: l.newAmount, border: const OutlineInputBorder())),
          const SizedBox(height: 12),
        ],
        TextField(key: const Key('reason'), controller: _reason, maxLines: 2, onChanged: (_) => setState(() {}), decoration: InputDecoration(labelText: l.reasonLabel, border: const OutlineInputBorder())),
        if (_error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_error!, style: const TextStyle(color: T.red))),
      ]),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.pop(context), child: Text(l.back)),
        TextButton(key: const Key('amountConfirm'), onPressed: _busy || !_valid ? null : _go, child: Text(l.confirm, style: const TextStyle(color: T.red))),
      ],
    );
  }
}
