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

final authServiceProvider = Provider<AuthService>((_) => AuthService());

/// "Continue with Google / Apple". The router moves on by itself: home if the profile exists, sign-up if not.
class SocialButtons extends ConsumerStatefulWidget {
  const SocialButtons({super.key});
  @override
  ConsumerState<SocialButtons> createState() => _SocialButtonsState();
}

class _SocialButtonsState extends ConsumerState<SocialButtons> {
  bool _busy = false;
  String? _error;

  Future<void> _go(Future<void> Function() f) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await f();
      await NotificationService.registerToken().catchError((_) {});
    } catch (e) {
      // Closing the Google/Apple window is not an error.
      if (mounted && !(e is AppError && e.code == 'CANCELLED')) setState(() => _error = errorText(context, e is AppError ? e : AppError('GENERIC')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final auth = ref.read(authServiceProvider);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      OutlinedButton.icon(key: const Key('googleBtn'), onPressed: _busy ? null : () => _go(auth.signInWithGoogle), icon: const Icon(Icons.g_mobiledata, size: 28), label: Text(l.continueGoogle)),
      const SizedBox(height: 8),
      OutlinedButton.icon(key: const Key('appleBtn'), onPressed: _busy ? null : () => _go(auth.signInWithApple), icon: const Icon(Icons.apple), label: Text(l.continueApple)),
      if (_error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_error!, key: const Key('socialError'), style: const TextStyle(color: T.error))),
    ]);
  }
}

class OrDivider extends StatelessWidget {
  final String text;
  const OrDivider(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(children: [const Expanded(child: Divider()), Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text(text)), const Expanded(child: Divider())]),
      );
}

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

  Future<void> _verify() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final exists = await ref.read(authServiceProvider).verify(_code.text.trim());
      if (!mounted) return;
      if (exists) {
        // They just proved the number by SMS, so this phone is trusted (no second code).
        await ref.read(authServiceProvider).confirmDevice().catchError((_) {});
        await NotificationService.registerToken().catchError((_) {});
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
          const SizedBox(height: 24),
          Text(l.signInTitle, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, letterSpacing: -.8)),
          const SizedBox(height: 8),
          Text(l.signInBody, style: const TextStyle(color: T.muted, fontSize: 14)),
          const SizedBox(height: 24),
          const SocialButtons(),
          const OrDivider('·'),
          Text(l.signInEmail, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          const _EmailLogin(),
          const OrDivider('·'),
          Text(l.signInPhoneTitle, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          TextField(
            key: const Key('signInPhone'),
            controller: _phone,
            enabled: !_sent,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(labelText: l.phoneLabel, prefixText: '+81  ', border: const OutlineInputBorder()),
          ),
          if (_sent) ...[
            const SizedBox(height: 16),
            TextField(
              key: const Key('signInCode'),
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

/// Email and password sign-in for accounts that have one.
class _EmailLogin extends ConsumerStatefulWidget {
  const _EmailLogin();
  @override
  ConsumerState<_EmailLogin> createState() => _EmailLoginState();
}

class _EmailLoginState extends ConsumerState<_EmailLogin> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _busy = false;
  String? _msg;
  bool _isError = true;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() {
      _busy = true;
      _msg = null;
    });
    try {
      await ref.read(authServiceProvider).signInWithEmail(_email.text, _pass.text);
      await NotificationService.registerToken().catchError((_) {});
    } catch (e) {
      if (mounted) {
        setState(() {
          _isError = true;
          _msg = errorText(context, e is AppError ? e : AppError('GENERIC'));
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reset() async {
    final l = AppLocalizations.of(context)!;
    if (_email.text.trim().isEmpty) {
      setState(() {
        _isError = true;
        _msg = l.enterEmailFirst;
      });
      return;
    }
    try {
      await ref.read(authServiceProvider).sendPasswordReset(_email.text);
      if (mounted) {
        setState(() {
          _isError = false;
          _msg = l.resetSent;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isError = true;
          _msg = errorText(context, e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      TextField(key: const Key('loginEmail'), controller: _email, keyboardType: TextInputType.emailAddress, autofillHints: const [AutofillHints.email], decoration: InputDecoration(labelText: l.emailLabel, border: const OutlineInputBorder())),
      const SizedBox(height: 12),
      TextField(key: const Key('loginPassword'), controller: _pass, obscureText: true, autofillHints: const [AutofillHints.password], decoration: InputDecoration(labelText: l.passwordLabel, border: const OutlineInputBorder())),
      if (_msg != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_msg!, key: const Key('emailMsg'), style: TextStyle(color: _isError ? Colors.red : Colors.green))),
      const SizedBox(height: 12),
      ElevatedButton(key: const Key('loginEmailBtn'), onPressed: _busy ? null : _login, child: Text(l.signInTitle)),
      TextButton(key: const Key('forgotBtn'), onPressed: _busy ? null : _reset, child: Text(l.forgotPassword)),
    ]);
  }
}

class RegisterPage extends ConsumerStatefulWidget {
  final bool owner;
  const RegisterPage({super.key, this.owner = false});
  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

final _emailOk = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _terms = false, _busy = false;
  String? _error;
  // Already signed in (Google, Apple or SMS) and only finishing the profile: no password needed.
  late final bool _signedIn = ref.read(authServiceProvider).isSignedIn;

  @override
  void initState() {
    super.initState();
    // Arrived through Google / Apple: they already gave a name and email.
    final auth = ref.read(authServiceProvider);
    _name.text = auth.currentName ?? '';
    _email.text = auth.currentEmail ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authServiceProvider).signUp(_name.text.trim(), _email.text.trim(), _pass.text, ref.read(localeProvider).languageCode);
      await NotificationService.registerToken().catchError((_) {});
      if (mounted) context.go(widget.owner ? '/owner/register' : '/setup');
    } catch (e) {
      // The profile already exists (an earlier attempt worked): there is nothing left to create.
      if (e is AppError && e.code == 'ALREADY_REGISTERED' && ref.read(authServiceProvider).isSignedIn) {
        if (mounted) context.go('/home');
        return;
      }
      if (mounted) setState(() => _error = errorText(context, e is AppError ? e : AppError('GENERIC')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final emailGood = _emailOk.hasMatch(_email.text.trim());
    final ok = _name.text.trim().isNotEmpty && _terms && (_signedIn || (emailGood && _pass.text.length >= 6));
    return Scaffold(
      backgroundColor: T.bg,
      body: SafeArea(child: ListView(padding: const EdgeInsets.all(24), children: [
        Row(children: [
          for (var i = 0; i < 4; i++)
            Expanded(child: Container(height: 4, margin: EdgeInsets.only(right: i < 3 ? 6 : 0), decoration: BoxDecoration(color: i == 0 ? T.pink : T.dotOff, borderRadius: BorderRadius.circular(2)))),
        ]),
        const SizedBox(height: 10),
        Text('${l.stepOf(1, 4)} · ${l.stepAccount}', style: const TextStyle(fontSize: 11, color: T.muted, fontWeight: FontWeight.w800, letterSpacing: 1)),
        const SizedBox(height: 14),
        Text(l.createAccount, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, letterSpacing: -.8)),
        const SizedBox(height: 16),
        if (!_signedIn) ...[const SocialButtons(), OrDivider(l.signUpOr)],
        TextField(key: const Key('regName'), controller: _name, onChanged: (_) => setState(() {}), decoration: InputDecoration(labelText: l.nameLabel, border: const OutlineInputBorder())),
        const SizedBox(height: 16),
        TextField(
          key: const Key('regEmail'),
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(labelText: l.emailLabel, border: const OutlineInputBorder(), errorText: !_signedIn && _email.text.isNotEmpty && !emailGood ? l.emailRequired : null),
        ),
        if (!_signedIn) ...[
          const SizedBox(height: 16),
          TextField(key: const Key('regPassword'), controller: _pass, obscureText: true, onChanged: (_) => setState(() {}), decoration: InputDecoration(labelText: l.passwordLabel, helperText: l.passwordHint, border: const OutlineInputBorder())),
        ],
        CheckboxListTile(key: const Key('regTerms'), contentPadding: EdgeInsets.zero, value: _terms, onChanged: (v) => setState(() => _terms = v ?? false), title: Text(l.acceptTerms)),
        if (_error != null) Text(_error!, key: const Key('regError'), style: const TextStyle(color: Colors.red)),
        const SizedBox(height: 12),
        ElevatedButton(key: const Key('regCreate'), onPressed: ok && !_busy ? _create : null, child: Text(l.createAccount)),
        TextButton(key: const Key('regHaveAccount'), onPressed: () => context.go('/signin'), child: Text(l.haveAccount)),
      ])),
    );
  }
}
