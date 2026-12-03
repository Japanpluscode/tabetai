import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/router.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});
  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _c = PageController();
  int _i = 0;

  Future<void> _finish() async {
    await setOnboardingDone();
    if (mounted) context.go('/register');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final slides = [
      (Icons.calendar_month_rounded, l.onb1Title, l.onb1Body),
      (Icons.qr_code_scanner_rounded, l.onb2Title, l.onb2Body),
      (Icons.receipt_long_rounded, l.onb3Title, l.onb3Body),
      (Icons.local_activity_rounded, l.onb4Title, l.onb4Body),
      (Icons.confirmation_number_rounded, l.onb5Title, l.onb5Body),
    ];
    final last = _i == slides.length - 1;
    return Scaffold(
      backgroundColor: T.bg,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('tabetai', style: logoStyle(size: 22)),
              TextButton(onPressed: _finish, style: TextButton.styleFrom(foregroundColor: T.muted), child: Text(l.skip)),
            ]),
          ),
          Expanded(
            child: PageView.builder(
              controller: _c,
              itemCount: slides.length,
              onPageChanged: (i) => setState(() => _i = i),
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.all(32),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: Image.asset('assets/illustrations/customer_benefit_${i + 1}.jpg', height: 260, width: double.infinity, fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(height: 260, color: T.pinkDim, child: Icon(slides[i].$1, size: 88, color: T.pink))),
                  ),
                  const SizedBox(height: 32),
                  Text(slides[i].$2, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, letterSpacing: -.8, height: 1.1)),
                  const SizedBox(height: 12),
                  Text(slides[i].$3, style: const TextStyle(color: T.muted, fontSize: 16, height: 1.4)),
                ]),
              ),
            ),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < slides.length; i++)
              Container(
                margin: const EdgeInsets.all(4),
                width: i == _i ? 22 : 8,
                height: 8,
                decoration: BoxDecoration(color: i == _i ? T.pink : T.dotOff, borderRadius: BorderRadius.circular(8)),
              ),
          ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: ElevatedButton(
              onPressed: last ? _finish : () => _c.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut),
              child: Text(last ? l.getStarted : l.next),
            ),
          ),
          TextButton(
            key: const Key('haveAccount'),
            onPressed: () async {
              await setOnboardingDone();
              if (context.mounted) context.go('/signin');
            },
            child: Text(l.haveAccount),
          ),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }
}
