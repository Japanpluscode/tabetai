import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/errors.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../services/notification_service.dart';
import '../../services/providers.dart';

final authServiceProvider = Provider<AuthService>((_) => AuthService());

class SignInPage extends ConsumerStatefulWidget {
  const SignInPage({super.key});
  @override
  ConsumerState<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends ConsumerState<SignInPage> {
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

  Future<void> _send() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    await ref.read(authServiceProvider).sendCode(
      _phone.text,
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
      final exists = await ref.read(authServiceProvider).verify(_code.text.trim());
      if (!mounted) return;
      if (exists) {
        await NotificationService.registerToken();
        if (mounted) context.go('/home');
      } else {
        context.go('/register');
      }
    } catch (e) {
      if (mounted) setState(() => _error = errorText(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(24), children: [
          const SizedBox(height: 40),
          Text(l.appName, style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w900)),
          Text(l.signInBody),
          const SizedBox(height: 32),
          TextField(
            controller: _phone,
            enabled: !_sent,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(labelText: l.phoneLabel, prefixText: '+81  ', border: const OutlineInputBorder()),
          ),
          if (_sent) ...[
            const SizedBox(height: 16),
            TextField(
              controller: _code,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: InputDecoration(labelText: l.codeLabel, border: const OutlineInputBorder()),
            ),
          ],
          if (_error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_error!, style: const TextStyle(color: Colors.red))),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _busy ? null : (_sent ? _verify : _send),
            child: _busy ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Text(_sent ? l.verify : l.sendCode),
          ),
          if (_sent)
            TextButton(
              onPressed: _wait == 0 && !_busy ? _send : null,
              child: Text(_wait == 0 ? l.sendCode : l.resendIn(_wait)),
            ),
        ]),
      ),
    );
  }
}

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});
  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  bool _terms = false, _busy = false;
  String? _error;

  Future<void> _create() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authServiceProvider).signUp(_name.text.trim(), _email.text.trim(), ref.read(localeProvider).languageCode);
      await NotificationService.registerToken().catchError((_) {});
      if (mounted) context.go('/home');
    } catch (e) {
      if (mounted) setState(() => _error = errorText(context, e is AppError ? e : AppError('GENERIC')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final ok = _name.text.trim().isNotEmpty && _terms;
    return Scaffold(
      appBar: AppBar(title: Text(l.createAccount)),
      body: ListView(padding: const EdgeInsets.all(24), children: [
        TextField(key: const Key('regName'), controller: _name, onChanged: (_) => setState(() {}), decoration: InputDecoration(labelText: l.nameLabel, border: const OutlineInputBorder())),
        const SizedBox(height: 16),
        TextField(key: const Key('regEmail'), controller: _email, keyboardType: TextInputType.emailAddress, decoration: InputDecoration(labelText: l.emailLabel, border: const OutlineInputBorder())),
        CheckboxListTile(key: const Key('regTerms'), contentPadding: EdgeInsets.zero, value: _terms, onChanged: (v) => setState(() => _terms = v ?? false), title: Text(l.acceptTerms)),
        if (_error != null) Text(_error!, style: const TextStyle(color: Colors.red)),
        const SizedBox(height: 12),
        ElevatedButton(key: const Key('regCreate'), onPressed: ok && !_busy ? _create : null, child: Text(l.createAccount)),
        TextButton(key: const Key('regHaveAccount'), onPressed: () => context.go('/signin'), child: Text(l.haveAccount)),
      ]),
    );
  }
}
