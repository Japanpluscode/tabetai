import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/router.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';

/// Marketing carousel shown before sign-up: 5 slides, swipe or Next, Skip jumps to the last slide.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});
  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _c = PageController();
  int _i = 0;
  static const _count = 5;

  Future<void> _signUp() async {
    await setOnboardingDone();
    if (mounted) context.go('/register');
  }

  void _goTo(int i) => _c.animateToPage(i, duration: const Duration(milliseconds: 280), curve: Curves.easeOut);

  /// "Discounts on the **days that fit you**" -> pink emphasis on the marked words.
  List<TextSpan> _headline(String s) {
    final parts = s.split('**');
    return [
      for (var i = 0; i < parts.length; i++)
        if (parts[i].isNotEmpty) TextSpan(text: parts[i], style: TextStyle(color: i.isOdd ? T.pink : T.ink)),
    ];
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final kick = [l.bk1, l.bk2, l.bk3, l.bk4, l.bk5];
    final head = [l.bh1, l.bh2, l.bh3, l.bh4, l.bh5];
    final body = [l.bp1, l.bp2, l.bp3, l.bp4, l.bp5];
    final last = _i == _count - 1;
    return Scaffold(
      backgroundColor: T.bg,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 12, 0),
            child: SizedBox(
              height: 44,
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('tabetai', style: logoStyle(size: 24)),
                if (!last)
                  TextButton(
                    key: const Key('skip'),
                    onPressed: () => _goTo(_count - 1),
                    style: TextButton.styleFrom(foregroundColor: T.muted, textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                    child: Text(l.skip),
                  ),
              ]),
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _c,
              itemCount: _count,
              onPageChanged: (i) => setState(() => _i = i),
              itemBuilder: (_, i) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Image.asset(
                    'assets/illustrations/customer_benefit_${i + 1}.jpg',
                    width: double.infinity,
                    fit: BoxFit.fitWidth,
                    errorBuilder: (_, __, ___) => Container(height: 240, decoration: BoxDecoration(color: T.pinkDim, borderRadius: BorderRadius.circular(28))),
                  ),
                  const SizedBox(height: 26),
                  Text(kick[i], style: const TextStyle(color: T.pink, fontSize: 12.5, fontWeight: FontWeight.w900, letterSpacing: 1.6)),
                  const SizedBox(height: 10),
                  Text.rich(
                    TextSpan(children: _headline(head[i])),
                    style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, letterSpacing: -1.2, height: 1.08),
                  ),
                  const SizedBox(height: 14),
                  Text(body[i], style: const TextStyle(color: T.muted, fontSize: 17, height: 1.4)),
                ]),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 18),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var i = 0; i < _count; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: i == _i ? 30 : 9,
                  height: 9,
                  decoration: BoxDecoration(color: i == _i ? T.pink : T.dotOff, borderRadius: BorderRadius.circular(8)),
                ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
            child: SizedBox(
              width: double.infinity,
              height: 58,
              child: ElevatedButton(
                key: const Key('onbPrimary'),
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(29)),
                  elevation: 8,
                  shadowColor: const Color(0x66E8197A),
                  textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                onPressed: last ? _signUp : () => _goTo(_i + 1),
                child: Text(last ? l.bCreate : l.next),
              ),
            ),
          ),
          if (last) ...[
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: InkWell(
                key: const Key('haveAccount'),
                onTap: () async {
                  await setOnboardingDone();
                  if (context.mounted) context.go('/signin');
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text.rich(
                    TextSpan(children: [
                      TextSpan(text: '${l.bHaveAcct} ', style: const TextStyle(color: T.muted)),
                      TextSpan(text: l.bLogIn, style: const TextStyle(color: T.pink)),
                    ]),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ),
            Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(l.bFine, style: const TextStyle(fontSize: 12.5, color: T.muted))),
          ] else
            const SizedBox(height: 20),
        ]),
      ),
    );
  }
}
