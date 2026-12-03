import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/errors.dart';
import '../../core/labels.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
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
  bool _toRate = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final lang = ref.watch(localeProvider).languageCode;
    final visits = ref.watch(visitsProvider);
    return Scaffold(
      backgroundColor: T.bg,
      body: SafeArea(
        child: visits.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ErrorRetry(message: loadErrorText(context, e), retry: l.retry, onRetry: () => ref.invalidate(visitsProvider)),
          data: (all) {
            final ok = all.where((v) => v.status != 'cancelled');
            final saved = ok.fold<int>(0, (a, v) => a + v.discountAmount);
            final rateN = all.where((v) => v.canRate).length;
            final list = _toRate ? all.where((v) => v.canRate).toList() : all;
            // group by month
            final groups = <String, List<Visit>>{};
            for (final v in list) {
              final j = v.createdAt.toUtc().add(const Duration(hours: 9));
              groups.putIfAbsent(DateFormat('MMM yyyy', lang).format(j).toUpperCase(), () => []).add(v);
            }
            Widget chip(String label, bool on, int n, VoidCallback tap) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    onTap: tap,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(color: on ? T.pink : Colors.white, borderRadius: BorderRadius.circular(20)),
                      child: Text('$label  $n', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: on ? Colors.white : T.ink)),
                    ),
                  ),
                );
            return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
              PageHeader(title: l.rcptTitle, sub: l.rcptSub, onBack: () => backOrMenu(context, widget.fromMenu)),
              Container(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(l.rcptTotalSaved, style: const TextStyle(fontSize: 10, color: T.muted, fontWeight: FontWeight.w800, letterSpacing: 1)),
                      Text(yen(saved), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: T.pink)),
                    ]),
                  ),
                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text(l.rcptVisits, style: const TextStyle(fontSize: 10, color: T.muted, fontWeight: FontWeight.w800, letterSpacing: 1)),
                    Text('${ok.length}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                  ]),
                ]),
              ),
              SizedBox(
                height: 38,
                child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), children: [
                  chip(l.rcptAll, !_toRate, all.length, () => setState(() => _toRate = false)),
                  chip(l.rcptToRate, _toRate, rateN, () => setState(() => _toRate = true)),
                ]),
              ),
              if (all.isEmpty) EmptyState(icon: Icons.receipt_long, text: l.noReceipts),
              for (final e in groups.entries) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                  child: Text(e.key, style: const TextStyle(fontSize: 12, color: T.muted, fontWeight: FontWeight.w800, letterSpacing: 1)),
                ),
                for (final v in e.value)
                  InkWell(
                    onTap: () => context.push('/receipt/${v.id}'),
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                      child: Row(children: [
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(v.restaurantName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                            const SizedBox(height: 2),
                            Text(_date(v.createdAt), style: const TextStyle(color: T.muted, fontSize: 11)),
                            const SizedBox(height: 6),
                            Wrap(spacing: 6, children: [
                              Pill(statusLabel(l, v.status), color: statusColor(v.status)),
                              if (v.canRate) Pill(l.rate, color: T.pink) else if (v.rated) Pill(l.rated, color: T.muted),
                            ]),
                          ]),
                        ),
                        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                          Text(yen(v.payable), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                          Text(yen(v.billTotal), style: const TextStyle(color: T.muted2, fontSize: 11, decoration: TextDecoration.lineThrough)),
                          Text('-${v.percent}%', style: const TextStyle(color: T.green, fontSize: 12, fontWeight: FontWeight.w800)),
                        ]),
                      ]),
                    ),
                  ),
              ],
            ]);
          },
        ),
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
    final lang = ref.watch(localeProvider).languageCode;
    final v = ref.watch(visitProvider(id));
    final rests = ref.watch(restaurantsProvider).valueOrNull ?? const <Restaurant>[];
    Widget label(String t) => Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 20, 8),
          child: Text(t, style: const TextStyle(fontSize: 12, color: T.muted, fontWeight: FontWeight.w800, letterSpacing: 1)),
        );
    return Scaffold(
      backgroundColor: T.bg,
      body: SafeArea(
        child: v.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ErrorRetry(message: loadErrorText(context, e), retry: l.retry, onRetry: () => ref.invalidate(visitProvider(id))),
          data: (v) {
            final photo = rests.where((r) => r.id == v.rid).firstOrNull?.photo ?? '';
            final j = v.createdAt.toUtc().add(const Duration(hours: 9));
            final when = '${DateFormat('MMM d, yyyy', lang).format(j)} · ${DateFormat('HH:mm').format(j)}';
            final (pillText, pillBg, pillFg) = v.status == 'cancelled'
                ? (l.statusCancelled, const Color(0xFFFDE4E4), T.red)
                : v.status == 'edited'
                    ? (l.statusEdited, const Color(0xFFFFF0D6), const Color(0xFFB86E00))
                    : v.needsReview
                        ? (l.txReview, const Color(0xFFFFF0D6), const Color(0xFFB86E00))
                        : (l.rcptVerified, const Color(0xFFE4F6EC), T.green);
            final how = v.flags.contains('no_bill') ? l.rcptNoBill : (v.flags.contains('manual_amount') ? l.rcptManual : l.rcptAi);
            Widget row(String a, String b, {bool first = false}) => Container(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  decoration: BoxDecoration(border: Border(top: BorderSide(color: first ? T.border : const Color(0xFFF1E6EC)))),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text(a, style: const TextStyle(color: T.muted, fontSize: 14)),
                    Text(b, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                  ]),
                );
            return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
              const PageHeader(title: ''),
              Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [BoxShadow(color: Color(0x14E8197A), blurRadius: 20, offset: Offset(0, 6))],
                ),
                child: Column(children: [
                  Row(children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: photo.isEmpty ? Container(color: T.pinkDim) : Image.network(photo, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: T.pinkDim)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(v.restaurantName, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                        Text(when, style: const TextStyle(color: T.muted, fontSize: 12)),
                      ]),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(color: pillBg, borderRadius: BorderRadius.circular(12)),
                      child: Text(pillText, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: pillFg)),
                    ),
                  ]),
                  const SizedBox(height: 18),
                  Text(l.rcptPaid, style: const TextStyle(fontSize: 11, color: T.muted, fontWeight: FontWeight.w800, letterSpacing: 1)),
                  Text(yen(v.payable), style: const TextStyle(fontSize: 52, fontWeight: FontWeight.w900, letterSpacing: -1.5)),
                  Text.rich(TextSpan(style: const TextStyle(fontSize: 13, color: T.muted), children: [
                    TextSpan(text: yen(v.billTotal), style: const TextStyle(decoration: TextDecoration.lineThrough)),
                    TextSpan(text: ' · ${l.rcptSavedLine} '),
                    TextSpan(text: yen(v.discountAmount), style: const TextStyle(color: T.green, fontWeight: FontWeight.w800)),
                    TextSpan(text: ' (${v.percent}%)'),
                  ])),
                  const SizedBox(height: 16),
                  row(l.rcptBillTotal, yen(v.billTotal), first: true),
                  row('${l.rcptDiscount} ${v.percent}%', '−${yen(v.discountAmount)}'),
                  row(l.rcptHow, how),
                  row(l.rcptNumber, receiptCode(v.id, j)),
                ]),
              ),
              if (v.canRate || v.rated) ...[
                label(l.rcptYourRating),
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
                  child: Column(children: [
                    Text(v.rated ? l.rated : l.rcptHowWas(v.restaurantName), textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 12),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      for (var i = 1; i <= 5; i++)
                        GestureDetector(
                          key: Key('rcptStar_$i'),
                          onTap: v.canRate ? () => showRateModal(context, ref, v.id, initialStars: i) : null,
                          child: const Padding(padding: EdgeInsets.symmetric(horizontal: 5), child: Icon(Icons.star_outline_rounded, size: 40, color: Color(0xFFD9C2CE))),
                        ),
                    ]),
                    if (v.canRate) ...[
                      const SizedBox(height: 10),
                      Text(l.rcptRateNote(v.rateDaysLeft), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: T.muted)),
                    ],
                  ]),
                ),
              ],
              _BillPhoto(visitId: v.id),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: OutlinedButton(
                  onPressed: () => context.push('/report?visit=${v.id}'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: T.pink,
                    side: const BorderSide(color: T.pink),
                    minimumSize: const Size(0, 54),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                  child: Text(l.rcptReportBtn),
                ),
              ),
            ]);
          },
        ),
      ),
    );
  }
}

/// 5 stars required, comment optional (300 chars). Cannot be edited later.
Future<void> showRateModal(BuildContext context, WidgetRef ref, String visitId, {int initialStars = 0}) async {
  final l = AppLocalizations.of(context)!;
  int stars = initialStars;
  final tags = <String>{};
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
          Align(
            alignment: Alignment.centerLeft,
            child: Text(l.rateStood, style: const TextStyle(fontSize: 11, color: T.muted, fontWeight: FontWeight.w800, letterSpacing: .6)),
          ),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final t in ratingTags)
              FilterChip(
                key: Key('tag_$t'),
                label: Text(ratingTagLabel(l, t), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: tags.contains(t) ? Colors.white : T.ink)),
                selected: tags.contains(t),
                showCheckmark: false,
                selectedColor: T.pink,
                backgroundColor: T.pinkL,
                side: const BorderSide(color: T.pinkM),
                onSelected: (v) => set(() => v ? tags.add(t) : tags.remove(t)),
              ),
          ]),
          const SizedBox(height: 12),
          TextField(controller: c, maxLength: 300, maxLines: 3, decoration: InputDecoration(hintText: l.rateComment, border: const OutlineInputBorder())),
          ElevatedButton(
            onPressed: stars == 0 || busy
                ? null
                : () async {
                    set(() => busy = true);
                    try {
                      await ref.read(scanServiceProvider).submitRating(visitId, stars, c.text.trim(), tags: tags.toList());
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

/// The bill photo the customer took; hidden when none is stored.
class _BillPhoto extends StatelessWidget {
  final String visitId;
  const _BillPhoto({required this.visitId});

  Future<String?> _url() async {
    try {
      return await FirebaseStorage.instance.ref('visits/$visitId/bill.jpg').getDownloadURL();
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<String?>(
        future: _url(),
        builder: (context, snap) {
          final url = snap.data;
          if (url == null) return const SizedBox.shrink();
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 20, 8),
              child: Text(AppLocalizations.of(context)!.rcptBillPhoto, style: const TextStyle(fontSize: 12, color: T.muted, fontWeight: FontWeight.w800, letterSpacing: 1)),
            ),
            Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: const Color(0xFFE9E1E6), borderRadius: BorderRadius.circular(22)),
              child: InkWell(
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (_) => Dialog(child: InteractiveViewer(child: Image.network(url))),
                ),
                child: Container(
                  decoration: const BoxDecoration(boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 14, offset: Offset(0, 5))]),
                  child: Image.network(url, height: 220, width: double.infinity, fit: BoxFit.contain, errorBuilder: (_, __, ___) => const SizedBox.shrink()),
                ),
              ),
            ),
          ]);
        },
      );
}
