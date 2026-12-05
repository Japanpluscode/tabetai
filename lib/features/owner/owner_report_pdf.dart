import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

const _pink = PdfColor.fromInt(0xFFE8197A);
const _pinkL = PdfColor.fromInt(0xFFFDE8F2);
const _pinkM = PdfColor.fromInt(0xFFF4B1D3);
const _ink = PdfColor.fromInt(0xFF2A1A22);
const _muted = PdfColor.fromInt(0xFF8A7280);
const _line = PdfColor.fromInt(0xFFEFE3EA);

/// Plain data for the restaurant's monthly report PDF (already translated by the caller).
class OwnerPdfData {
  final String restaurant, title, period, generated;
  final List<(String, String)> kpis; // 4 big numbers
  final String weekTitle, weekdayTitle;
  final List<(String, int)> weeks, weekdays;
  final List<(String, List<(String, String)>)> sections; // title -> label/value rows
  final String discountTitle;
  final List<(String, String)> discounts; // day -> percent
  const OwnerPdfData({
    required this.restaurant, required this.title, required this.period, required this.generated, required this.kpis,
    required this.weekTitle, required this.weekdayTitle, required this.weeks, required this.weekdays,
    required this.sections, required this.discountTitle, required this.discounts,
  });
}

Future<Uint8List> buildOwnerReportPdf(OwnerPdfData d, {pw.ThemeData? theme}) {
  final doc = pw.Document(theme: theme, title: '${d.restaurant} ${d.period}', author: 'Tabetai');

  pw.Widget kpi((String, String) k) => pw.Expanded(
        child: pw.Container(
          margin: const pw.EdgeInsets.only(right: 8),
          padding: const pw.EdgeInsets.all(12),
          decoration: pw.BoxDecoration(color: _pinkL, borderRadius: pw.BorderRadius.circular(12)),
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.Text(k.$1.toUpperCase(), maxLines: 2, style: pw.TextStyle(fontSize: 7.5, color: _muted, fontWeight: pw.FontWeight.bold, letterSpacing: .6)),
            pw.SizedBox(height: 6),
            pw.Text(k.$2, style: pw.TextStyle(fontSize: 17, fontWeight: pw.FontWeight.bold, color: _ink)),
          ]),
        ),
      );

  pw.Widget chart(String title, List<(String, int)> vals) {
    final mx = vals.fold<int>(1, (a, b) => b.$2 > a ? b.$2 : a);
    return pw.Container(
      padding: const pw.EdgeInsets.all(14),
      decoration: pw.BoxDecoration(border: pw.Border.all(color: _line), borderRadius: pw.BorderRadius.circular(12)),
      child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Text(title, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: _ink)),
        pw.SizedBox(height: 10),
        pw.SizedBox(
          height: 90,
          child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
            for (final v in vals)
              pw.Expanded(
                child: pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 4),
                  child: pw.Column(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
                    pw.Text('${v.$2}', style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 2),
                    pw.Container(height: 3 + 58 * v.$2 / mx, decoration: pw.BoxDecoration(color: v.$2 == mx && mx > 0 ? _pink : _pinkM, borderRadius: pw.BorderRadius.circular(4))),
                    pw.SizedBox(height: 3),
                    pw.Text(v.$1, style: const pw.TextStyle(fontSize: 8, color: _muted)),
                  ]),
                ),
              ),
          ]),
        ),
      ]),
    );
  }

  pw.Widget section((String, List<(String, String)>) s) => pw.Container(
        margin: const pw.EdgeInsets.only(bottom: 10),
        padding: const pw.EdgeInsets.fromLTRB(14, 12, 14, 6),
        decoration: pw.BoxDecoration(border: pw.Border.all(color: _line), borderRadius: pw.BorderRadius.circular(12)),
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Text(s.$1, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: _pink)),
          pw.SizedBox(height: 6),
          for (final r in s.$2)
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(vertical: 5),
              decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: _line, width: .5))),
              child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                pw.Text(r.$1, style: const pw.TextStyle(fontSize: 10, color: _muted)),
                pw.Text(r.$2, style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: _ink)),
              ]),
            ),
        ]),
      );

  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.fromLTRB(36, 36, 36, 40),
    footer: (c) => pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
      pw.Text('Tabetai · ${d.generated}', style: const pw.TextStyle(fontSize: 8, color: _muted)),
      pw.Text('${c.pageNumber} / ${c.pagesCount}', style: const pw.TextStyle(fontSize: 8, color: _muted)),
    ]),
    build: (_) => [
      pw.Container(
        padding: const pw.EdgeInsets.fromLTRB(22, 22, 22, 20),
        decoration: pw.BoxDecoration(color: _pink, borderRadius: pw.BorderRadius.circular(16)),
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Text('TABETAI', style: pw.TextStyle(fontSize: 10, color: PdfColors.white, fontWeight: pw.FontWeight.bold, letterSpacing: 3)),
          pw.SizedBox(height: 10),
          pw.Text(d.title, style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
          pw.SizedBox(height: 4),
          pw.Text('${d.restaurant}  ·  ${d.period}', style: const pw.TextStyle(fontSize: 11, color: PdfColors.white)),
        ]),
      ),
      pw.SizedBox(height: 14),
      pw.Row(children: [for (final k in d.kpis) kpi(k)]),
      pw.SizedBox(height: 14),
      pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Expanded(child: chart(d.weekTitle, d.weeks)),
        pw.SizedBox(width: 10),
        pw.Expanded(flex: 2, child: chart(d.weekdayTitle, d.weekdays)),
      ]),
      pw.SizedBox(height: 14),
      for (final s in d.sections) section(s),
      if (d.discounts.isNotEmpty)
        pw.Container(
          padding: const pw.EdgeInsets.all(14),
          decoration: pw.BoxDecoration(color: _pinkL, borderRadius: pw.BorderRadius.circular(12)),
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.Text(d.discountTitle, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: _pink)),
            pw.SizedBox(height: 8),
            pw.Wrap(spacing: 8, runSpacing: 6, children: [
              for (final x in d.discounts)
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: pw.BoxDecoration(color: PdfColors.white, borderRadius: pw.BorderRadius.circular(10)),
                  child: pw.Text('${x.$1}  ${x.$2}', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: _pink)),
                ),
            ]),
          ]),
        ),
    ],
  ));
  return doc.save();
}
