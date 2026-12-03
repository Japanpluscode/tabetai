import 'dart:typed_data';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../services/owner_service.dart';
import '../../services/poster_service.dart';
import '../../services/providers.dart';
import 'app_widgets.dart';

typedef SaveImage = Future<void> Function(Uint8List png, String name);

Future<void> shareImage(Uint8List png, String name) async {
  final dir = await getTemporaryDirectory();
  final f = File('${dir.path}/$name');
  await f.writeAsBytes(png);
  await SharePlus.instance.share(ShareParams(files: [XFile(f.path, mimeType: 'image/png')]));
}

final saveImageProvider = Provider<SaveImage>((_) => shareImage);

/// "Your restaurant QR code" bottom sheet (opened from the menu and from the profile page).
Future<void> showQrSheet(BuildContext context, String rid) => showOwnerSheet<void>(context, (_) => OwnerQrPage(rid: rid));

/// The restaurant's permanent QR (blueprint 7.7, changed): printed once and displayed at the counter.
/// Location, the bill photo and the daily limits are what keep it safe, not a changing code.
class OwnerQrPage extends ConsumerStatefulWidget {
  final String rid;
  const OwnerQrPage({super.key, required this.rid});
  @override
  ConsumerState<OwnerQrPage> createState() => _OwnerQrPageState();
}

class _OwnerQrPageState extends ConsumerState<OwnerQrPage> {
  QrInfo? _qr;
  Object? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final q = await ref.read(ownerServiceProvider).getQr(widget.rid);
      if (mounted) setState(() => _qr = q);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _print() async {
    final r = ref.read(restaurantProvider(widget.rid)).valueOrNull;
    final q = _qr;
    if (r == null || q == null) return;
    // The poster is always printed in Japanese and English, whatever language the app uses.
    const en = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    const jaFixed = ['日', '月', '火', '水', '木', '金', '土'];
    final days = [...r.discountDays]..sort();
    try {
      await ref.read(printPosterProvider)(PosterData(
        nameJa: r.nameJa,
        nameEn: r.nameEn,
        payload: q.payload,
        percent: r.percent,
        minPurchase: r.minPurchase,
        dayNamesJa: [for (final d in days) jaFixed[d % 7]],
        dayNamesEn: [for (final d in days) en[d % 7]],
        dayPercents: [for (final d in days) r.percentOn(d)],
      ));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText(context, e))));
    }
  }

  Future<void> _save() async {
    final q = _qr;
    if (q == null) return;
    try {
      final painter = QrPainter(data: q.payload, version: QrVersions.auto, eyeStyle: const QrEyeStyle(color: Colors.black, eyeShape: QrEyeShape.square), dataModuleStyle: const QrDataModuleStyle(color: Colors.black, dataModuleShape: QrDataModuleShape.square));
      final data = await painter.toImageData(1024, format: ui.ImageByteFormat.png);
      if (data == null) return;
      await ref.read(saveImageProvider)(data.buffer.asUint8List(), 'tabetai-qr.png');
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText(context, e))));
    }
  }

  Future<void> _regenerate() async {
    final l = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.qrRegenerate),
        content: Text(l.qrRegenerateWarn),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
          TextButton(key: const Key('regenConfirm'), onPressed: () => Navigator.pop(c, true), child: Text(l.confirm, style: const TextStyle(color: T.red))),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final q = await ref.read(ownerServiceProvider).regenerateQr(widget.rid);
      if (!mounted) return;
      setState(() => _qr = q);
      messenger.showSnackBar(SnackBar(content: Text(l.qrRegenerated)));
    } catch (e) {
      if (mounted) messenger.showSnackBar(SnackBar(content: Text(errorText(context, e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final r = ref.watch(restaurantProvider(widget.rid)).valueOrNull;
    return Material(
      color: Colors.white,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l.qrSheetTitle, textAlign: TextAlign.center, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900, letterSpacing: -.4)),
          const SizedBox(height: 4),
          Text(l.qrSheetSub, textAlign: TextAlign.center, style: const TextStyle(color: T.rMut, fontSize: 13.5)),
          const SizedBox(height: 18),
          Center(
            child: _qr != null
                ? Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: T.rLine, width: 2)),
                    child: QrImageView(key: ValueKey(_qr!.payload), data: _qr!.payload, size: 220, backgroundColor: Colors.white),
                  )
                : _error != null
                    ? Column(children: [
                        Text(errorText(context, _error!), key: const Key('qrError'), style: const TextStyle(color: T.red)),
                        TextButton(key: const Key('qrRetry'), onPressed: _load, child: Text(l.retry)),
                      ])
                    : const Padding(padding: EdgeInsets.all(48), child: CircularProgressIndicator()),
          ),
          const SizedBox(height: 18),
          Row(children: [
            Expanded(
              child: SizedBox(
                height: 52,
                child: TextButton(
                  key: const Key('qrSave'),
                  style: TextButton.styleFrom(backgroundColor: T.bg, foregroundColor: T.ink, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5)),
                  onPressed: _qr == null || _busy ? null : _save,
                  child: Text(l.qrSaveImage),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SizedBox(
                height: 52,
                child: ElevatedButton(
                  key: const Key('qrPrint'),
                  style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5)),
                  onPressed: _qr == null || r == null || _busy ? null : _print,
                  child: Text(l.qrPrintBtn),
                ),
              ),
            ),
          ]),
          TextButton(key: const Key('qrRegenerate'), onPressed: _qr == null || _busy ? null : _regenerate, child: Text(l.qrRegenerate, style: const TextStyle(color: T.rMut, fontWeight: FontWeight.w700, fontSize: 13))),
        ]),
      ),
    );
  }
}
