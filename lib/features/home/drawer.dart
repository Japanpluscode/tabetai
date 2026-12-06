import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/avatars.dart';
import '../../core/icons.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../services/providers.dart';
import '../paywall/paywall_page.dart';

/// Menu drawer from the mockup. Pages opened from here get ?menu=1 so Back reopens the menu.
class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final user = ref.watch(userProvider).valueOrNull;
    final active = user?.subscribed ?? false;
    final unrated = (ref.watch(visitsProvider).valueOrNull ?? const []).where((v) => v.canRate).length;

    Widget row(String icon, String title, VoidCallback onTap,
        {String? sub, bool hi = false, String? tag, int badge = 0, bool gap = false}) {
      return Padding(
        padding: EdgeInsets.only(top: gap ? 10 : 0),
        child: InkWell(
          onTap: () {
            Navigator.of(context).pop();
            onTap();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: T.border))),
            child: Row(children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: hi ? T.pinkDim : T.card, borderRadius: BorderRadius.circular(10)),
                alignment: Alignment.center,
                child: Icn(icon, size: 18, color: hi ? T.pink : T.muted),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title,
                      style: TextStyle(fontSize: 15, fontWeight: hi ? FontWeight.w700 : FontWeight.w500, color: hi ? T.pink : T.ink)),
                  if (sub != null) Text(sub, style: const TextStyle(fontSize: 11, color: T.muted)),
                ]),
              ),
              if (badge > 0)
                Container(
                  constraints: const BoxConstraints(minWidth: 20),
                  height: 20,
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(color: T.pink, borderRadius: BorderRadius.circular(10)),
                  alignment: Alignment.center,
                  child: Text('$badge', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white)),
                ),
              if (hi && tag != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: T.pink, borderRadius: BorderRadius.circular(6)),
                  child: Text(tag, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white)),
                ),
            ]),
          ),
        ),
      );
    }

    return Drawer(
      backgroundColor: Colors.white,
      width: MediaQuery.of(context).size.width * 0.75,
      shape: const RoundedRectangleBorder(),
      child: Column(children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(24, MediaQuery.of(context).padding.top + 24, 24, 24),
          decoration: const BoxDecoration(gradient: T.headerGradient, border: Border(bottom: BorderSide(color: T.border))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.menuTitle,
                style: const TextStyle(fontSize: 10, color: T.muted, letterSpacing: 2, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: Text('tabetai', style: logoStyle(size: 40, color: T.ink))),
              UserAvatar(avatar: user?.avatar ?? '', radius: 26),
            ]),
          ]),
        ),
        Expanded(
          child: ListView(padding: EdgeInsets.zero, children: [
            row(Ic.bolt, active ? l.menuPlan : l.menuActivate,
                () {
                  if (active) {
                    context.push('/subscription');
                  } else {
                    openPaywall(ref.read);
                  }
                },
                sub: active ? l.menuPlanActive : l.menuActivateSub,
                hi: true,
                tag: active ? l.menuActive : l.menuUpgrade),
            row(Ic.home, l.menuHome, () => context.go('/home')),
            row(Ic.stamps, l.menuStamps, () => context.go('/stamps')),
            row(Ic.receipt, l.menuReceipts, () => context.push('/receipts?menu=1'), badge: unrated),
            row(Ic.heart, l.menuFavourites, () => context.push('/favourites')),
            row(Ic.trophy, l.badgesTitle, () => context.push('/badges?menu=1')),
            row(Ic.report, l.menuReport, () => context.push('/monthly')),
            row(Ic.gear, l.settings, () => context.push('/settings'), gap: true),
            row(Ic.star, l.menuRate, () => showRateAppDialog(context)),
            row(Ic.share, l.menuShare, () => Share.share('Tabetai - eat more, pay less')),
          ]),
        ),
        const SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(24, 16, 24, 8),
            child: Align(alignment: Alignment.centerLeft, child: Text('Tabetai', style: TextStyle(fontSize: 11, color: T.muted2))),
          ),
        ),
      ]),
    );
  }
}

/// Key of the shell Scaffold so a page opened from the menu can reopen it on Back.
final shellKey = GlobalKey<ScaffoldState>();

/// Back for pages that may be opened from the menu: reopen the menu in that case.
void backOrMenu(BuildContext context, bool fromMenu) {
  if (context.canPop()) context.pop();
  if (fromMenu) {
    WidgetsBinding.instance.addPostFrameCallback((_) => shellKey.currentState?.openDrawer());
  }
}

Future<void> showRateAppDialog(BuildContext context) {
  final l = AppLocalizations.of(context)!;
  var stars = 0;
  return showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 18),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(l.rateAppTitle, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: -.3)),
            const SizedBox(height: 8),
            Text(l.rateAppSub, textAlign: TextAlign.center, style: const TextStyle(color: T.muted, fontSize: 13.5)),
            const SizedBox(height: 22),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var i = 1; i <= 5; i++)
                GestureDetector(
                  key: Key('star_$i'),
                  onTap: () => set(() => stars = i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Icon(i <= stars ? Icons.star_rounded : Icons.star_outline_rounded,
                        color: i <= stars ? T.gold : const Color(0xFFD9C2CE), size: 40),
                  ),
                ),
            ]),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: T.pink,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFFE6E6E6),
                  disabledForegroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: stars == 0
                    ? null
                    : () async {
                        Navigator.pop(ctx);
                        await launchUrl(Uri.parse('https://play.google.com/store/apps/details?id=com.tabetaiapp.app'), mode: LaunchMode.externalApplication);
                      },
                child: Text(stars == 0 ? l.rateAppSelect : l.rateAppSend, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l.rateAppLater, style: const TextStyle(color: T.muted, fontWeight: FontWeight.w600)),
            ),
          ]),
        ),
      ),
    ),
  );
}
