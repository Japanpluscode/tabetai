import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../services/providers.dart';
import 'auth_pages.dart';

/// A new phone for an account that has a verified phone number: an SMS code goes to THAT number
/// (blueprint: avoids sharing accounts). Nothing else works until it is confirmed.
class VerifyDevicePage extends ConsumerStatefulWidget {
  const VerifyDevicePage({super.key});
  @override
  ConsumerState<VerifyDevicePage> createState() => _VerifyDevicePageState();
}

class _VerifyDevicePageState extends ConsumerState<VerifyDevicePage> {
  final _code = TextEditingController();
  bool _sent = false, _busy = false;
  String? _error;
  int _wait = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  void _startWait() {
    _wait = 30;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _wait = _wait > 0 ? _wait - 1 : 0);
      if (_wait == 0) t.cancel();
    });
  }

  /// "+819012345678" -> "+81 ••••• 5678": enough to recognise, not enough to leak.
  static String mask(String phone) => phone.length <= 4 ? phone : '${phone.substring(0, phone.length > 6 ? 3 : 1)} ••••• ${phone.substring(phone.length - 4)}';

  Future<void> _send(String phone) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    await ref.read(authServiceProvider).sendCode(
      phone,
      onAuto: (_) => ref.read(authServiceProvider).confirmDevice().catchError((_) {}),
      onSent: () {
        if (!mounted) return;
        setState(() {
          _sent = true;
          _busy = false;
        });
        _startWait();
      },
      onError: (e) {
        if (!mounted) return;
        setState(() {
          _busy = false;
          _error = errorText(context, e);
        });
      },
    );
  }

  Future<void> _confirm() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authServiceProvider).confirmDeviceWithCode(_code.text.trim());
      // The router moves on by itself as soon as the account lists this phone as trusted.
    } catch (e) {
      if (mounted) setState(() => _error = errorText(context, e is AppError ? e : AppError('GENERIC')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final phone = ref.watch(userProvider).valueOrNull?.phone ?? '';
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(title: Text(l.verifyDeviceTitle), automaticallyImplyLeading: false),
        body: SafeArea(
          child: ListView(padding: const EdgeInsets.all(24), children: [
            const Icon(Icons.verified_user_outlined, size: 56, color: T.orange),
            const SizedBox(height: 16),
            Text(l.verifyDeviceBody(mask(phone)), key: const Key('deviceBody')),
            if (_sent) ...[
              const SizedBox(height: 24),
              TextField(key: const Key('deviceCode'), controller: _code, keyboardType: TextInputType.number, maxLength: 6, decoration: InputDecoration(labelText: l.codeLabel, border: const OutlineInputBorder())),
            ],
            if (_error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_error!, key: const Key('deviceError'), style: const TextStyle(color: T.red))),
            const SizedBox(height: 16),
            ElevatedButton(
              key: const Key('deviceGo'),
              onPressed: _busy || phone.isEmpty ? null : (_sent ? _confirm : () => _send(phone)),
              child: _busy ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Text(_sent ? l.verify : l.sendCode),
            ),
            if (_sent) TextButton(key: const Key('deviceResend'), onPressed: _wait == 0 && !_busy ? () => _send(phone) : null, child: Text(_wait == 0 ? l.sendCode : l.resendIn(_wait))),
            TextButton(key: const Key('deviceSignOut'), onPressed: () => ref.read(authServiceProvider).signOut(), child: Text(l.signOut)),
          ]),
        ),
      ),
    );
  }
}
