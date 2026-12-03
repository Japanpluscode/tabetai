import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/avatars.dart';
import '../../core/badges.dart';
import '../../core/constants.dart';
import '../../core/errors.dart';
import '../../core/icons.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../services/local_prefs.dart';
import '../../services/providers.dart';
import '../restaurants/restaurant_card.dart';
import 'drawer.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final lang = ref.watch(localeProvider).languageCode;
    final user = ref.watch(userProvider).valueOrNull;
    final rests = ref.watch(restaurantsProvider);
    final unread = (ref.watch(notificationsProvider).valueOrNull ?? const <AppNotification>[]).where((n) => !n.read).length;
    final visits = (ref.watch(visitsProvider).valueOrNull ?? const <Visit>[]).where((v) => v.status != 'cancelled');
    final saved = visits.fold<int>(0, (a, v) => a + v.discountAmount);
    final stamps = ref.watch(stampsProvider).valueOrNull ?? const <StampCard>[];
    final coupons = (ref.watch(couponsProvider).valueOrNull ?? const <Coupon>[]).where((c) => c.isAvailable).toList();
    final now = jstNow();
    final hello = now.hour < 12 ? l.homeMorning : (now.hour < 18 ? l.homeAfternoon : l.homeEvening);
    final dayName = DateFormat('EEEE', lang).format(now);

    return Scaffold(
      backgroundColor: T.bg,
      body: SafeArea(
        child: rests.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ErrorRetry(message: errorText(context, e), retry: l.retry, onRetry: () => ref.invalidate(restaurantsProvider)),
          data: (list) {
            final today = list.where((r) => r.isDiscountDay(now)).toList()..sort((a, b) => b.percent.compareTo(a.percent));
            final inProgress = stamps.where((s) => s.count > 0 && s.count < K.stampsForCoupon).toList();
            return ListView(padding: const EdgeInsets.only(bottom: 16), children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  InkWell(
                    onTap: () => shellKey.currentState?.openDrawer(),
                    child: const Padding(padding: EdgeInsets.all(4), child: _Burger()),
                  ),
                  Flexible(
                    child: InkWell(
                      key: const Key('cityChip'),
                      onTap: () => context.push('/location'),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          const Icn(Ic.pin, size: 14, color: T.pink),
                          const SizedBox(width: 6),
                          Flexible(child: Text(ref.watch(cityProvider) ?? l.myLocation, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13))),
                        ]),
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () => context.push('/notifications'),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Stack(clipBehavior: Clip.none, children: [
                        const Icn(Ic.bell, color: T.ink),
                        if (unread > 0)
                          Positioned(
                            top: -4,
                            right: -6,
                            child: Container(
                              constraints: const BoxConstraints(minWidth: 16),
                              height: 16,
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              decoration: BoxDecoration(
                                  color: T.pink, borderRadius: BorderRadius.circular(8), border: Border.all(color: T.bg, width: 1.5)),
                              alignment: Alignment.center,
                              child: Text('$unread', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)),
                            ),
                          ),
                      ]),
                    ),
                  ),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Row(children: [
                  InkWell(
                    onTap: () => context.push('/profile'),
                    child: CircleAvatar(
                      radius: 28,
                      backgroundColor: T.pinkDim,
                      child: Text(avatarEmoji(user?.avatar ?? '') ?? ((user?.name ?? '?').characters.firstOrNull ?? '?'),
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: T.pink)),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(hello, style: const TextStyle(fontSize: 11, color: T.muted, letterSpacing: .8, fontWeight: FontWeight.w600)),
                      Text(user?.name ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -.3)),
                    ]),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .55), borderRadius: BorderRadius.circular(12), border: Border.all(color: T.border)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(l.homeToday, style: const TextStyle(fontSize: 9, color: T.muted, fontWeight: FontWeight.w700, letterSpacing: .5)),
                      Text(dayName,
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: today.isNotEmpty ? T.pink : T.muted)),
                    ]),
                  ),
                ]),
              ),
              Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .6),
                  border: Border.all(color: T.border),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: const [BoxShadow(color: Color(0x0FE8197A), blurRadius: 24, offset: Offset(0, 4))],
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  InkWell(
                    onTap: () => context.push('/badges'),
                    child: Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(l.homeTotalSaved, style: const TextStyle(fontSize: 10, color: T.muted, letterSpacing: 1.5, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(yen(saved), style: const TextStyle(fontSize: 42, fontWeight: FontWeight.w900, letterSpacing: -1.5, height: 1.05)),
                          ),
                        ]),
                      ),
                      Column(mainAxisSize: MainAxisSize.min, children: [
                        BadgeMedal(badgeDefs[currentBadgeIndex(saved)], size: 72),
                        const SizedBox(height: 4),
                        Text(badgeDefs[currentBadgeIndex(saved)].name, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: badgeDefs[currentBadgeIndex(saved)].ink)),
                      ]),
                    ]),
                  ),
                  if (inProgress.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Container(height: 1, color: T.border),
                    const SizedBox(height: 12),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text(l.homeStampsProgress, style: const TextStyle(fontSize: 10, color: T.muted, letterSpacing: 1.5, fontWeight: FontWeight.w700)),
                      InkWell(
                        onTap: () => context.go('/stamps'),
                        child: Text(l.homeSeeAll, style: const TextStyle(fontSize: 11, color: T.pink, fontWeight: FontWeight.w700)),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 70,
                      child: ListView(scrollDirection: Axis.horizontal, children: [
                        for (final s in inProgress.take(6))
                          Container(
                            width: 120,
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: T.card2, borderRadius: BorderRadius.circular(14)),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(s.restaurantName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                              const Spacer(),
                              Row(children: [
                                for (var i = 0; i < K.stampsForCoupon; i++)
                                  Container(
                                    width: 14,
                                    height: 14,
                                    margin: const EdgeInsets.only(right: 4),
                                    decoration: BoxDecoration(
                                        shape: BoxShape.circle, color: i < s.count ? T.pink : T.track),
                                  ),
                              ]),
                            ]),
                          ),
                      ]),
                    ),
                  ],
                ]),
              ),
              if (coupons.isNotEmpty)
                InkWell(
                  onTap: () => context.push('/coupons'),
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [T.pink, T.pinkLight]),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: const [BoxShadow(color: Color(0x52E8197A), blurRadius: 16, offset: Offset(0, 4))],
                    ),
                    child: Row(children: [
                      const Icon(Icons.confirmation_number_outlined, color: Colors.white),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(l.homeCouponsReady(coupons.length),
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
                      ),
                      const Icn(Ic.chev, color: Colors.white),
                    ]),
                  ),
                ),
              if (today.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                  child: Text(l.homeDiscountToday, style: const TextStyle(fontSize: 10, color: T.muted, letterSpacing: 1.5, fontWeight: FontWeight.w700)),
                ),
                SizedBox(
                  height: 150,
                  child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), children: [
                    for (final r in today.take(8)) _TodayCard(r: r, lang: lang),
                  ]),
                ),
              ],
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text(l.homeNearest, style: const TextStyle(fontSize: 10, color: T.muted, letterSpacing: 1.5, fontWeight: FontWeight.w700)),
                  InkWell(
                    onTap: () => context.go('/nearby'),
                    child: Text(l.homeSeeAll, style: const TextStyle(fontSize: 11, color: T.pink, fontWeight: FontWeight.w700)),
                  ),
                ]),
              ),
              if (list.isEmpty)
                EmptyState(icon: Icons.restaurant, text: l.noRestaurants)
              else
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(children: [for (final r in list.take(10)) RestaurantCard(r: r, lang: lang)]),
                ),
            ]);
          },
        ),
      ),
    );
  }
}

class _Burger extends StatelessWidget {
  const _Burger();
  @override
  Widget build(BuildContext context) {
    Widget bar(double w) => Container(width: w, height: 2.5, decoration: BoxDecoration(color: T.ink, borderRadius: BorderRadius.circular(2)));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [bar(22), const SizedBox(height: 4), bar(16), const SizedBox(height: 4), bar(22)]);
  }
}

class _TodayCard extends StatelessWidget {
  final Restaurant r;
  final String lang;
  const _TodayCard({required this.r, required this.lang});
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push('/restaurant/${r.id}'),
      child: Container(
        width: 200,
        margin: const EdgeInsets.only(right: 10),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: T.border)),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            height: 84,
            width: double.infinity,
            child: r.photo.isEmpty
                ? Container(color: T.pinkDim)
                : Image.network(r.photo, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: T.pinkDim)),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(children: [
              Expanded(child: Text(r.name(lang), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: T.pink, borderRadius: BorderRadius.circular(8)),
                child: Text('${r.percent}%', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}
