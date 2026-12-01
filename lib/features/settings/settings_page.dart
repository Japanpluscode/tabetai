import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../services/notification_service.dart';
import '../../services/providers.dart';
import '../auth/auth_pages.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final locale = ref.watch(localeProvider);
    final user = ref.watch(userProvider).valueOrNull;
    final prefs = Map<String, dynamic>.from(user?.notifPrefs ?? {});
    Widget group(String t) => Padding(padding: const EdgeInsets.fromLTRB(16, 20, 16, 6), child: Text(t.toUpperCase(), style: const TextStyle(color: T.mute, fontWeight: FontWeight.w800, fontSize: 12)));
    Widget toggle(String key, String label) => SwitchListTile(
          title: Text(label),
          value: (prefs[key] ?? true) as bool,
          activeColor: T.orange,
          onChanged: (v) {
            prefs[key] = v;
            ref.read(repoProvider).updateProfile(notifPrefs: prefs);
          },
        );
    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: ListView(children: [
        group(l.language),
        RadioListTile<String>(title: Text(l.languageJa), value: 'ja', groupValue: locale.languageCode, activeColor: T.orange, onChanged: (v) => _setLang(ref, v!)),
        RadioListTile<String>(title: Text(l.languageEn), value: 'en', groupValue: locale.languageCode, activeColor: T.orange, onChanged: (v) => _setLang(ref, v!)),
        group(l.pushSettings),
        toggle('visits', l.receipts),
        toggle('coupons', '${l.coupons} / ${l.stampsTitle}'),
        toggle('reminders', l.rate),
        group(l.prefs),
        ListTile(title: Text(l.language), subtitle: Text(locale.languageCode == 'ja' ? l.languageJa : l.languageEn)),
        group(l.privacy),
        ListTile(title: Text(l.downloadData), onTap: () => FirebaseFunctions.instanceFor(region: K.region).httpsCallable('exportMyData').call()),
        ListTile(title: Text(l.deleteAccount, style: const TextStyle(color: T.red)), onTap: () => _delete(context, ref)),
        group(l.about),
        const ListTile(title: Text('Tabetai 1.0.0')),
        ListTile(
          title: Text(l.signOut),
          onTap: () async {
            await NotificationService.removeToken();
            await ref.read(authServiceProvider).signOut();
          },
        ),
      ]),
    );
  }

  Future<void> _setLang(WidgetRef ref, String code) async {
    await ref.read(localeProvider.notifier).set(code);
    try {
      await ref.read(repoProvider).updateProfile(lang: code);
    } catch (_) {}
  }

  /// Delete account: confirm, then the server asks for a fresh SMS code before anonymizing.
  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.deleteAccount),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
          TextButton(onPressed: () => Navigator.pop(c, true), child: Text(l.deleteAccount, style: const TextStyle(color: T.red))),
        ],
      ),
    );
    if (ok != true) return;
    // The SMS re-verification step is implemented by calling AuthService.sendCode again and then
    // ScanService.deleteAccount(code). Left as the developer's integration point (blueprint 13).
  }
}
