import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../../core/avatars.dart';
import '../../core/errors.dart';
import '../../core/badges.dart';
import '../../core/icons.dart';
import '../../core/demo.dart' show demoActive;
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../services/notification_service.dart';
import '../auth/auth_pages.dart';
import '../../services/providers.dart';
import '../paywall/paywall_page.dart';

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
    Widget row(IconData i, String t, VoidCallback f, {Color? color, String? trailing, bool last = false}) => InkWell(
          onTap: f,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(border: last ? null : const Border(bottom: BorderSide(color: T.border))),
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
                    key: const Key('profileAvatar'),
                    customBorder: const CircleBorder(),
                    onTap: () => showAvatarSheet(context, ref),
                    child: Stack(clipBehavior: Clip.none, children: [
                      UserAvatar(avatar: user?.avatar ?? '', radius: 40),
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(color: T.pink, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                          child: const Icon(Icons.photo_camera_outlined, size: 15, color: Colors.white),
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
                row(Icons.favorite_border, l.menuFavourites, () => context.push('/favourites')),
                row(Icons.description_outlined, l.menuReport, () => context.push('/monthly')),
                row(Icons.translate, l.language, () => context.push('/settings'), trailing: ref.watch(localeProvider).languageCode == 'ja' ? l.languageJa : l.languageEn),
                row(Icons.logout_rounded, l.logOut, () async {
                  await NotificationService.removeToken();
                  await ref.read(authServiceProvider).signOut();
                }, color: T.error, last: true),
              ]),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
              clipBehavior: Clip.antiAlias,
              child: Column(children: [
                row(Icons.edit_outlined, l.editProfile, () => context.push('/profile/edit')),
                row(Icons.settings_outlined, l.settings, () => context.push('/settings')),
                if (demoActive) row(Icons.science_outlined, 'Demo: restaurant app', () => context.push('/owner')),
                if (user?.role == 'owner') row(Icons.store_outlined, l.ownerTitle, () => context.push('/owner')),
                row(Icons.support_agent, l.support, () => context.push('/support'), last: true),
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
                  if (user?.subscribed != true) Expanded(child: ElevatedButton(onPressed: () {
                    ref.read(wallFromProfileProvider.notifier).state = true;
                    openPaywall(ref.read);
                  }, child: Text(l.subscribe))),
                  if (user?.subscribed != true) const SizedBox(width: 8),
                  Expanded(child: OutlinedButton(onPressed: () => InAppPurchase.instance.restorePurchases(), child: Text(l.restore))),
                ]),
              ]),
            ),
            Padding(padding: const EdgeInsets.only(top: 18), child: Center(child: Text(l.prfFooter, style: const TextStyle(fontSize: 11, color: T.muted2)))),
            const SizedBox(height: 28),
          ]),
        ),
      ]),
    );
  }
}

/// "Profile photo" sheet: camera, library, (remove). The photo is stored under avatars/{uid}.jpg.
Future<void> showAvatarSheet(BuildContext context, WidgetRef ref) {
  final l = AppLocalizations.of(context)!;
  Future<void> pick(BuildContext ctx, bool camera) async {
    Navigator.pop(ctx);
    final messenger = ScaffoldMessenger.of(context);
    var dialogOpen = false;
    try {
      final f = await ref.read(photoPickerProvider).pick(camera: camera, maxWidth: 256);
      if (f == null) return;
      // Loading card while the photo uploads.
      dialogOpen = true;
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        useRootNavigator: true,
        builder: (_) => PopScope(
          canPop: false,
          child: Center(
            child: Container(
              key: const Key('avatarUploading'),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const CircularProgressIndicator(color: T.pink),
                const SizedBox(height: 14),
                Material(color: Colors.transparent, child: Text(Localizations.localeOf(context).languageCode == 'ja' ? '写真をアップロード中…' : 'Uploading photo…', style: TextStyle(fontWeight: FontWeight.w700, color: T.ink))),
              ]),
            ),
          ),
        ),
      );
      // The picture is small (256 px), so it is saved with the profile itself: it shows everywhere at once.
      final bytes = await f.readAsBytes();
      if (kDebugMode) debugPrint('AVATAR picked ${f.path} (${bytes.length} bytes)');
      final url = await avatarDataUrl(bytes);
      if (kDebugMode) debugPrint('AVATAR resized to ${url.length} characters, saving to the profile');
      await ref.read(repoProvider).updateProfile(avatar: url);
      if (kDebugMode) debugPrint('AVATAR saved');
      messenger.showSnackBar(SnackBar(content: Text(Localizations.localeOf(context).languageCode == 'ja' ? '写真を更新しました' : 'Photo updated')));
      if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
      dialogOpen = false;
    } catch (e) {
      if (dialogOpen && context.mounted) Navigator.of(context, rootNavigator: true).pop();
      if (kDebugMode) debugPrint('AVATAR failed: $e');
      messenger.showSnackBar(SnackBar(content: Text(kDebugMode ? 'Photo failed: $e' : errorText(context, e))));
    }
  }

  Widget option(IconData i, String t, String sub, VoidCallback f, {Key? key}) => InkWell(
        key: key,
        onTap: f,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(children: [
            Container(width: 48, height: 48, decoration: BoxDecoration(color: T.pinkL, borderRadius: BorderRadius.circular(14)), child: Icon(i, color: T.pink)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                Text(sub, style: const TextStyle(fontSize: 12, color: T.muted)),
              ]),
            ),
          ]),
        ),
      );
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.prfPhotoTitle, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20)),
          const SizedBox(height: 10),
          option(Icons.photo_camera_outlined, l.prfTakePhoto, l.prfTakePhotoSub, () => pick(ctx, true), key: const Key('avatarCamera')),
          option(Icons.file_upload_outlined, l.prfChoosePhoto, l.prfChoosePhotoSub, () => pick(ctx, false), key: const Key('avatarLibrary')),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(ctx),
              style: OutlinedButton.styleFrom(foregroundColor: T.ink, side: const BorderSide(color: T.border), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
              child: Text(l.cancel, style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
          ),
        ]),
      ),
    ),
  );
}
