import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/router.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';

/// Customer benefits carousel: Welcome, then these slides, then Create account.
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return BenefitsCarousel(
      illustration: 'customer_benefit',
      kick: [l.bk1, l.bk2, l.bk3, l.bk4, l.bk5],
      head: [l.bh1, l.bh2, l.bh3, l.bh4, l.bh5],
      body: [l.bp1, l.bp2, l.bp3, l.bp4, l.bp5],
      primary: l.bCreate,
      haveText: l.bHaveAcct,
      loginText: l.bLogIn,
      fine: l.bFine,
      onPrimary: () async {
        await setOnboardingDone();
        if (context.mounted) context.go('/register');
      },
      onLogin: () async {
        await setOnboardingDone();
        if (context.mounted) context.go('/signin');
      },
    );
  }
}

/// Restaurant benefits carousel (same component, restaurant copy). "Apply" starts the restaurant sign-up.
class OwnerOnboardingPage extends StatelessWidget {
  const OwnerOnboardingPage({super.key});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    Widget stat(String big, String small) => Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
            child: Column(children: [
              Text(big, style: const TextStyle(color: T.pink, fontSize: 24, fontWeight: FontWeight.w900)),
              const SizedBox(height: 2),
              Text(small, style: const TextStyle(color: T.rMut, fontSize: 12, fontWeight: FontWeight.w700)),
            ]),
          ),
        );
    Widget card(String emoji, String title, String body) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: 44, height: 44, alignment: Alignment.center, decoration: BoxDecoration(color: T.pinkL, borderRadius: BorderRadius.circular(14)), child: Text(emoji, style: const TextStyle(fontSize: 22))),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5)),
              const SizedBox(height: 4),
              Text(body, style: const TextStyle(color: T.rMut, fontSize: 13.5, height: 1.4)),
            ])),
          ]),
        );
    return Scaffold(
      backgroundColor: T.bg,
      body: Column(children: [
        Expanded(
          child: ListView(padding: EdgeInsets.zero, children: [
            Container(
              padding: EdgeInsets.fromLTRB(24, MediaQuery.of(context).padding.top + 16, 24, 28),
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [T.pink, T.pinkLight], begin: Alignment(-.34, -.94), end: Alignment(.34, .94)),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                InkWell(
                  key: const Key('ownerIntroBack'),
                  onTap: () => context.canPop() ? context.pop() : context.go('/welcome'),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(width: 40, height: 40, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.chevron_left_rounded, color: Colors.white, size: 26)),
                ),
                const SizedBox(height: 22),
                const Text('tabetai', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -.8)),
                const SizedBox(height: 8),
                Text(l.oiHero, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, height: 1.15, letterSpacing: -.6)),
                const SizedBox(height: 10),
                Text(l.oiSub, style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.35)),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Row(children: [stat('¥0', l.oiS1), const SizedBox(width: 10), stat('0%', l.oiS2), const SizedBox(width: 10), stat('2', l.oiS3)]),
            ),
            Padding(padding: const EdgeInsets.fromLTRB(20, 4, 20, 12), child: Text(l.oiWhy, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(children: [
                card('📈', l.oiC1T, l.oiC1B),
                card('🆓', l.oiC2T, l.oiC2B),
                card('🔁', l.oiC3T, l.oiC3B),
                card('✅', l.oiC4T, l.oiC4B),
              ]),
            ),
          ]),
        ),
        Container(
          padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
          decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: T.rLine))),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                key: const Key('ownerApply'),
                style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                onPressed: () async {
                  await setOnboardingDone();
                  if (context.mounted) context.go('/register?role=owner');
                },
                child: Text(l.oiApply),
              ),
            ),
            const SizedBox(height: 8),
            Text(l.oiNote, style: const TextStyle(color: T.rMut, fontSize: 12.5)),
          ]),
        ),
      ]),
    );
  }
}

/// 5 slides, swipe or Next, Skip jumps to the last slide, dots at the bottom.
class BenefitsCarousel extends StatefulWidget {
  final String illustration; // asset prefix: assets/illustrations/<prefix>_1.jpg
  final List<String> kick, head, body;
  final String primary;
  final String? haveText, loginText, fine; // owner copy keeps the login link; the customer one comes after sign-up
  final VoidCallback onPrimary;
  final VoidCallback? onLogin;
  const BenefitsCarousel({
    super.key,
    required this.illustration,
    required this.kick,
    required this.head,
    required this.body,
    required this.primary,
    this.haveText,
    this.loginText,
    this.fine,
    required this.onPrimary,
    this.onLogin,
  });
  @override
  State<BenefitsCarousel> createState() => _BenefitsCarouselState();
}

class _BenefitsCarouselState extends State<BenefitsCarousel> {
  final _c = PageController();
  int _i = 0;
  static const _count = 5;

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
    final kick = widget.kick, head = widget.head, body = widget.body;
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
                    'assets/illustrations/${widget.illustration}_${i + 1}.jpg',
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
                onPressed: last ? widget.onPrimary : () => _goTo(_i + 1),
                child: Text(last ? widget.primary : l.next),
              ),
            ),
          ),
          if (last && widget.onLogin != null) ...[
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: InkWell(
                key: const Key('haveAccount'),
                onTap: widget.onLogin,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text.rich(
                    TextSpan(children: [
                      TextSpan(text: '${widget.haveText ?? ''} ', style: const TextStyle(color: T.muted)),
                      TextSpan(text: widget.loginText ?? '', style: const TextStyle(color: T.pink)),
                    ]),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ),
            Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(widget.fine ?? '', style: const TextStyle(fontSize: 12.5, color: T.muted))),
          ] else
            const SizedBox(height: 20),
        ]),
      ),
    );
  }
}
