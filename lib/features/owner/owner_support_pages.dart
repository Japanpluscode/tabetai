import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../services/notification_service.dart';
import '../../services/providers.dart';
import '../auth/auth_pages.dart';
import '../settings/delete_account_dialog.dart';
import 'app_widgets.dart';
import 'owner_pages.dart';

Widget _chev() => const Icon(Icons.chevron_right_rounded, color: T.rMut, size: 22);

/// Settings: notifications, language, account.
class OwnerSettingsPage extends ConsumerWidget {
  const OwnerSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final locale = ref.watch(localeProvider);
    final user = ref.watch(userProvider).valueOrNull;
    final prefs = Map<String, dynamic>.from(user?.notifPrefs ?? {});
    Widget toggle(String key, String title, String sub, {bool last = false}) => Container(
          decoration: BoxDecoration(border: last ? null : const Border(bottom: BorderSide(color: T.rLine))),
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                Text(sub, style: const TextStyle(fontSize: 12.5, color: T.rMut)),
              ]),
            ),
            Switch(
              key: Key('pref_$key'),
              value: (prefs[key] ?? true) as bool,
              activeThumbColor: Colors.white,
              activeTrackColor: T.pink,
              inactiveTrackColor: const Color(0xFFD9D9D9),
              inactiveThumbColor: Colors.white,
              trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
              onChanged: (v) {
                prefs[key] = v;
                ref.read(repoProvider).updateProfile(notifPrefs: prefs);
              },
            ),
          ]),
        );
    Widget lang(String code, String label) {
      final on = locale.languageCode == code;
      return Expanded(
        child: InkWell(
          key: Key('lang_$code'),
          borderRadius: BorderRadius.circular(14),
          onTap: () async {
            await ref.read(localeProvider.notifier).set(code);
            try {
              await ref.read(repoProvider).updateProfile(lang: code);
            } catch (_) {}
          },
          child: Container(
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: on ? T.pink : Colors.transparent, borderRadius: BorderRadius.circular(14)),
            child: Text(label, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: on ? Colors.white : T.rMut)),
          ),
        ),
      );
    }

    Widget row(String title, VoidCallback onTap, {Color? color, bool last = false, Key? k}) => InkWell(
          key: k,
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(border: last ? null : const Border(bottom: BorderSide(color: T.rLine))),
            child: Row(children: [
              Expanded(child: Text(title, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: color ?? T.ink))),
              _chev(),
            ]),
          ),
        );
    Widget head(String t) => Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(t, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)));
    return OwnerPage(
      title: l.settings,
      child: ListView(padding: const EdgeInsets.all(16), children: [
        ACard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          head(l.owsNotif),
          const SizedBox(height: 4),
          toggle('visits', l.owsVisits, l.owsVisitsSub),
          toggle('receipts', l.owsReceipts, l.owsReceiptsSub),
          toggle('reviews', l.owsReviews, l.owsReviewsSub),
          toggle('reminders', l.owsReminders, l.owsRemindersSub, last: true),
        ])),
        ACard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          head(l.owsLanguage),
          const SizedBox(height: 10),
          Row(children: [lang('en', l.languageEn), const SizedBox(width: 6), lang('ja', l.languageJa)]),
        ])),
        ACard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          head(l.owsAccount),
          if (ref.watch(authServiceProvider).usesPassword) row(l.owsChangePw, () => _changePassword(context, ref), k: const Key('changePw')),
          row(l.rdLogout, () => showLogoutSheet(context, ref), k: const Key('settingsLogout')),
          row(l.deleteAccount, () => showOwnerDeleteSheet(context, ref), color: T.error, last: true, k: const Key('settingsDelete')),
        ])),
      ]),
    );
  }

  Future<void> _changePassword(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context)!;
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
  }
}

/// "Delete account?" bottom sheet. With a verified phone the existing code check follows.
Future<void> showOwnerDeleteSheet(BuildContext context, WidgetRef ref) {
  final l = AppLocalizations.of(context)!;
  return showOwnerSheet<void>(
    context,
    (c) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SheetTitle(l.owsDeleteQ, sub: l.owsDeleteSub),
      SheetButtons(
        secondary: l.owsKeep,
        secondaryKey: const Key('deleteKeep'),
        onSecondary: () => Navigator.pop(c),
        primary: l.owsDelete,
        primaryKey: const Key('deleteGo'),
        danger: true,
        onPrimary: () async {
          Navigator.pop(c);
          final auth = ref.read(authServiceProvider);
          if (auth.currentPhone == null) {
            try {
              await ref.read(scanServiceProvider).deleteAccount('');
              try {
                await NotificationService.removeToken();
              } catch (_) {}
              await auth.signOut();
            } catch (e) {
              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText(context, e))));
            }
          } else if (context.mounted) {
            await showDeleteAccountDialog(context);
          }
        },
      ),
    ]),
  );
}

/// Help center: accordion of questions.
class OwnerHelpPage extends StatefulWidget {
  const OwnerHelpPage({super.key});
  @override
  State<OwnerHelpPage> createState() => _OwnerHelpPageState();
}

class _OwnerHelpPageState extends State<OwnerHelpPage> {
  int? _open = 0;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final qa = [
      (l.ohQ1, l.ohA1),
      (l.ohQ2, l.ohA2),
      (l.ohQ3, l.ohA3),
      (l.ohQ4, l.ohA4),
      (l.ohQ5, l.ohA5),
      (l.ohQ6, l.ohA6),
    ];
    return OwnerPage(
      title: l.ohTitle,
      child: ListView(padding: const EdgeInsets.all(16), children: [
        ACard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(children: [
            for (var i = 0; i < qa.length; i++)
              Container(
                decoration: BoxDecoration(border: i == qa.length - 1 ? null : const Border(bottom: BorderSide(color: T.rLine))),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  InkWell(
                    key: Key('faq_$i'),
                    onTap: () => setState(() => _open = _open == i ? null : i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Row(children: [
                        Expanded(child: Text(qa[i].$1, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
                        Icon(_open == i ? Icons.keyboard_arrow_down_rounded : Icons.chevron_right_rounded, color: T.rMut),
                      ]),
                    ),
                  ),
                  if (_open == i) Padding(padding: const EdgeInsets.only(bottom: 14), child: Text(qa[i].$2, key: Key('faqA_$i'), style: const TextStyle(fontSize: 14, color: T.rMut, height: 1.45))),
                ]),
              ),
          ]),
        ),
        const SizedBox(height: 14),
        Center(
          child: InkWell(
            key: const Key('helpContact'),
            onTap: () => context.push('/owner/contact'),
            child: Padding(padding: const EdgeInsets.all(8), child: Text(l.ohStill, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15))),
          ),
        ),
      ]),
    );
  }
}

/// Contact us: topic chips and a message.
class OwnerContactPage extends ConsumerStatefulWidget {
  const OwnerContactPage({super.key});
  @override
  ConsumerState<OwnerContactPage> createState() => _OwnerContactPageState();
}

class _OwnerContactPageState extends ConsumerState<OwnerContactPage> {
  String _cat = 'question';
  final _text = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l = AppLocalizations.of(context)!;
    final m = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final r = await ref.read(scanServiceProvider).submitReport(null, _cat, _text.text.trim());
      m.showSnackBar(SnackBar(content: Text(l.ocSent(r))));
      if (mounted && Navigator.of(context).canPop()) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) m.showSnackBar(SnackBar(content: Text(errorText(context, e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final cats = [('question', l.ocQuestion), ('problem', l.ocProblem), ('suggestion', l.ocSuggestion)];
    const lab = TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: T.rMut);
    final fb = OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: kFieldBorder));
    return OwnerPage(
      title: l.ocTitle,
      child: ListView(padding: const EdgeInsets.all(16), children: [
        ACard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.ocAbout, style: lab),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final c in cats) APill(pillKey: Key('cat_${c.$1}'), label: c.$2, selected: _cat == c.$1, onTap: () => setState(() => _cat = c.$1), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9)),
          ]),
          const SizedBox(height: 14),
          Text(l.ocMessage, style: lab),
          const SizedBox(height: 8),
          TextField(
            key: const Key('contactText'),
            controller: _text,
            maxLines: 7,
            maxLength: 500,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: l.ocHint,
              counterText: '',
              enabledBorder: fb,
              focusedBorder: fb,
              border: fb,
            ),
          ),
        ])),
        SizedBox(
          height: 52,
          child: FilledButton(
            key: const Key('contactSend'),
            style: FilledButton.styleFrom(backgroundColor: T.pink, disabledBackgroundColor: T.pinkM, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
            onPressed: _busy || _text.text.trim().isEmpty ? null : _send,
            child: Text(l.ocSend, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          ),
        ),
      ]),
    );
  }
}

enum OwnerLegal { privacy, terms, partner }

/// Privacy policy, terms and partner agreement for restaurants.
class OwnerLegalPage extends StatelessWidget {
  final OwnerLegal kind;
  const OwnerLegalPage(this.kind, {super.key});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final (title, sections) = switch (kind) {
      OwnerLegal.privacy => (l.olPrivacyTitle, [(l.olPr1h, l.olPr1), (l.olPr2h, l.olPr2), (l.olPr3h, l.olPr3), (l.olPr4h, l.olPr4), (l.olPr5h, l.olPr5)]),
      OwnerLegal.terms => (l.olTermsTitle, [(l.olT1h, l.olT1), (l.olT2h, l.olT2), (l.olT3h, l.olT3), (l.olT4h, l.olT4), (l.olT5h, l.olT5), (l.olT6h, l.olT6)]),
      OwnerLegal.partner => (l.olPartnerTitle, [(l.olA1h, l.olA1), (l.olA2h, l.olA2), (l.olA3h, l.olA3), (l.olA4h, l.olA4), (l.olA5h, l.olA5), (l.olA6h, l.olA6), (l.olA7h, l.olA7)]),
    };
    return OwnerPage(
      title: title,
      child: ListView(padding: const EdgeInsets.all(16), children: [
        ACard(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.olUpdated, style: const TextStyle(fontSize: 13, color: T.rMut)),
            for (final s in sections) ...[
              const SizedBox(height: 14),
              Text(s.$1, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
              const SizedBox(height: 2),
              Text(s.$2, style: const TextStyle(fontSize: 14, color: T.rMut, height: 1.4)),
            ],
          ]),
        ),
      ]),
    );
  }
}
