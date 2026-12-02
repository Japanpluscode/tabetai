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
      body: SafeArea(
        child: Column(children: [
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(onPressed: _finish, child: Text(l.skip)),
          ),
          Expanded(
            child: PageView.builder(
              controller: _c,
              itemCount: slides.length,
              onPageChanged: (i) => setState(() => _i = i),
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.all(32),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(color: T.orange.withOpacity(.12), shape: BoxShape.circle),
                    child: Icon(slides[i].$1, size: 88, color: T.orange),
                  ),
                  const SizedBox(height: 32),
                  Text(slides[i].$2, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  Text(slides[i].$3, textAlign: TextAlign.center, style: const TextStyle(color: T.mute, fontSize: 16)),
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
                decoration: BoxDecoration(color: i == _i ? T.orange : T.mute.withOpacity(.3), borderRadius: BorderRadius.circular(8)),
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
