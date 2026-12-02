import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../services/export_service.dart';
import '../../services/notification_service.dart';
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
        ListTile(
          title: Text(l.downloadData),
          onTap: () async {
            final messenger = ScaffoldMessenger.of(context);
            try {
              await ExportService().exportMyData();
            } catch (e) {
              if (context.mounted) messenger.showSnackBar(SnackBar(content: Text(errorText(context, e))));
            }
          },
        ),
        ListTile(title: Text(l.deleteAccount, style: const TextStyle(color: T.red)), onTap: () => showDeleteAccountDialog(context)),
        group(l.about),
        const ListTile(title: Text('Tabetai 1.0.0')),
        // Without a verified phone nobody could sign back in, so sign-out is hidden.
        if (user?.phone.isNotEmpty ?? false)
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
}
