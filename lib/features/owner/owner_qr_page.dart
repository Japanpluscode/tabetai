import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../services/owner_service.dart';
import '../../services/poster_service.dart';
import '../../services/providers.dart';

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
      ));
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
    return Scaffold(
      appBar: AppBar(title: Text(l.qrTitle)),
      body: ListView(padding: const EdgeInsets.all(24), children: [
        Center(
          child: _qr != null
              ? Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(12),
                  child: QrImageView(key: ValueKey(_qr!.payload), data: _qr!.payload, size: 280, backgroundColor: Colors.white),
                )
              : _error != null
                  ? Column(children: [
                      Text(errorText(context, _error!), key: const Key('qrError'), style: const TextStyle(color: T.red)),
                      TextButton(key: const Key('qrRetry'), onPressed: _load, child: Text(l.retry)),
                    ])
                  : const Padding(padding: EdgeInsets.all(48), child: CircularProgressIndicator()),
        ),
        const SizedBox(height: 16),
        Text(l.qrPrintTip, textAlign: TextAlign.center, style: const TextStyle(color: T.mute)),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          key: const Key('qrPrint'),
          onPressed: _qr == null || r == null || _busy ? null : _print,
          icon: const Icon(Icons.print_outlined),
          label: Text(l.qrPrintBtn),
        ),
        const SizedBox(height: 24),
        OutlinedButton(key: const Key('qrRegenerate'), onPressed: _qr == null || _busy ? null : _regenerate, child: Text(l.qrRegenerate)),
      ]),
    );
  }
}
