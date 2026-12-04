import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../models/models.dart';

const _pink = PdfColor.fromInt(0xFFE8197A);
const _pinkL = PdfColor.fromInt(0xFFFDE8F2);
const _ink = PdfColor.fromInt(0xFF2A1A22);
const _muted = PdfColor.fromInt(0xFF8A7280);
const _line = PdfColor.fromInt(0xFFEFE3EA);

String _yen(int n) => '¥${NumberFormat.decimalPattern('en').format(n)}';

/// The customer's monthly savings report as a clean A4 PDF.
Future<Uint8List> buildCustomerReportPdf({
  required String name,
  required int year,
  required int month,
  required List<Visit> visits,
  required String lang,
  pw.ThemeData? theme,
}) async {
  final ja = lang == 'ja';
  String t(String en, String jp) => ja ? jp : en;
  final jst = (DateTime d) => d.toUtc().add(const Duration(hours: 9));
  final sorted = [...visits]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  final saved = sorted.fold<int>(0, (a, v) => a + v.discountAmount);
  final spent = sorted.fold<int>(0, (a, v) => a + v.payable);
  final bill = sorted.fold<int>(0, (a, v) => a + v.billTotal);
  final avg = sorted.isEmpty ? 0 : (sorted.fold<int>(0, (a, v) => a + v.percent) / sorted.length).round();
  final byRest = <String, int>{};
  for (final v in sorted) {
    byRest[v.restaurantName] = (byRest[v.restaurantName] ?? 0) + v.discountAmount;
  }
  final top = byRest.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  final period = ja ? '$year年$month月' : DateFormat.yMMMM('en').format(DateTime(year, month));

  pw.Widget stat(String label, String value, {bool hi = false}) => pw.Expanded(
        child: pw.Container(
          padding: const pw.EdgeInsets.all(14),
          decoration: pw.BoxDecoration(color: hi ? _pink : _pinkL, borderRadius: pw.BorderRadius.circular(12)),
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.Text(label.toUpperCase(), style: pw.TextStyle(fontSize: 8, color: hi ? PdfColors.white : _muted, fontWeight: pw.FontWeight.bold, letterSpacing: .8)),
            pw.SizedBox(height: 6),
            pw.Text(value, style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: hi ? PdfColors.white : _ink)),
          ]),
        ),
      );
  pw.Widget cell(String s, {int flex = 1, bool bold = false, bool head = false, pw.TextAlign align = pw.TextAlign.left, PdfColor? color}) => pw.Expanded(
        flex: flex,
        child: pw.Text(s,
            textAlign: align,
            maxLines: 1,
            style: pw.TextStyle(fontSize: head ? 8 : 10, fontWeight: bold || head ? pw.FontWeight.bold : pw.FontWeight.normal, color: color ?? (head ? _muted : _ink))),
      );
  pw.Widget row(List<pw.Widget> c, {bool head = false}) => pw.Container(
        padding: const pw.EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: head ? _pink : _line, width: head ? 1.2 : .6))),
        child: pw.Row(children: c),
      );

  final doc = pw.Document(theme: theme, title: 'Tabetai $period', author: 'Tabetai');
  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.fromLTRB(36, 36, 36, 40),
    header: (c) => c.pageNumber == 1
        ? pw.SizedBox()
        : pw.Padding(padding: const pw.EdgeInsets.only(bottom: 10), child: pw.Text('Tabetai · $period', style: const pw.TextStyle(fontSize: 9, color: _muted))),
    footer: (c) => pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
      pw.Text('Tabetai - eat more, pay less', style: const pw.TextStyle(fontSize: 8, color: _muted)),
      pw.Text('${c.pageNumber} / ${c.pagesCount}', style: const pw.TextStyle(fontSize: 8, color: _muted)),
    ]),
    build: (_) => [
      pw.Container(
        padding: const pw.EdgeInsets.fromLTRB(22, 22, 22, 20),
        decoration: pw.BoxDecoration(color: _pinkL, borderRadius: pw.BorderRadius.circular(16), border: pw.Border.all(color: _pink, width: .8)),
        child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
          pw.Expanded(
            child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              pw.Text('TABETAI', style: pw.TextStyle(fontSize: 11, color: _pink, fontWeight: pw.FontWeight.bold, letterSpacing: 3)),
              pw.SizedBox(height: 8),
              pw.Text(t('Monthly savings report', '月間レポート'), style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: _ink)),
              pw.SizedBox(height: 4),
              pw.Text(name.isEmpty ? period : '$name  ·  $period', style: const pw.TextStyle(fontSize: 11, color: _muted)),
            ]),
          ),
          pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
            pw.Text(t('YOU SAVED', 'お得になった金額'), style: pw.TextStyle(fontSize: 8, color: _muted, fontWeight: pw.FontWeight.bold, letterSpacing: .8)),
            pw.Text(_yen(saved), style: pw.TextStyle(fontSize: 30, fontWeight: pw.FontWeight.bold, color: _pink)),
          ]),
        ]),
      ),
      pw.SizedBox(height: 14),
      pw.Row(children: [
        stat(t('Visits', '来店'), '${sorted.length}'),
        pw.SizedBox(width: 10),
        stat(t('Total bills', '会計合計'), _yen(bill)),
        pw.SizedBox(width: 10),
        stat(t('Paid', '支払い'), _yen(spent)),
        pw.SizedBox(width: 10),
        stat(t('Avg discount', '平均割引'), '$avg%', hi: true),
      ]),
      if (top.isNotEmpty) ...[
        pw.SizedBox(height: 22),
        pw.Text(t('Where you saved most', 'よく節約したお店'), style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: _ink)),
        pw.SizedBox(height: 6),
        for (final e in top.take(3))
          row([cell(e.key, flex: 5), cell(_yen(e.value), flex: 2, bold: true, align: pw.TextAlign.right, color: _pink)]),
      ],
      pw.SizedBox(height: 22),
      pw.Text(t('All visits', 'すべての来店'), style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: _ink)),
      pw.SizedBox(height: 6),
      row([
        cell(t('Date', '日付'), flex: 2, head: true),
        cell(t('Restaurant', 'お店'), flex: 5, head: true),
        cell('%', flex: 1, head: true, align: pw.TextAlign.right),
        cell(t('Bill', '会計'), flex: 2, head: true, align: pw.TextAlign.right),
        cell(t('Saved', 'お得'), flex: 2, head: true, align: pw.TextAlign.right),
      ], head: true),
      if (sorted.isEmpty)
        pw.Padding(padding: const pw.EdgeInsets.all(24), child: pw.Center(child: pw.Text(t('No visits this month.', 'この月の来店はありません。'), style: const pw.TextStyle(color: _muted)))),
      for (final v in sorted)
        row([
          cell(DateFormat('MMM d', lang).format(jst(v.createdAt)), flex: 2),
          cell(v.restaurantName, flex: 5, bold: true),
          cell('${v.percent}%', flex: 1, align: pw.TextAlign.right),
          cell(_yen(v.billTotal), flex: 2, align: pw.TextAlign.right),
          cell(_yen(v.discountAmount), flex: 2, bold: true, align: pw.TextAlign.right, color: _pink),
        ]),
    ],
  ));
  return doc.save();
}
