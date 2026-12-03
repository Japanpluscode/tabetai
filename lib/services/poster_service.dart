import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// What goes on the counter poster.
class PosterData {
  final String nameJa, nameEn, payload;
  final int percent, minPurchase;
  final List<String> dayNamesJa, dayNamesEn;
  final List<int> dayPercents; // one per day name; empty = every day has [percent]
  const PosterData({
    required this.nameJa,
    required this.nameEn,
    required this.payload,
    required this.percent,
    required this.minPurchase,
    required this.dayNamesJa,
    required this.dayNamesEn,
    this.dayPercents = const [],
  });
  bool get mixed => dayPercents.length == dayNamesJa.length && dayPercents.toSet().length > 1;
}

typedef PrintPoster = Future<void> Function(PosterData data);

/// A4 poster, always in Japanese and English (it is printed material, not app text).
/// [fonts] lets tests run without downloading the Japanese font.
Future<Uint8List> buildPoster(PosterData d, {pw.ThemeData? theme}) async {
  final doc = pw.Document(theme: theme);
  const pink = PdfColor.fromInt(0xFFE8197A);
  String yen(int v) => '¥${v.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',')}';
  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      build: (c) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.center, children: [
        pw.Text('Tabetai', style: const pw.TextStyle(fontSize: 34, fontWeight: pw.FontWeight.bold, color: pink)),
        pw.SizedBox(height: 18),
        pw.Text(d.nameJa, textAlign: pw.TextAlign.center, style: const pw.TextStyle(fontSize: 30, fontWeight: pw.FontWeight.bold)),
        if (d.nameEn.isNotEmpty) pw.Text(d.nameEn, textAlign: pw.TextAlign.center, style: const pw.TextStyle(fontSize: 18)),
        pw.SizedBox(height: 24),
        pw.Text(d.mixed ? 'QRコードを読み取って 最大${d.percent}% オフ' : 'QRコードを読み取って ${d.percent}% オフ', style: const pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: pink)),
        pw.Text(d.mixed ? 'Scan to get up to ${d.percent}% off' : 'Scan to get ${d.percent}% off', style: const pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: pink)),
        pw.SizedBox(height: 20),
        pw.Container(
          padding: const pw.EdgeInsets.all(16),
          decoration: pw.BoxDecoration(border: pw.Border.all(color: pink, width: 4), borderRadius: pw.BorderRadius.circular(16)),
          child: pw.BarcodeWidget(barcode: pw.Barcode.qrCode(errorCorrectLevel: pw.BarcodeQRCorrectionLevel.high), data: d.payload, width: 300, height: 300),
        ),
        pw.SizedBox(height: 22),
        pw.Text('割引日: ${[for (var i = 0; i < d.dayNamesJa.length; i++) d.mixed ? '${d.dayNamesJa[i]} ${d.dayPercents[i]}%' : d.dayNamesJa[i]].join(' / ')}   最低利用額 ${yen(d.minPurchase)}', style: const pw.TextStyle(fontSize: 16)),
        pw.Text('Discount days: ${[for (var i = 0; i < d.dayNamesEn.length; i++) d.mixed ? '${d.dayNamesEn[i]} ${d.dayPercents[i]}%' : d.dayNamesEn[i]].join(' / ')}   Minimum ${yen(d.minPurchase)}', style: const pw.TextStyle(fontSize: 14)),
        pw.SizedBox(height: 18),
        pw.Text('1. Tabetaiアプリを開き「スキャン」をタップ  /  Open Tabetai and tap Scan', style: const pw.TextStyle(fontSize: 13)),
        pw.Text('2. このQRコードを読み取る  /  Scan this QR code', style: const pw.TextStyle(fontSize: 13)),
        pw.Text('3. お会計を撮影  /  Take a photo of your bill', style: const pw.TextStyle(fontSize: 13)),
        pw.Spacer(),
        pw.Text('お店にいるときのみ利用できます。 / Works only while you are at the restaurant.', style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey700)),
      ]),
    ),
  );
  return doc.save();
}

/// Opens the print dialog, with a Japanese font (downloaded once from Google Fonts).
Future<void> printPoster(PosterData d) async {
  final theme = pw.ThemeData.withFont(base: await PdfGoogleFonts.notoSansJPRegular(), bold: await PdfGoogleFonts.notoSansJPBold());
  await Printing.layoutPdf(name: 'tabetai-qr-poster.pdf', onLayout: (_) => buildPoster(d, theme: theme));
}
