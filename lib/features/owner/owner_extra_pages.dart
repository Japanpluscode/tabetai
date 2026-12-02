import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/owner_models.dart';
import '../../services/providers.dart';

/// Staff & access (blueprint 7.9). The owner invites by phone: manager or view-only staff, max 5.
class StaffPage extends ConsumerWidget {
  final String rid;
  const StaffPage({super.key, required this.rid});

  Future<void> _invite(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context)!;
    final phone = TextEditingController();
    var role = 'staff';
    final go = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => AlertDialog(
          title: Text(l.inviteStaff),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(key: const Key('staffPhone'), controller: phone, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: l.staffPhone, border: const OutlineInputBorder())),
            RadioListTile<String>(key: const Key('roleManager'), title: Text(l.roleManager), value: 'manager', groupValue: role, onChanged: (v) => set(() => role = v!)),
            RadioListTile<String>(key: const Key('roleStaff'), title: Text(l.roleStaff), value: 'staff', groupValue: role, onChanged: (v) => set(() => role = v!)),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
            TextButton(key: const Key('sendInvite'), onPressed: () => Navigator.pop(c, true), child: Text(l.confirm)),
          ],
        ),
      ),
    );
    // Not disposed here: the dialog is still animating out. Without listeners it is garbage collected.
    final number = phone.text.trim();
    if (go != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final status = await ref.read(ownerServiceProvider).inviteStaff(rid, number, role);
      messenger.showSnackBar(SnackBar(content: Text(status == 'added' ? l.staffAdded : l.staffInvited)));
    } catch (e) {
      if (context.mounted) messenger.showSnackBar(SnackBar(content: Text(errorText(context, e))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final staff = ref.watch(ownerStaffProvider(rid)).valueOrNull ?? const <OwnerStaff>[];
    return Scaffold(
      appBar: AppBar(title: Text(l.staffTitle)),
      floatingActionButton: FloatingActionButton.extended(key: const Key('inviteStaff'), onPressed: () => _invite(context, ref), icon: const Icon(Icons.person_add), label: Text(l.inviteStaff)),
      body: staff.isEmpty
          ? EmptyState(icon: Icons.group_outlined, text: l.staffNone)
          : ListView(padding: const EdgeInsets.all(16), children: [
              for (final s in staff)
                AppCard(
                  child: Row(children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(s.name.isEmpty ? '•••• ${s.phoneLast4}' : s.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                      Text(s.role == 'manager' ? l.roleManager : l.roleStaff, style: const TextStyle(color: T.mute, fontSize: 12)),
                    ])),
                    TextButton(key: Key('remove_${s.uid}'), onPressed: () => ref.read(ownerServiceProvider).removeStaff(rid, s.uid), child: Text(l.staffRemove, style: const TextStyle(color: T.red))),
                  ]),
                ),
            ]),
    );
  }
}

/// Free vs Premium (blueprint 7.8). Premium price and billing are not decided yet, so no purchase button.
class PlanPage extends ConsumerWidget {
  final String rid;
  const PlanPage({super.key, required this.rid});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final plan = ref.watch(restaurantProvider(rid)).valueOrNull?.plan ?? 'free';
    Widget card(String title, String body, bool current) => AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)), const Spacer(), if (current) Pill(l.planCurrent)]),
            const SizedBox(height: 6),
            Text(body),
          ]),
        );
    return Scaffold(
      appBar: AppBar(title: Text(l.planTitle)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        card(l.planFree, l.planFreeBody, plan == 'free'),
        card(l.planPremium, l.planPremiumBody, plan == 'premium'),
        if (plan != 'premium') Padding(padding: const EdgeInsets.all(8), child: Center(child: Text(l.planSoon, key: const Key('planSoon'), style: const TextStyle(color: T.mute)))),
      ]),
    );
  }
}
