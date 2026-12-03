import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../../core/avatars.dart';
import '../../core/badges.dart';
import '../../core/icons.dart';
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
    final stamps = ref.watch(stampsProvider).valueOrNull ?? const <StampCard>[];
    final coupons = ref.watch(couponsProvider).valueOrNull ?? const <Coupon>[];
    final ci = currentBadgeIndex(saved);
    final cur = badgeDefs[ci];
    final next = ci + 1 < badgeDefs.length ? badgeDefs[ci + 1] : null;
    final restaurants = ok.map((v) => v.rid).toSet().length;
    Widget stat(String label, String value, {bool pink = false}) => Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: const TextStyle(fontSize: 10, color: T.muted, fontWeight: FontWeight.w800, letterSpacing: .8)),
              const SizedBox(height: 2),
              Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: pink ? T.pink : T.ink)),
            ]),
          ),
        );
    Widget row(IconData i, String t, VoidCallback f, {Color? color, String? trailing}) => InkWell(
          onTap: f,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: T.border))),
            child: Row(children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: T.pinkL, borderRadius: BorderRadius.circular(10)),
                child: Icon(i, size: 18, color: color ?? T.pink),
              ),
              const SizedBox(width: 14),
              Expanded(child: Text(t, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: color ?? T.ink))),
              if (trailing != null) Text(trailing, style: const TextStyle(color: T.pink, fontWeight: FontWeight.w800, fontSize: 13)),
              const SizedBox(width: 6),
              const Icn(Ic.chev, size: 18, color: T.muted2),
            ]),
          ),
        );
    return Scaffold(
      backgroundColor: T.bg,
      body: ListView(padding: EdgeInsets.zero, children: [
        Container(
          decoration: const BoxDecoration(gradient: T.headerGradient),
          child: SafeArea(
            bottom: false,
            child: Column(children: [
              PageHeader(title: '', onBack: () => context.canPop() ? context.pop() : context.go('/home')),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Row(children: [
                  InkWell(
                    onTap: () => context.push('/profile/edit'),
                    child: Stack(clipBehavior: Clip.none, children: [
                      CircleAvatar(
                        radius: 38,
                        backgroundColor: T.pink,
                        child: CircleAvatar(
                          radius: 35,
                          backgroundColor: const Color(0xFFF2DDEA),
                          child: Text(avatarEmoji(user?.avatar ?? '') ?? ((user?.name ?? '?').characters.firstOrNull ?? '?'),
                              style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: T.pink)),
                        ),
                      ),
                      Positioned(
                        right: -4,
                        bottom: -2,
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(color: T.pink, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                          child: const Icon(Icons.photo_camera_outlined, size: 14, color: Colors.white),
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(user?.name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22, letterSpacing: -.3)),
                      Text((user?.email.isNotEmpty ?? false) ? user!.email : (user?.phone ?? ''), style: const TextStyle(color: T.muted, fontSize: 13)),
                    ]),
                  ),
                  InkWell(
                    onTap: () => context.push('/badges'),
                    child: Column(children: [
                      BadgeMedal(cur, size: 76),
                      const SizedBox(height: 4),
                      Text(cur.name, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: cur.ink)),
                    ]),
                  ),
                ]),
              ),
            ]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(children: [
            Row(children: [stat(l.prfTotalSaved, yen(saved), pink: true), const SizedBox(width: 10), stat(l.prfCouponsUsed, '${coupons.where((c) => c.status == 'used').length}')]),
            const SizedBox(height: 10),
            Row(children: [stat(l.prfStampsTotal, '${stamps.fold<int>(0, (a, s) => a + s.count)}'), const SizedBox(width: 10), stat(l.prfRestaurants, '$restaurants')]),
            if (next != null) ...[
              const SizedBox(height: 12),
              InkWell(
                onTap: () => context.push('/badges'),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                  child: Row(children: [
                    BadgeMedal(next, size: 44, locked: true),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(l.prfNextBadge, style: const TextStyle(fontSize: 10, color: T.muted, fontWeight: FontWeight.w800, letterSpacing: 1)),
                        Text.rich(TextSpan(style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14), children: [
                          TextSpan(text: '${next.name} — '),
                          TextSpan(text: l.bdgToGo(yen(next.threshold - saved)), style: const TextStyle(color: T.pink)),
                        ])),
                      ]),
                    ),
                    const Icn(Ic.chev, size: 18, color: T.muted),
                  ]),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
              clipBehavior: Clip.antiAlias,
              child: Column(children: [
                if (user != null && user.phone.isEmpty) row(Icons.phone_iphone, l.verifyPhoneRow, () => context.push('/verify-phone')),
                row(Icons.favorite_border, l.menuFavourites, () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.menuSoon)))),
                row(Icons.description_outlined, l.menuReport, () => context.push('/monthly')),
                row(Icons.edit_outlined, l.editProfile, () => context.push('/profile/edit')),
                row(Icons.translate, l.language, () => context.push('/settings'), trailing: ref.watch(localeProvider).languageCode == 'ja' ? l.languageJa : l.languageEn),
                row(Icons.settings_outlined, l.settings, () => context.push('/settings')),
                if (user?.role == 'owner') row(Icons.store_outlined, l.ownerTitle, () => context.push('/owner')) else row(Icons.add_business_outlined, l.ownerStart, () => context.push('/owner/register')),
                row(Icons.support_agent, l.support, () => context.push('/support')),
              ]),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.subscription, style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(user?.subscribed == true ? 'Active${user?.subExpires != null ? ' · ${user!.subExpires!.toLocal().toString().substring(0, 10)}' : ''}' : '—', style: const TextStyle(color: T.muted)),
                const SizedBox(height: 8),
                Row(children: [
                  if (user?.subscribed != true) Expanded(child: ElevatedButton(onPressed: () => ref.read(wallVisibleProvider.notifier).state = true, child: Text(l.subscribe))),
                  if (user?.subscribed != true) const SizedBox(width: 8),
                  Expanded(child: OutlinedButton(onPressed: () => InAppPurchase.instance.restorePurchases(), child: Text(l.restore))),
                ]),
              ]),
            ),
            const SizedBox(height: 28),
          ]),
        ),
      ]),
    );
  }
}
