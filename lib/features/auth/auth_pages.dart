import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/router.dart' show signupRoute;
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../services/notification_service.dart';
import '../../services/providers.dart';
import 'auth_widgets.dart';

final authServiceProvider = Provider<AuthService>((_) => AuthService());

/// "Google" / "Apple" buttons side by side. The router moves on by itself: home if the profile exists, sign-up if not.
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
    ButtonStyle st() => OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: T.ink,
          side: BorderSide.none,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(child: OutlinedButton(key: const Key('googleBtn'), style: st(), onPressed: _busy ? null : () => _go(auth.signInWithGoogle), child: Text(l.socGoogle))),
        const SizedBox(width: 12),
        Expanded(child: OutlinedButton(key: const Key('appleBtn'), style: st(), onPressed: _busy ? null : () => _go(auth.signInWithApple), child: Text(l.socApple))),
      ]),
      if (_error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_error!, key: const Key('socialError'), style: const TextStyle(color: T.error))),
    ]);
  }
}

class OrDivider extends StatelessWidget {
  final String text;
  const OrDivider(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Row(children: [
          const Expanded(child: Divider(height: 1, color: T.border)),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 14), child: Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: T.muted))),
          const Expanded(child: Divider(height: 1, color: T.border)),
        ]),
      );
}

final _emailOk = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
final _phoneOk = RegExp(r'^(\+81|0)\d{9,10}$');
bool _isPhone(String s) => _phoneOk.hasMatch(s.replaceAll(RegExp(r'[\s-]'), ''));

/// Log in with email + password, or with a mobile number (a code is sent by SMS), or with Google / Apple.
class SignInPage extends ConsumerStatefulWidget {
  const SignInPage({super.key});
  @override
  ConsumerState<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends ConsumerState<SignInPage> {
  final _id = TextEditingController();
  final _pass = TextEditingController();
  final _code = TextEditingController();
  bool _sent = false, _busy = false, _tried = false, _isError = true;
  String? _msg;
  int _wait = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _id.dispose();
    _pass.dispose();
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

  void _fail(Object e) {
    if (!mounted) return;
    setState(() {
      _busy = false;
      _isError = true;
      _msg = errorText(context, e is AppError ? e : AppError('GENERIC'));
    });
  }

  Future<void> _send() async {
    setState(() {
      _busy = true;
      _msg = null;
    });
    await ref.read(authServiceProvider).sendCode(
      _id.text.trim(),
      onAuto: (_) => ref.read(authServiceProvider).confirmDevice().catchError((_) {}),
      onSent: () {
        if (!mounted) return;
        setState(() {
          _sent = true;
          _busy = false;
        });
        _startWait();
      },
      onError: _fail,
    );
  }

  Future<void> _verify() async {
    setState(() {
      _busy = true;
      _msg = null;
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
      _fail(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _loginEmail() async {
    setState(() {
      _busy = true;
      _msg = null;
    });
    try {
      await ref.read(authServiceProvider).signInWithEmail(_id.text, _pass.text);
      await NotificationService.registerToken().catchError((_) {});
    } catch (e) {
      _fail(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _submit() {
    if (_sent) {
      unawaited(_verify());
      return;
    }
    final id = _id.text.trim();
    final phone = _isPhone(id), mail = _emailOk.hasMatch(id);
    setState(() => _tried = true);
    if (!phone && !mail) return;
    if (phone) {
      unawaited(_send());
      return;
    }
    if (_pass.text.isEmpty) return;
    unawaited(_loginEmail());
  }

  Future<void> _reset() async {
    final l = AppLocalizations.of(context)!;
    if (!_emailOk.hasMatch(_id.text.trim())) {
      setState(() {
        _isError = true;
        _msg = l.enterEmailFirst;
      });
      return;
    }
    try {
      await ref.read(authServiceProvider).sendPasswordReset(_id.text);
      if (mounted) {
        setState(() {
          _isError = false;
          _msg = l.resetSent;
        });
      }
    } catch (e) {
      _fail(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final id = _id.text.trim();
    final phone = _isPhone(id), mail = _emailOk.hasMatch(id);
    final idErr = _tried && !phone && !mail ? l.errLoginId : null;
    final passErr = _tried && !phone && _pass.text.isEmpty ? l.errLoginPass : null;
    return Scaffold(
      backgroundColor: T.bg,
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(20, 16, 20, 20), children: [
              Align(alignment: Alignment.centerLeft, child: BackChip(onTap: () => context.canPop() ? context.pop() : context.go('/welcome'))),
              const SizedBox(height: 26),
              Text(l.loginTitle, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -.8)),
              const SizedBox(height: 10),
              Text(l.loginSub, style: const TextStyle(color: T.muted, fontSize: 14, height: 1.4)),
              const SizedBox(height: 20),
              const SocialButtons(),
              OrDivider(l.loginOrEmail),
              AuthField(
                fieldKey: const Key('loginEmail'),
                label: l.loginIdLabel,
                hint: l.loginIdHint,
                controller: _id,
                enabled: !_sent,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                error: idErr,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 14),
              if (_sent)
                AuthField(fieldKey: const Key('signInCode'), label: l.codeLabel, hint: '123456', controller: _code, keyboardType: TextInputType.number, onChanged: (_) => setState(() {}))
              else
                AuthField(
                  fieldKey: const Key('loginPassword'),
                  label: l.passwordLabel,
                  hint: l.loginPassHint,
                  controller: _pass,
                  password: true,
                  autofillHints: const [AutofillHints.password],
                  error: passErr,
                  onChanged: (_) => setState(() {}),
                ),
              if (_msg != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(_msg!, key: const Key('emailMsg'), style: TextStyle(color: _isError ? T.error : T.green, fontSize: 13, fontWeight: FontWeight.w600))),
              Align(
                alignment: Alignment.centerRight,
                child: _sent
                    ? TextButton(onPressed: _wait == 0 && !_busy ? _send : null, child: Text(_wait == 0 ? l.sendCode : l.resendIn(_wait), style: const TextStyle(fontWeight: FontWeight.w900)))
                    : TextButton(key: const Key('forgotBtn'), onPressed: _busy ? null : _reset, child: Text(l.forgotPassword, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5))),
              ),
            ]),
          ),
          AuthBottom(
            buttonKey: const Key('loginEmailBtn'),
            label: _sent ? l.verify : l.wlLogin,
            busy: _busy,
            onTap: _submit,
            below: AuthSwitchLine(key: const Key('loginCreate'), text: l.loginNew, link: l.loginCreate, onTap: () => context.go('/register')),
          ),
        ]),
      ),
    );
  }
}

/// At least 8 characters, with a capital letter and a symbol.
bool passwordOk(String p) => p.length >= 8 && RegExp(r'[A-Z]').hasMatch(p) && RegExp(r'[^A-Za-z0-9\s]').hasMatch(p);

class RegisterPage extends ConsumerStatefulWidget {
  final bool owner;
  const RegisterPage({super.key, this.owner = false});
  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();
  final _taps = <TapGestureRecognizer>[];
  final _scroll = ScrollController();
  final _nameKey = GlobalKey(), _emailKey = GlobalKey(), _passKey = GlobalKey(), _pass2Key = GlobalKey(), _termsKey = GlobalKey();
  bool _terms = false, _busy = false, _tried = false;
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
    for (final t in _taps) {
      t.dispose();
    }
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    _pass2.dispose();
    _scroll.dispose();
    super.dispose();
  }

  bool get _passMatch => _pass.text == _pass2.text;

  /// Brings the first field with a problem into view, so the error is never hidden below the fold.
  void _showFirstProblem(bool emailGood) {
    final order = <(bool, GlobalKey)>[
      (_name.text.trim().isEmpty, _nameKey),
      (_signedIn ? _email.text.trim().isNotEmpty && !emailGood : !emailGood, _emailKey),
      if (!_signedIn) (!passwordOk(_pass.text), _passKey),
      if (!_signedIn) (_pass2.text.isEmpty || !_passMatch, _pass2Key),
      (!_terms, _termsKey),
    ];
    for (final p in order) {
      if (p.$1 && p.$2.currentContext != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final c = p.$2.currentContext;
          if (c != null) Scrollable.ensureVisible(c, duration: const Duration(milliseconds: 250), alignment: .1);
        });
        return;
      }
    }
  }

  Future<void> _create() async {
    final emailGood = _emailOk.hasMatch(_email.text.trim());
    final good = _name.text.trim().isNotEmpty && _terms && (_signedIn ? (_email.text.trim().isEmpty || emailGood) : (emailGood && passwordOk(_pass.text) && _pass2.text.isNotEmpty && _passMatch));
    setState(() => _tried = true);
    if (!good) {
      _showFirstProblem(emailGood);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final target = widget.owner ? '/owner/register' : '/setup';
    signupRoute = target; // keeps the router from sending the new account back or to Home while the profile appears
    try {
      await ref.read(authServiceProvider).signUp(_name.text.trim(), _email.text.trim(), _pass.text, ref.read(localeProvider).languageCode);
      await NotificationService.registerToken().catchError((_) {});
      if (mounted) context.go(target);
      signupRoute = null;
    } catch (e) {
      signupRoute = null;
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

  List<InlineSpan> _agree(String s) {
    final parts = s.split('**');
    return [
      for (var i = 0; i < parts.length; i++)
        if (parts[i].isNotEmpty)
          if (i.isOdd)
            TextSpan(
              text: parts[i],
              style: const TextStyle(color: T.pink, fontWeight: FontWeight.w900),
              recognizer: (TapGestureRecognizer()..onTap = () => context.push(i == 1 ? '/terms' : '/privacy')).also(_taps.add),
            )
          else
            TextSpan(text: parts[i]),
    ];
  }

  Widget _check(Key? key, bool v, VoidCallback tap) => GestureDetector(
        key: key,
        behavior: HitTestBehavior.opaque,
        onTap: tap,
        child: Container(
          width: 22,
          height: 22,
          margin: const EdgeInsets.only(top: 1),
          decoration: BoxDecoration(color: v ? T.pink : Colors.white, borderRadius: BorderRadius.circular(6), border: Border.all(color: v ? T.pink : const Color(0xFFC9BFC6), width: 1.5)),
          child: v ? const Icon(Icons.check_rounded, size: 16, color: Colors.white) : null,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    for (final t in _taps) {
      t.dispose();
    }
    _taps.clear();
    final emailGood = _emailOk.hasMatch(_email.text.trim());
    final emailBad = _signedIn ? _email.text.trim().isNotEmpty && !emailGood : !emailGood;
    return Scaffold(
      backgroundColor: T.bg,
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: SingleChildScrollView(controller: _scroll, padding: const EdgeInsets.fromLTRB(20, 16, 20, 20), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              StepBar(step: 1, total: 5, onBack: () => context.canPop() ? context.pop() : context.go('/welcome')),
              const SizedBox(height: 22),
              StepLabel('${l.stepOf(1, 5)} · ${l.stepAccount}'),
              const SizedBox(height: 14),
              Text(l.createAccount, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -.8)),
              const SizedBox(height: 10),
              Text(l.suSub, style: const TextStyle(color: T.muted, fontSize: 14, height: 1.4)),
              const SizedBox(height: 20),
              if (!_signedIn) ...[const SocialButtons(), OrDivider(l.loginOrEmail)],
              KeyedSubtree(key: _nameKey, child: AuthField(fieldKey: const Key('regName'), label: l.suName, hint: Localizations.localeOf(context).languageCode == 'ja' ? '田中 春人' : 'Haruto Tanaka', controller: _name, onChanged: (_) => setState(() {}), error: _tried && _name.text.trim().isEmpty ? l.errName : null)),
              const SizedBox(height: 14),
              KeyedSubtree(key: _emailKey, child: AuthField(fieldKey: const Key('regEmail'), label: l.suEmail, hint: 'you@email.com', controller: _email, keyboardType: TextInputType.emailAddress, onChanged: (_) => setState(() {}), error: _tried && emailBad ? l.errEmail : null)),
              if (!_signedIn) ...[
                const SizedBox(height: 14),
                KeyedSubtree(key: _passKey, child: AuthField(fieldKey: const Key('regPassword'), label: l.suPass, hint: l.suPassHint, controller: _pass, password: true, onChanged: (_) => setState(() {}), error: _tried && !passwordOk(_pass.text) ? l.errPass : null)),
                Padding(
                  key: const Key('pwRules'),
                  padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                  child: Column(children: [
                    for (final r in [
                      (l.pwRule8, _pass.text.length >= 8),
                      (l.pwRuleCap, RegExp(r'[A-Z]').hasMatch(_pass.text)),
                      (l.pwRuleSym, RegExp(r'[^A-Za-z0-9\s]').hasMatch(_pass.text)),
                    ])
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(children: [
                          Icon(r.$2 ? Icons.check_circle_rounded : Icons.radio_button_unchecked, size: 16, color: r.$2 ? T.green : T.muted2),
                          const SizedBox(width: 8),
                          Expanded(child: Text(r.$1, style: TextStyle(fontSize: 12.5, color: r.$2 ? T.green : T.muted, fontWeight: FontWeight.w600))),
                        ]),
                      ),
                  ]),
                ),
                const SizedBox(height: 14),
                KeyedSubtree(
                  key: _pass2Key,
                  child: AuthField(
                    fieldKey: const Key('regPassword2'),
                    label: l.suPass2,
                    hint: l.suPass2Hint,
                    controller: _pass2,
                    password: true,
                    onChanged: (_) => setState(() {}),
                    error: _tried && _pass2.text.isEmpty ? l.errPass2Empty : (_pass2.text.isNotEmpty && !_passMatch && (_tried || _pass2.text.length >= _pass.text.length) ? l.errPassMatch : null),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              Row(key: _termsKey, crossAxisAlignment: CrossAxisAlignment.start, children: [
                _check(const Key('regTerms'), _terms, () => setState(() => _terms = !_terms)),
                const SizedBox(width: 12),
                Expanded(child: Text.rich(TextSpan(children: _agree(l.suAgree)), style: const TextStyle(fontSize: 14, height: 1.4, color: T.ink))),
              ]),
              if (_tried && !_terms) Padding(padding: const EdgeInsets.only(top: 6, left: 34), child: Text(l.errTerms, key: const Key('termsError'), style: const TextStyle(color: T.error, fontSize: 12, fontWeight: FontWeight.w600))),
              if (_error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(_error!, key: const Key('regError'), style: const TextStyle(color: T.error, fontSize: 13, fontWeight: FontWeight.w600))),
            ])),
          ),
          AuthBottom(
            buttonKey: const Key('regCreate'),
            label: l.createAccount,
            busy: _busy,
            onTap: _create,
            below: AuthSwitchLine(linkKey: const Key('regHaveAccount'), text: l.wlHave, link: l.wlLogin, onTap: () => context.go('/signin')),
          ),
        ]),
      ),
    );
  }
}

extension _Also<T> on T {
  T also(void Function(T) f) {
    f(this);
    return this;
  }
}
