import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'report_pdf.dart';
import '../../services/providers.dart';
import '../restaurants/restaurant_card.dart';

/// Monthly Report: the user's discount history for one month.
class MonthlyReportPage extends ConsumerStatefulWidget {
  const MonthlyReportPage({super.key});
  @override
  ConsumerState<MonthlyReportPage> createState() => _MonthlyReportPageState();
}

class _MonthlyReportPageState extends ConsumerState<MonthlyReportPage> {
  late int _month = jstNow().month;
  late int _year = jstNow().year;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final lang = ref.watch(localeProvider).languageCode;
    final now = jstNow();
    final visits = ref.watch(visitsProvider).valueOrNull ?? const <Visit>[];
    final list = visits.where((v) {
      if (v.status == 'cancelled') return false;
      final j = v.createdAt.toUtc().add(const Duration(hours: 9));
      return j.year == _year && j.month == _month;
    }).toList();
    final years = {now.year, for (final v in visits) v.createdAt.toUtc().add(const Duration(hours: 9)).year}.toList()..sort((a, b) => b.compareTo(a));
    final maxMonth = _year == now.year ? now.month : 12;
    final saved = list.fold<int>(0, (a, v) => a + v.discountAmount);
    String short(int m) => DateFormat('MMM', lang).format(DateTime(_year, m));
    return Scaffold(
      backgroundColor: T.bg,
      body: ListView(padding: EdgeInsets.zero, children: [
        Container(
          decoration: const BoxDecoration(gradient: T.headerGradient),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: PageHeader(
                title: l.mrTitle,
                sub: l.mrSub,
                onBack: () => context.canPop() ? context.pop() : context.go('/home'),
                trailing: InkWell(
                  key: const Key('mrExport'),
                  onTap: _busy
                      ? null
                      : () async {
                          final messenger = ScaffoldMessenger.of(context);
                          setState(() => _busy = true);
                          try {
                            final theme = pw.ThemeData.withFont(base: await PdfGoogleFonts.notoSansJPRegular(), bold: await PdfGoogleFonts.notoSansJPBold());
                            final pdf = await buildCustomerReportPdf(
                                name: ref.read(userProvider).valueOrNull?.name ?? '', year: _year, month: _month, visits: list, lang: lang, theme: theme);
                            await Printing.layoutPdf(name: 'tabetai-report-$_year-$_month.pdf', onLayout: (_) async => pdf);
                          } catch (e) {
                            if (context.mounted) messenger.showSnackBar(SnackBar(content: Text(errorText(context, e))));
                          } finally {
                            if (mounted) setState(() => _busy = false);
                          }
                        },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: T.pink,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: const [BoxShadow(color: Color(0x52E8197A), blurRadius: 12, offset: Offset(0, 4))],
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.file_download_outlined, size: 18, color: Colors.white),
                      const SizedBox(width: 6),
                      Text(l.mrExport, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (years.length > 1)
          SizedBox(
            height: 50,
            child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.fromLTRB(16, 10, 16, 0), children: [
              for (final y in years)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    key: Key('year_$y'),
                    onTap: () => setState(() {
                      _year = y;
                      if (y == now.year && _month > now.month) _month = now.month;
                    }),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          color: y == _year ? T.ink : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: y == _year ? T.ink : T.border)),
                      child: Text('$y', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: y == _year ? Colors.white : T.ink)),
                    ),
                  ),
                ),
            ]),
          ),
        SizedBox(
          height: 56,
          child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), children: [
            for (var m = 1; m <= 12; m++)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: InkWell(
                  onTap: m > maxMonth ? null : () => setState(() => _month = m),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: m == _month ? T.pink : (m > maxMonth ? T.card2.withValues(alpha: .6) : T.card2),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: m == _month ? const [BoxShadow(color: Color(0x4DE8197A), blurRadius: 10, offset: Offset(0, 3))] : null,
                    ),
                    child: Text(short(m),
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: m == _month ? Colors.white : (m > maxMonth ? T.muted2 : T.ink))),
                  ),
                ),
              ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: Row(children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.mrSavedMonth, style: const TextStyle(fontSize: 10, color: T.muted, fontWeight: FontWeight.w800, letterSpacing: .8)),
                  Text(yen(saved), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: T.pink)),
                ]),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.mrVisits, style: const TextStyle(fontSize: 10, color: T.muted, fontWeight: FontWeight.w800, letterSpacing: .8)),
                  Text('${list.length}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
                ]),
              ),
            ),
          ]),
        ),
        for (final v in list)
          Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(v.restaurantName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                  const SizedBox(height: 2),
                  Text(DateFormat('MMM d', lang).format(v.createdAt.toUtc().add(const Duration(hours: 9))), style: const TextStyle(color: T.muted, fontSize: 12)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(color: T.pinkL, borderRadius: BorderRadius.circular(10), border: Border.all(color: T.pinkM)),
                    child: Text.rich(TextSpan(children: [
                      TextSpan(text: '${v.percent}% ', style: const TextStyle(color: T.pink, fontSize: 11, fontWeight: FontWeight.w800)),
                      TextSpan(text: l.rstOff, style: TextStyle(color: T.pink.withValues(alpha: .7), fontSize: 9.5, fontWeight: FontWeight.w700)),
                    ])),
                  ),
                ]),
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(yen(v.discountAmount), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: T.pink)),
                Text(l.mrDiscount, style: const TextStyle(fontSize: 11, color: T.muted)),
              ]),
            ]),
          ),
        const SizedBox(height: 24),
      ]),
    );
  }
}
