import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../../core/avatars.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../services/providers.dart';

/// No "Preferences" row here (it lives in Settings).
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final user = ref.watch(userProvider).valueOrNull;
    final visits = ref.watch(visitsProvider).valueOrNull ?? const <Visit>[];
    final ok = visits.where((v) => v.status != 'cancelled').toList();
    final saved = ok.fold<int>(0, (a, v) => a + v.discountAmount);
    Widget row(IconData i, String t, VoidCallback f) => AppCard(onTap: f, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), child: Row(children: [Icon(i, color: T.orange), const SizedBox(width: 12), Expanded(child: Text(t, style: const TextStyle(fontWeight: FontWeight.w700))), const Icon(Icons.chevron_right)]));
    return Scaffold(
      appBar: AppBar(title: Text(l.profile)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Center(child: CircleAvatar(radius: 40, backgroundColor: T.orange.withValues(alpha: .15), child: Text(avatarEmoji(user?.avatar ?? '') ?? ((user?.name ?? '?').characters.firstOrNull ?? '?'), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: T.orange)))),
        const SizedBox(height: 8),
        Center(child: Text(user?.name ?? '', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20))),
        Center(child: Text(user?.phone ?? '', style: const TextStyle(color: T.mute))),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: AppCard(child: Column(children: [Text('${ok.length}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20)), Text(l.visits, style: const TextStyle(fontSize: 12, color: T.mute))]))),
          const SizedBox(width: 8),
          Expanded(child: AppCard(child: Column(children: [Text(yen(saved), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: T.orange)), Text(l.savedTotal, style: const TextStyle(fontSize: 12, color: T.mute))]))),
        ]),
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.subscription, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(user?.subscribed == true ? 'Active${user?.subExpires != null ? ' · ${user!.subExpires!.toLocal().toString().substring(0, 10)}' : ''}' : '—', style: const TextStyle(color: T.mute)),
          const SizedBox(height: 8),
          Row(children: [
            if (user?.subscribed != true) Expanded(child: ElevatedButton(onPressed: () => ref.read(wallVisibleProvider.notifier).state = true, child: Text(l.subscribe))),
            if (user?.subscribed != true) const SizedBox(width: 8),
            Expanded(child: OutlinedButton(onPressed: () => InAppPurchase.instance.restorePurchases(), child: Text(l.restore))),
          ]),
        ])),
        if (user != null && user.phone.isEmpty) row(Icons.phone_iphone, l.verifyPhoneRow, () => context.push('/verify-phone')),
        row(Icons.edit_outlined, l.editProfile, () => context.push('/profile/edit')),
        row(Icons.receipt_long, l.receipts, () => context.push('/receipts')),
        row(Icons.confirmation_number_outlined, l.coupons, () => context.push('/coupons')),
        row(Icons.emoji_events_outlined, l.badgesTitle, () => context.push('/badges')),
        row(Icons.settings_outlined, l.settings, () => context.push('/settings')),
        if (user?.role == 'owner') row(Icons.store_outlined, l.ownerTitle, () => context.push('/owner')) else row(Icons.add_business_outlined, l.ownerStart, () => context.push('/owner/register')),
        row(Icons.support_agent, l.support, () => context.push('/support')),
      ]),
    );
  }
}
