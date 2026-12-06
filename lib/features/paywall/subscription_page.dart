import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme.dart';
import '../../services/providers.dart';

/// Shown after paying and from the menu when the plan is active: a happy "you are in" page
/// with a link to manage the subscription in the Play Store / App Store.
class SubscriptionPage extends ConsumerWidget {
  const SubscriptionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ja = ref.watch(localeProvider).languageCode == 'ja';
    String t(String en, String jp) => ja ? jp : en;
    final user = ref.watch(userProvider).valueOrNull;
    final until = user?.subExpires == null ? null : DateFormat(ja ? 'y年M月d日' : 'MMM d, y', ja ? 'ja' : 'en').format(user!.subExpires!.toLocal());
    Widget perk(String emoji, String text) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            Container(width: 40, height: 40, decoration: BoxDecoration(color: T.pinkDim, borderRadius: BorderRadius.circular(12)), alignment: Alignment.center, child: Text(emoji, style: const TextStyle(fontSize: 20))),
            const SizedBox(width: 14),
            Expanded(child: Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700))),
          ]),
        );
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(children: [
        Container(
          width: double.infinity,
          clipBehavior: Clip.hardEdge,
          padding: EdgeInsets.fromLTRB(24, MediaQuery.of(context).padding.top + 16, 24, 34),
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [T.pink, T.pinkLight], begin: Alignment(-.5, -1), end: Alignment(.5, 1)),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
          ),
          child: Stack(children: [
            const Positioned(left: 8, top: 40, child: Text('🎉', style: TextStyle(fontSize: 34))),
            const Positioned(right: 14, top: 26, child: Text('✨', style: TextStyle(fontSize: 30))),
            const Positioned(right: 48, bottom: 8, child: Text('🌸', style: TextStyle(fontSize: 26))),
            const Positioned(left: 40, bottom: 4, child: Text('🌸', style: TextStyle(fontSize: 22))),
            Column(children: [
              Align(
                alignment: Alignment.centerLeft,
                child: InkWell(
                  key: const Key('subBack'),
                  onTap: () => context.canPop() ? context.pop() : context.go('/home'),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(width: 40, height: 40, decoration: BoxDecoration(color: Colors.white.withValues(alpha: .25), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.chevron_left_rounded, color: Colors.white, size: 26)),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: 92,
                height: 92,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: const Text('🍜', style: TextStyle(fontSize: 46)),
              ),
              const SizedBox(height: 16),
              Text(t('You are in!', 'ようこそ！'), key: const Key('subTitle'), style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: -.8)),
              const SizedBox(height: 6),
              Text(t('Tabetai is active. Eat more, pay less.', 'Tabetaiが有効になりました。'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
            ]),
          ]),
        ),
        Expanded(
          child: ListView(padding: const EdgeInsets.fromLTRB(24, 22, 24, 12), children: [
            perk('🏷️', t('Daily discounts at partner restaurants', '提携レストランで毎日割引')),
            perk('🎟️', t('Stamps and 25% coupons', 'スタンプと25%クーポン')),
            perk('🏆', t('Badges and monthly report', 'バッジと月次レポート')),
            if (until != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: T.pinkL, borderRadius: BorderRadius.circular(16)),
                child: Row(children: [
                  const Icon(Icons.event_available_rounded, color: T.pink),
                  const SizedBox(width: 10),
                  Expanded(child: Text(t('Renews or ends on $until', '更新・終了日：$until'), style: const TextStyle(fontWeight: FontWeight.w700))),
                ]),
              ),
            ],
          ]),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20, 4, 20, MediaQuery.of(context).padding.bottom + 12),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ElevatedButton(
              key: const Key('subHome'),
              onPressed: () => context.go('/home'),
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 56), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
              child: Text(t('Start saving', '使ってみる'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
            ),
            TextButton(
              key: const Key('subManage'),
              onPressed: () => launchUrl(
                Uri.parse(Platform.isIOS ? 'https://apps.apple.com/account/subscriptions' : 'https://play.google.com/store/account/subscriptions'),
                mode: LaunchMode.externalApplication,
              ),
              child: Text(t('Manage subscription in the store', 'ストアでサブスクリプションを管理'), style: const TextStyle(color: T.muted, fontWeight: FontWeight.w700)),
            ),
          ]),
        ),
      ]),
    );
  }
}
