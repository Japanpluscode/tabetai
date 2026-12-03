import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../services/providers.dart';
import '../home/drawer.dart';

String _date(DateTime d) {
  final j = d.toUtc().add(const Duration(hours: 9));
  return '${j.year}/${j.month.toString().padLeft(2, '0')}/${j.day.toString().padLeft(2, '0')}';
}

String statusLabel(AppLocalizations l, String s) => switch (s) {
      'cancelled' => l.statusCancelled,
      'edited' => l.statusEdited,
      _ => l.statusApproved,
    };

Color statusColor(String s) => switch (s) { 'cancelled' => T.red, 'edited' => Colors.amber.shade800, _ => T.green };

class ReceiptsPage extends ConsumerStatefulWidget {
  final bool fromMenu;
  const ReceiptsPage({super.key, this.fromMenu = false});
  @override
  ConsumerState<ReceiptsPage> createState() => _ReceiptsPageState();
}

class _ReceiptsPageState extends ConsumerState<ReceiptsPage> {
  String? _month; // yyyyMM or null = all

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final visits = ref.watch(visitsProvider);
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => backOrMenu(context, widget.fromMenu)),
        title: Text(l.receipts),
      ),
      body: visits.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorRetry(message: loadErrorText(context, e), retry: l.retry, onRetry: () => ref.invalidate(visitsProvider)),
        data: (all) {
          final months = all.map((v) => '${v.createdAt.year}${v.createdAt.month.toString().padLeft(2, '0')}').toSet().toList()..sort((a, b) => b.compareTo(a));
          final list = _month == null ? all : all.where((v) => '${v.createdAt.year}${v.createdAt.month.toString().padLeft(2, '0')}' == _month).toList();
          if (all.isEmpty) return EmptyState(icon: Icons.receipt_long, text: l.noReceipts);
          return Column(children: [
            SizedBox(
              height: 48,
              child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), children: [
                for (final m in months)
                  Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: ChoiceChip(label: Text('${m.substring(0, 4)}/${m.substring(4)}'), selected: _month == m, onSelected: (v) => setState(() => _month = v ? m : null))),
              ]),
            ),
            Expanded(
              child: ListView(padding: const EdgeInsets.all(16), children: [
                for (final v in list)
                  AppCard(
                    onTap: () => context.push('/receipt/${v.id}'),
                    child: Row(children: [
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(v.restaurantName, style: const TextStyle(fontWeight: FontWeight.w800)),
                        Text(_date(v.createdAt), style: const TextStyle(color: T.mute, fontSize: 12)),
                        const SizedBox(height: 4),
                        Pill(statusLabel(l, v.status), color: statusColor(v.status)),
                      ])),
                      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Text(yen(v.payable), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                        Text('-${yen(v.discountAmount)}', style: const TextStyle(color: T.green, fontSize: 12)),
                        if (v.canRate) Text(l.rate, style: const TextStyle(color: T.orange, fontWeight: FontWeight.w700)) else if (v.rated) Text(l.rated, style: const TextStyle(color: T.mute, fontSize: 12)),
                      ]),
                    ]),
                  ),
              ]),
            ),
          ]);
        },
      ),
    );
  }
}

class ReceiptDetailPage extends ConsumerWidget {
  final String id;
  const ReceiptDetailPage({super.key, required this.id});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final v = ref.watch(visitProvider(id));
    return Scaffold(
      appBar: AppBar(title: Text(l.receipts)),
      body: v.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorRetry(message: loadErrorText(context, e), retry: l.retry, onRetry: () => ref.invalidate(visitProvider(id))),
        data: (v) => ListView(padding: const EdgeInsets.all(16), children: [
          AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(v.restaurantName, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20)),
            Text(_date(v.createdAt), style: const TextStyle(color: T.mute)),
            const SizedBox(height: 8),
            Pill(statusLabel(l, v.status), color: statusColor(v.status)),
            const Divider(height: 28),
            _r(l.billBefore, yen(v.billTotal)),
            _r('${l.youSave} (${v.percent}%)', '-${yen(v.discountAmount)}'),
            _r(l.youPay, yen(v.payable), bold: true),
          ])),
          if (v.canRate) ElevatedButton(onPressed: () => showRateModal(context, ref, v.id), child: Text(l.rate)),
          if (v.rated) Center(child: Text(l.rated, style: const TextStyle(color: T.mute))),
          const SizedBox(height: 8),
          OutlinedButton(onPressed: () => context.push('/report?visit=${v.id}'), child: Text(l.reportProblem)),
        ]),
      ),
    );
  }

  Widget _r(String a, String b, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(a), Text(b, style: TextStyle(fontWeight: bold ? FontWeight.w900 : FontWeight.w700, fontSize: bold ? 20 : 16))]),
      );
}

/// 5 stars required, comment optional (300 chars). Cannot be edited later.
Future<void> showRateModal(BuildContext context, WidgetRef ref, String visitId) async {
  final l = AppLocalizations.of(context)!;
  int stars = 0;
  final c = TextEditingController();
  bool busy = false;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(l.rateTitle, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 1; i <= 5; i++)
              IconButton(iconSize: 36, onPressed: () => set(() => stars = i), icon: Icon(i <= stars ? Icons.star_rounded : Icons.star_border_rounded, color: Colors.amber)),
          ]),
          TextField(controller: c, maxLength: 300, maxLines: 3, decoration: InputDecoration(hintText: l.rateComment, border: const OutlineInputBorder())),
          ElevatedButton(
            onPressed: stars == 0 || busy
                ? null
                : () async {
                    set(() => busy = true);
                    try {
                      await ref.read(scanServiceProvider).submitRating(visitId, stars, c.text.trim());
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.thanks)));
                    } catch (e) {
                      set(() => busy = false);
                      if (ctx.mounted) ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(errorText(ctx, e))));
                    }
                  },
            child: Text(l.submit),
          ),
        ]),
      ),
    ),
  );
}
