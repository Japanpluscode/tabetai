import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screen_brightness/screen_brightness.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../services/owner_service.dart';
import '../../services/providers.dart';

/// Full-screen rotating QR (blueprint 7.7). A new payload is fetched shortly before the slot ends
/// (slots last 60 s). A static printed QR is never accepted by the server.
class OwnerQrPage extends ConsumerStatefulWidget {
  final String rid;
  const OwnerQrPage({super.key, required this.rid});
  @override
  ConsumerState<OwnerQrPage> createState() => _OwnerQrPageState();
}

class _OwnerQrPageState extends ConsumerState<OwnerQrPage> {
  QrSlot? _slot;
  Object? _error;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable().catchError((_) {});
    ScreenBrightness().setScreenBrightness(1.0).catchError((_) {});
    _refresh();
  }

  Future<void> _refresh() async {
    try {
      final s = await ref.read(ownerServiceProvider).rotateQrSlot(widget.rid);
      if (!mounted) return;
      setState(() {
        _slot = s;
        _error = null;
      });
      final wait = s.validUntil.difference(DateTime.now()) - const Duration(seconds: 5);
      _schedule(wait < const Duration(seconds: 1) ? const Duration(seconds: 1) : wait);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e);
      _schedule(const Duration(seconds: 5)); // keep trying
    }
  }

  void _schedule(Duration d) {
    _timer?.cancel();
    _timer = Timer(d, _refresh);
  }

  @override
  void dispose() {
    _timer?.cancel();
    WakelockPlus.disable().catchError((_) {});
    ScreenBrightness().resetScreenBrightness().catchError((_) {});
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: Text(l.qrTitle), backgroundColor: Colors.white),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            if (_slot != null)
              QrImageView(key: ValueKey(_slot!.payload), data: _slot!.payload, size: 300, backgroundColor: Colors.white)
            else if (_error != null)
              Text(errorText(context, _error!), key: const Key('qrError'), style: const TextStyle(color: T.red))
            else
              const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(l.qrHint, textAlign: TextAlign.center, style: const TextStyle(color: T.mute)),
          ]),
        ),
      ),
    );
  }
}
