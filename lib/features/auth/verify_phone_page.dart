import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../services/notification_service.dart';
import '../../services/providers.dart';
import 'auth_pages.dart';

/// Attaches a verified phone number to the account (one phone = one account).
/// Forced (no way out) for people who paid; optional for people who only want to scan.
class VerifyPhonePage extends ConsumerStatefulWidget {
  const VerifyPhonePage({super.key});
  @override
  ConsumerState<VerifyPhonePage> createState() => _VerifyPhonePageState();
}

class _VerifyPhonePageState extends ConsumerState<VerifyPhonePage> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  bool _sent = false, _busy = false;
  String? _error;
  int _wait = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _phone.dispose();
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

  Future<void> _done(LinkResult r) async {
    if (!mounted) return;
    final l = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    if (r == LinkResult.switched) {
      // Their old account owns this number: we are signed in to it now. Bring the subscription over.
      messenger.showSnackBar(SnackBar(content: Text(l.existingAccountFound)));
      await ref.read(paywallServiceProvider).restore().catchError((_) {});
    } else {
      messenger.showSnackBar(SnackBar(content: Text(l.phoneVerified)));
    }
    await NotificationService.registerToken().catchError((_) {});
    if (mounted) context.go('/home');
  }

  Future<void> _send() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    await ref.read(authServiceProvider).sendCode(
      _phone.text,
      link: true,
      onAuto: _done,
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

  Future<void> _verify() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final r = await ref.read(authServiceProvider).linkPhone(_code.text.trim());
      await _done(r);
    } catch (e) {
      if (mounted) setState(() => _error = errorText(context, e is AppError ? e : AppError('GENERIC')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final forced = ref.watch(needsPhoneProvider);
    return PopScope(
      canPop: !forced,
      child: Scaffold(
        appBar: AppBar(title: Text(l.verifyPhoneTitle), automaticallyImplyLeading: !forced),
        body: SafeArea(
          child: ListView(padding: const EdgeInsets.all(24), children: [
            const Icon(Icons.phone_iphone, size: 56, color: T.orange),
            const SizedBox(height: 16),
            Text(forced ? l.verifyPhoneBody : l.verifyPhoneBodyScan, key: const Key('verifyBody')),
            const SizedBox(height: 24),
            TextField(
              key: const Key('verifyPhone'),
              controller: _phone,
              enabled: !_sent,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(labelText: l.phoneLabel, prefixText: '+81  ', border: const OutlineInputBorder()),
            ),
            if (_sent) ...[
              const SizedBox(height: 16),
              TextField(key: const Key('verifyCode'), controller: _code, keyboardType: TextInputType.number, maxLength: 6, decoration: InputDecoration(labelText: l.codeLabel, border: const OutlineInputBorder())),
            ],
            if (_error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_error!, key: const Key('verifyError'), style: const TextStyle(color: T.red))),
            const SizedBox(height: 16),
            ElevatedButton(
              key: const Key('verifyGo'),
              onPressed: _busy ? null : (_sent ? _verify : _send),
              child: _busy ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Text(_sent ? l.verify : l.sendCode),
            ),
            if (_sent) TextButton(key: const Key('verifyResend'), onPressed: _wait == 0 && !_busy ? _send : null, child: Text(_wait == 0 ? l.sendCode : l.resendIn(_wait))),
          ]),
        ),
      ),
    );
  }
}
