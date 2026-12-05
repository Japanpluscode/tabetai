import 'package:flutter/material.dart';
import '../admin/admin_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../services/export_service.dart';
import '../../services/notification_service.dart';
import '../../services/local_prefs.dart';
import '../../services/providers.dart';
import '../auth/auth_pages.dart';
import 'delete_account_dialog.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final locale = ref.watch(localeProvider);
    final user = ref.watch(userProvider).valueOrNull;
    final prefs = Map<String, dynamic>.from(user?.notifPrefs ?? {});
    Widget group(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
        child: Text(t, style: const TextStyle(color: T.muted, fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 1)));
    Widget card(List<Widget> rows) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
          clipBehavior: Clip.antiAlias,
          child: Column(children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) const Divider(height: 1, color: T.border),
              rows[i],
            ],
          ]),
        );
    Widget item(String title, {String? sub, Widget? trailing, VoidCallback? onTap, Color? color, Key? key}) => InkWell(
          key: key,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: color ?? T.ink)),
                  if (sub != null) Text(sub, style: const TextStyle(fontSize: 12, color: T.muted)),
                ]),
              ),
              if (trailing != null) trailing,
            ]),
          ),
        );
    Widget sw(bool v, ValueChanged<bool> f) => Switch(
        value: v,
        activeThumbColor: Colors.white,
        activeTrackColor: T.pink,
        inactiveTrackColor: const Color(0xFFD9D9D9),
        inactiveThumbColor: Colors.white,
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
        onChanged: f);
    Widget toggle(String key, String label, String sub, {bool def = true}) => item(label,
        sub: sub,
        trailing: sw((prefs[key] ?? def) as bool, (v) {
          prefs[key] = v;
          ref.read(repoProvider).updateProfile(notifPrefs: prefs);
        }));
    final ls = ref.watch(localSettingsProvider);
    final city = ref.watch(cityProvider);
    Widget chev() => const Icon(Icons.chevron_right_rounded, color: T.muted, size: 22);
    Widget seg(String label, bool on, VoidCallback tap) => InkWell(
          onTap: tap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(color: on ? T.pink : T.card2, borderRadius: BorderRadius.circular(12)),
            child: Text(label, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: on ? Colors.white : T.muted)),
          ),
        );
    return Scaffold(
      backgroundColor: T.bg,
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.only(bottom: 32), children: [
          PageHeader(title: l.settings, onBack: () => context.canPop() ? context.pop() : context.go('/home')),
          group(l.stNotifications),
          card([
            toggle('discount', l.stDiscountAlerts, l.stDiscountAlertsSub),
            toggle('coupons', l.stCouponRem, l.stCouponRemSub),
            toggle('nearby', l.stNewNearby, l.stNewNearbySub, def: false),
            toggle('monthly', l.stMonthly, l.stMonthlySub),
          ]),
          group(l.stPrefs),
          card([
            item(l.language,
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  seg(l.languageEn, locale.languageCode == 'en', () => _setLang(ref, 'en')),
                  const SizedBox(width: 6),
                  seg(l.languageJa, locale.languageCode == 'ja', () => _setLang(ref, 'ja')),
                ])),
            item(l.stUnits,
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  seg('km', !ls.miles, () => ref.read(localSettingsProvider.notifier).setMiles(false)),
                  const SizedBox(width: 6),
                  seg('mi', ls.miles, () => ref.read(localSettingsProvider.notifier).setMiles(true)),
                ])),
            item(l.myLocation, sub: city, trailing: chev(), onTap: () => context.push('/location')),
          ]),
          group(l.stPrivacy),
          card([
            item(l.stUseGps, sub: l.stUseGpsSub, trailing: sw(ls.gps, ref.read(localSettingsProvider.notifier).setGps)),
            item(l.stPersonal, sub: l.stPersonalSub, trailing: sw(ls.personalised, ref.read(localSettingsProvider.notifier).setPersonalised)),
            item(l.downloadData, onTap: () async {
              final messenger = ScaffoldMessenger.of(context);
              try {
                await ExportService().exportMyData();
              } catch (e) {
                if (context.mounted) messenger.showSnackBar(SnackBar(content: Text(errorText(context, e))));
              }
            }),
          ]),
          if (ref.watch(isAdminProvider).valueOrNull == true) ...[group(l.adminTitle), card([item(l.adminTitle, onTap: () => context.push('/admin'))])],
          group(l.stSupport),
          card([item(l.reportProblem, trailing: chev(), onTap: () => context.push('/support')), item(l.faq, trailing: chev(), onTap: () => context.push('/faq'))]),
          group(l.stLegal),
          card([item(l.termsOfService, trailing: chev(), onTap: () => context.push('/terms')), item(l.privacyPolicy, trailing: chev(), onTap: () => context.push('/privacy'))]),
          group(l.stAccount),
          card([
            if (ref.watch(authServiceProvider).usesPassword)
              item(l.owsChangePw, trailing: chev(), key: const Key('changePw'), onTap: () async {
                final m = ScaffoldMessenger.of(context);
                final email = ref.read(authServiceProvider).currentEmail;
                if (email == null || email.isEmpty) {
                  m.showSnackBar(SnackBar(content: Text(l.owsPwNone)));
                  return;
                }
                try {
                  await ref.read(authServiceProvider).sendPasswordReset(email);
                  m.showSnackBar(SnackBar(content: Text(l.owsPwSent(email))));
                } catch (e) {
                  if (context.mounted) m.showSnackBar(SnackBar(content: Text(errorText(context, e))));
                }
              }),
            item(l.logOut, trailing: chev(), onTap: () async {
              await NotificationService.removeToken();
              await ref.read(authServiceProvider).signOut();
            }),
            item(l.deleteAccount, sub: l.stDeleteSub, color: T.error, trailing: chev(), onTap: () => showDeleteAccountDialog(context)),
          ]),
          const Padding(padding: EdgeInsets.only(top: 18), child: Center(child: Text('Tabetai v1.0', style: TextStyle(fontSize: 11, color: T.muted2)))),
        ]),
      ),
    );
  }

  Future<void> _setLang(WidgetRef ref, String code) async {
    await ref.read(localeProvider.notifier).set(code);
    try {
      await ref.read(repoProvider).updateProfile(lang: code);
    } catch (_) {}
  }
}
