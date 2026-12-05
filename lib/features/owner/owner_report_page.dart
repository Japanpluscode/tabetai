import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../core/errors.dart';
import '../../core/jst.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/owner_models.dart';
import '../../services/providers.dart';
import 'app_widgets.dart';
import 'owner_report_pdf.dart';

/// Numbers for one month, worked out from the visits and reviews the app already has.
class MonthReport {
  final int customers, revenue, given, avgBill, billTotal;
  final int newCustomers, returning, returnRate;
  final int stamps, issued, used;
  final double ratingAvg;
  final int ratingCount, transactions;
  final int corrected, cancelled, unchanged;
  final List<int> weeks; // 4 buckets: days 1-7, 8-14, 15-21, 22-end
  final List<int> weekdays; // Monday first
  const MonthReport({
    required this.customers, required this.revenue, required this.given, required this.avgBill, required this.billTotal,
    required this.newCustomers, required this.returning, required this.returnRate,
    required this.stamps, required this.issued, required this.used,
    required this.ratingAvg, required this.ratingCount, required this.transactions,
    required this.corrected, required this.cancelled, required this.unchanged,
    required this.weeks, required this.weekdays,
  });

  factory MonthReport.build(List<OwnerVisit> all, List<OwnerReview> reviews, int year, int month) {
    bool inMonth(DateTime d) {
      final t = toJst(d);
      return t.year == year && t.month == month;
    }

    final inM = all.where((v) => inMonth(v.createdAt)).toList();
    final ok = inM.where((v) => v.counts).toList();
    final revenue = ok.fold<int>(0, (a, v) => a + v.billTotal - v.discountAmount);
    final given = ok.fold<int>(0, (a, v) => a + v.discountAmount);
    final start = DateTime(year, month);
    final before = {for (final v in all.where((v) => v.counts && toJst(v.createdAt).isBefore(start))) v.customerId};
    final ids = {for (final v in ok) v.customerId}..remove('');
    final returning = ids.where(before.contains).length;
    final weeks = List<int>.filled(4, 0);
    final weekdays = List<int>.filled(7, 0);
    for (final v in ok) {
      final t = toJst(v.createdAt);
      weeks[((t.day - 1) ~/ 7).clamp(0, 3)]++;
      weekdays[t.weekday - 1]++;
    }
    final rs = reviews.where((r) => r.createdAt != null && inMonth(r.createdAt!)).toList();
    final corrected = inM.where((v) => v.edited).length;
    final cancelled = inM.where((v) => v.cancelled).length;
    return MonthReport(
      customers: ids.length,
      revenue: revenue,
      given: given,
      avgBill: ok.isEmpty ? 0 : (revenue / ok.length).round(),
      billTotal: revenue + given,
      newCustomers: ids.length - returning,
      returning: returning,
      returnRate: ids.isEmpty ? 0 : (returning * 100 / ids.length).round(),
      stamps: ok.where((v) => v.stamped).length,
      issued: ok.where((v) => v.createdCoupon).length,
      used: ok.where((v) => v.kind == 'coupon').length,
      ratingAvg: rs.isEmpty ? 0 : rs.fold<int>(0, (a, r) => a + r.stars) / rs.length,
      ratingCount: rs.length,
      transactions: ok.length,
      corrected: corrected,
      cancelled: cancelled,
      unchanged: (inM.length - corrected - cancelled).clamp(0, 1 << 30),
      weeks: weeks,
      weekdays: weekdays,
    );
  }
}

class OwnerReportPage extends ConsumerStatefulWidget {
  final String rid;
  const OwnerReportPage({super.key, required this.rid});
  @override
  ConsumerState<OwnerReportPage> createState() => _OwnerReportPageState();
}

class _OwnerReportPageState extends ConsumerState<OwnerReportPage> {
  int _back = 0; // months before the current one
  bool _busy = false;

  DateTime _month(DateTime now) => DateTime(now.year, now.month - _back);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final loc = Localizations.localeOf(context).toString();
    final now = jstNow();
    final m = _month(now);
    final visits = ref.watch(ownerVisitsProvider(widget.rid)).valueOrNull ?? const <OwnerVisit>[];
    final reviews = ref.watch(ownerReviewsProvider(widget.rid)).valueOrNull ?? const <OwnerReview>[];
    final r = ref.watch(restaurantProvider(widget.rid)).valueOrNull;
    final rep = MonthReport.build(visits, reviews, m.year, m.month);
    // Years that have data; with more than one, a year picker shows and the month list follows the chosen year.
    final years = {now.year, for (final v in visits) toJst(v.createdAt).year}.toList()..sort((a, b) => b.compareTo(a));
    final List<int> monthBacks = years.length > 1
        ? [for (var mm = (m.year == now.year ? now.month : 12); mm >= 1; mm--) (now.year - m.year) * 12 + now.month - mm]
        : [for (var b = 0; b < 6; b++) b];
    final current = _back == 0;
    final last = current ? now.day : DateTime(m.year, m.month + 1, 0).day;
    final short = DateFormat.MMMd(loc);
    final period = l.rpPeriod(short.format(DateTime(m.year, m.month)), short.format(DateTime(m.year, m.month, last)));
    final discountDays = <int>[...(r?.discountDays ?? const <int>[])]..sort();
    String dayName(int dow) => DateFormat.E(loc).format(DateTime(2024, 1, 7 + dow)).toUpperCase(); // 0 = Sunday

    Widget card(Widget c) => ACard(padding: const EdgeInsets.fromLTRB(16, 14, 16, 14), margin: const EdgeInsets.only(bottom: 12), child: c);
    Widget head(String t, {Widget? right}) => Row(children: [
          Expanded(child: Text(t, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5))),
          if (right != null) right,
        ]);
    Widget stat(String v, String label) => Expanded(
          child: Column(children: [
            Text(v, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22)),
            const SizedBox(height: 2),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: T.rMut)),
          ]),
        );
    Widget trio(String title, List<(String, String)> items, {Key? k}) => KeyedSubtree(
          key: k,
          child: card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            head(title),
            const SizedBox(height: 10),
            Row(children: [for (final i in items) stat(i.$1, i.$2)]),
          ])),
        );
    Widget kpi(String label, String v, Key k) => Expanded(
          child: Container(
            key: k,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: const TextStyle(fontSize: 12.5, color: T.rMut)),
              const SizedBox(height: 4),
              FittedBox(fit: BoxFit.scaleDown, child: Text(v, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900))),
            ]),
          ),
        );
    Widget bars(List<int> vals, List<String> labels, {List<bool>? hot}) {
      final mx = vals.fold<int>(1, (a, b) => b > a ? b : a);
      return SizedBox(
        height: 150,
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          for (var i = 0; i < vals.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                  Text('${vals[i]}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Container(
                    height: 4 + 90 * vals[i] / mx,
                    decoration: BoxDecoration(color: (hot == null || hot[i]) ? T.pink : T.pinkM, borderRadius: BorderRadius.circular(8)),
                  ),
                  const SizedBox(height: 6),
                  Text(labels[i], style: const TextStyle(fontSize: 11.5, color: T.rMut)),
                ]),
              ),
            ),
        ]),
      );
    }

    final wdLabels = [for (var i = 0; i < 7; i++) DateFormat.E(loc).format(DateTime(2024, 1, 1 + i))];
    final wdHot = [for (var i = 0; i < 7; i++) discountDays.contains((i + 1) % 7)];
    Widget legend(Color c, String t) => Row(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 10, height: 10, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(3))),
          const SizedBox(width: 6),
          Text(t, style: const TextStyle(fontSize: 12, color: T.rMut)),
        ]);

    return OwnerPage(
      title: l.mrTitle2,
      child: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
        if (years.length > 1) ...[
          SizedBox(
            height: 42,
            child: ListView(scrollDirection: Axis.horizontal, children: [
              for (final y in years)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    key: Key('year_$y'),
                    onTap: () => setState(() => _back = y == now.year ? 0 : (now.year - y) * 12 + now.month - 12),
                    borderRadius: BorderRadius.circular(22),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: y == m.year ? T.ink : Colors.white, borderRadius: BorderRadius.circular(22)),
                      child: Text('$y', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: y == m.year ? Colors.white : T.rMut)),
                    ),
                  ),
                ),
            ]),
          ),
          const SizedBox(height: 8),
        ],
        SizedBox(
          height: 42,
          child: ListView(scrollDirection: Axis.horizontal, children: [
            for (final b in monthBacks)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: InkWell(
                  key: Key('month_$b'),
                  onTap: () => setState(() => _back = b),
                  borderRadius: BorderRadius.circular(22),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: b == _back ? T.pink : Colors.white, borderRadius: BorderRadius.circular(22)),
                    child: Text(years.length > 1 ? DateFormat.MMM(loc).format(DateTime(now.year, now.month - b)) : DateFormat.yMMMM(loc).format(DateTime(now.year, now.month - b)), style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: b == _back ? Colors.white : T.rMut)),
                  ),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 48,
          child: FilledButton(
            key: const Key('exportPdf'),
            style: FilledButton.styleFrom(backgroundColor: T.pink, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
            onPressed: _busy ? null : () => _export(context, l, loc, m, period, rep, r?.nameEn ?? ''),
            child: Text(l.rpExport, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 10, 2, 12),
          child: Text(current ? '$period ${l.rpInProgress}' : period, key: const Key('period'), style: const TextStyle(fontSize: 13.5, color: T.rMut)),
        ),
        Row(children: [kpi(l.rpCustomers, '${rep.customers}', const Key('kCustomers')), const SizedBox(width: 10), kpi(l.rpRevenue, yen(rep.revenue), const Key('kRevenue'))]),
        const SizedBox(height: 10),
        Row(children: [kpi(l.rpDiscountGiven, yen(rep.given), const Key('kGiven')), const SizedBox(width: 10), kpi(l.rpAvgBill, yen(rep.avgBill), const Key('kAvg'))]),
        const SizedBox(height: 12),
        card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          head(l.rpPerWeek, right: Text(l.rpBillTotal(yen(rep.billTotal)), style: const TextStyle(fontSize: 12, color: T.rMut))),
          const SizedBox(height: 10),
          bars(rep.weeks, [for (var i = 1; i <= 4; i++) l.rpWk('$i')]),
        ])),
        card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          head(l.rpByWeekday),
          const SizedBox(height: 10),
          bars(rep.weekdays, wdLabels, hot: wdHot),
          const SizedBox(height: 10),
          Wrap(spacing: 16, children: [legend(T.pink, l.rpDiscountDay), legend(T.pinkM, l.rpOtherDay)]),
        ])),
        trio(l.rpCustomers, [('${rep.newCustomers}', l.rpNew), ('${rep.returning}', l.rpReturning), ('${rep.returnRate}%', l.rpReturnRate)]),
        trio(l.rpStampsCoupons, [('${rep.stamps}', l.rpStamps), ('${rep.issued}', l.rpIssued), ('${rep.used}', l.rpUsed)]),
        trio(l.rpRatings, [(rep.ratingCount == 0 ? '-' : rep.ratingAvg.toStringAsFixed(1), l.rpAverage), ('${rep.ratingCount}', l.rpNewRatings), ('${rep.transactions}', l.rpTransactions)]),
        trio(l.rpFixes, [('${rep.corrected}', l.rpCorrected), ('${rep.cancelled}', l.rpCancelled), ('${rep.unchanged}', l.rpUnchanged)]),
        if (r != null)
          card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            head(l.rpDiscountMonth),
            const SizedBox(height: 12),
            Row(children: [
              for (var i = 0; i < discountDays.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(color: T.bg, borderRadius: BorderRadius.circular(18)),
                    child: Column(children: [
                      Text(dayName(discountDays[i]), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: T.rMut, letterSpacing: .5)),
                      const SizedBox(height: 4),
                      Text('${r.percentOn(discountDays[i])}%', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: T.pink)),
                    ]),
                  ),
                ),
              ],
            ]),
          ])),
      ]),
    );
  }

  Future<void> _export(BuildContext context, AppLocalizations l, String loc, DateTime m, String period, MonthReport rep, String name) async {
    final msg = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final theme = pw.ThemeData.withFont(base: await PdfGoogleFonts.notoSansJPRegular(), bold: await PdfGoogleFonts.notoSansJPBold());
      final wdLabels = [for (var i = 0; i < 7; i++) DateFormat.E(loc).format(DateTime(2024, 1, 1 + i))];
      final rest = ref.read(restaurantProvider(widget.rid)).valueOrNull;
      final days = <int>[...(rest?.discountDays ?? const <int>[])]..sort();
      final data = OwnerPdfData(
        restaurant: name,
        title: l.mrTitle2,
        period: DateFormat.yMMMM(loc).format(m),
        generated: DateFormat.yMMMd(loc).format(jstNow()),
        kpis: [(l.rpCustomers, '${rep.customers}'), (l.rpRevenue, yen(rep.revenue)), (l.rpDiscountGiven, yen(rep.given)), (l.rpAvgBill, yen(rep.avgBill))],
        weekTitle: l.rpPerWeek,
        weekdayTitle: l.rpByWeekday,
        weeks: [for (var i = 0; i < 4; i++) (l.rpWk('${i + 1}'), rep.weeks[i])],
        weekdays: [for (var i = 0; i < 7; i++) (wdLabels[i], rep.weekdays[i])],
        sections: [
          (l.rpCustomers, [(l.rpNew, '${rep.newCustomers}'), (l.rpReturning, '${rep.returning}'), (l.rpReturnRate, '${rep.returnRate}%')]),
          (l.rpStampsCoupons, [(l.rpStamps, '${rep.stamps}'), (l.rpIssued, '${rep.issued}'), (l.rpUsed, '${rep.used}')]),
          (l.rpRatings, [(l.rpAverage, rep.ratingCount == 0 ? '-' : rep.ratingAvg.toStringAsFixed(1)), (l.rpNewRatings, '${rep.ratingCount}'), (l.rpTransactions, '${rep.transactions}')]),
          (l.rpFixes, [(l.rpCorrected, '${rep.corrected}'), (l.rpCancelled, '${rep.cancelled}'), (l.rpUnchanged, '${rep.unchanged}')]),
        ],
        discountTitle: l.rpDiscountMonth,
        discounts: [for (final d in days) (DateFormat.E(loc).format(DateTime(2024, 1, 7 + d)), '${rest?.percentOn(d) ?? 0}%')],
      );
      final bytes = await buildOwnerReportPdf(data, theme: theme);
      await Printing.layoutPdf(name: 'tabetai-report-${m.year}-${m.month}.pdf', onLayout: (_) async => bytes);
    } catch (e) {
      if (context.mounted) msg.showSnackBar(SnackBar(content: Text(errorText(context, e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
