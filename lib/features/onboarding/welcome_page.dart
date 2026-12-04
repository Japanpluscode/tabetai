import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/icons.dart';
import '../../core/theme.dart';
import '../../core/router.dart';
import '../../l10n/app_localizations.dart';

/// "How will you use Tabetai?" chooser.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    Widget card(String emoji, String title, String sub, bool primary, String key, VoidCallback tap) => InkWell(
          key: Key(key),
          onTap: tap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: primary ? Border.all(color: T.pink, width: 2) : null,
            ),
            child: Row(children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(color: primary ? T.pink : T.card2, borderRadius: BorderRadius.circular(14)),
                alignment: Alignment.center,
                child: Text(emoji, style: const TextStyle(fontSize: 26)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 2),
                  Text(sub, style: const TextStyle(fontSize: 12.5, color: T.muted, height: 1.35)),
                ]),
              ),
              Icn(Ic.chev, size: 18, color: primary ? T.pink : T.muted),
            ]),
          ),
        );
    return Scaffold(
      backgroundColor: T.bg,
      body: Column(children: [
        Container(
          width: double.infinity,
          clipBehavior: Clip.hardEdge,
          padding: EdgeInsets.fromLTRB(26, MediaQuery.of(context).padding.top + 44, 26, 36),
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [T.pink, T.pinkLight], begin: Alignment(-.34, -.94), end: Alignment(.34, .94)),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
          ),
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(right: -34, top: -26, child: Opacity(opacity: .22, child: Transform.rotate(angle: -.2, child: const Text('🍜', style: TextStyle(fontSize: 150))))),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('tabetai', style: logoStyle(size: 44, color: Colors.white)),
              Text(l.wlTagline, style: const TextStyle(color: Colors.white, fontSize: 15)),
            ]),
          ]),
        ),
        Expanded(
          child: ListView(padding: const EdgeInsets.fromLTRB(18, 28, 18, 24), children: [
            Text(l.wlTitle, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: -.6)),
            const SizedBox(height: 8),
            Text(l.wlSub, style: const TextStyle(color: T.muted, fontSize: 14)),
            const SizedBox(height: 22),
            card('🍜', l.wlEat, l.wlEatSub, true, 'welcomeEat', () async {
              await setOnboardingDone();
              if (context.mounted) context.go('/onboarding');
            }),
            card('🏪', l.wlRest, l.wlRestSub, false, 'welcomeRestaurant', () => context.go('/owner-intro')),
            const SizedBox(height: 4),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(l.wlHave, style: const TextStyle(color: T.muted, fontSize: 14)),
              InkWell(
                key: const Key('welcomeLogin'),
                onTap: () => context.go('/signin'),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Text(l.wlLogin, style: const TextStyle(color: T.pink, fontWeight: FontWeight.w900, fontSize: 14)),
                ),
              ),
            ]),
            const SizedBox(height: 6),
            Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text('${l.wlAgree} ', style: const TextStyle(fontSize: 12, color: T.muted)),
              InkWell(onTap: () => context.push('/terms'), child: Text(l.legalTermsTitle, style: const TextStyle(fontSize: 12, color: T.pink, fontWeight: FontWeight.w800))),
              Text(' ${l.wlAnd} ', style: const TextStyle(fontSize: 12, color: T.muted)),
              InkWell(onTap: () => context.push('/privacy'), child: Text(l.legalPrivacyTitle, style: const TextStyle(fontSize: 12, color: T.pink, fontWeight: FontWeight.w800))),
            ]),
          ]),
        ),
      ]),
    );
  }
}
