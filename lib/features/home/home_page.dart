import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/avatars.dart';
import '../../core/badges.dart';
import '../../core/constants.dart';
import '../../core/errors.dart';
import '../../core/icons.dart';
import '../../core/jst.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../services/location_service.dart';
import '../../services/providers.dart';
import 'drawer.dart';

/// true = fill the screen with sample data so every part is visible (name, savings, stamps, coupons, restaurants).
/// Set to false for real data.
const kHomeDemo = false;

String _t(String lang, String en, String ja) => lang == 'ja' ? ja : en;

/// Last known phone position (no permission prompt). null when unknown.
final _homePosProvider = FutureProvider.autoDispose<Position?>((_) async {
  try {
    return await Geolocator.getLastKnownPosition();
  } catch (_) {
    return null;
  }
});

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  static Restaurant _demoRest(String id, String ja, String en, int pct, String photo) => Restaurant(
        id: id, nameJa: ja, nameEn: en, category: '', address: '', photo: photo, status: 'approved',
        lat: 35.0, lng: 135.7, radiusM: 100, ratingAvg: 4.5, percent: pct, ratingCount: 10, minPurchase: 1000,
        discountDays: List.generate(7, (i) => i), hours: const {},
      );

  static Restaurant _demoNear(String id, String ja, String en, String cat, int pct, List<int> days) => Restaurant(
        id: id, nameJa: ja, nameEn: en, category: cat, address: '', photo: '', status: 'approved',
        lat: 35.0, lng: 135.7, radiusM: 100, ratingAvg: 4.5, percent: pct, ratingCount: 10, minPurchase: 1000,
        discountDays: days, hours: const {},
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final lang = ref.watch(localeProvider).languageCode;
    final user = ref.watch(userProvider).valueOrNull;
    final rests = kHomeDemo
        ? AsyncValue<List<Restaurant>>.data([
            _demoRest('d1', '牛かつ京都', 'Gyukatsu Kyoto', 15, ''),
            _demoRest('d2', '天ぷら近藤', 'Tempura Kondo', 20, ''),
            _demoRest('d3', '寿司さくら', 'Sushi Sakura', 18, ''),
          ])
        : ref.watch(restaurantsProvider);
    final unread = kHomeDemo ? 2 : (ref.watch(notificationsProvider).valueOrNull ?? const <AppNotification>[]).where((n) => !n.read).length;
    final visits = (ref.watch(visitsProvider).valueOrNull ?? const <Visit>[]).where((v) => v.status != 'cancelled');
    final saved = kHomeDemo ? 3440 : visits.fold<int>(0, (a, v) => a + v.discountAmount);
    final stamps = kHomeDemo
        ? [StampCard('a', 'A', 3), StampCard('b', 'B', 2), StampCard('c', 'C', 1)]
        : ref.watch(stampsProvider).valueOrNull ?? const <StampCard>[];
    final coupons = kHomeDemo
        ? [for (var i = 0; i < 4; i++) Coupon('c$i', 'r', 'R', 'available', 25, DateTime.now().add(const Duration(days: 27)))]
        : (ref.watch(couponsProvider).valueOrNull ?? const <Coupon>[]).where((c) => c.isAvailable).toList();
    final pos = ref.watch(_homePosProvider).valueOrNull;
    final now = jstNow();
    final hello = now.hour < 12 ? l.homeMorning : (now.hour < 18 ? l.homeAfternoon : l.homeEvening);
    final dayName = DateFormat('EEEE', lang).format(now);
    final name = kHomeDemo ? 'Hebert Vieira' : (user?.name ?? '');

    return Scaffold(
      backgroundColor: T.bg,
      body: SafeArea(
        child: rests.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ErrorRetry(message: errorText(context, e), retry: l.retry, onRetry: () => ref.invalidate(restaurantsProvider)),
          data: (list) {
            final today = kHomeDemo ? list : (list.where((r) => r.isDiscountDay(now)).toList()..sort((a, b) => b.percent.compareTo(a.percent)));
            final inProgress = stamps.where((s) => s.count > 0 && s.count < K.stampsForCoupon).toList();
            // Stamp tiles: one per level (3/4, 2/4, 1/4) with how many restaurants are at that level.
            final byLevel = <int, int>{};
            for (final s in inProgress) {
              byLevel[s.count] = (byLevel[s.count] ?? 0) + 1;
            }
            final levels = byLevel.keys.toList()..sort((a, b) => b.compareTo(a));
            final badge = badgeDefs[currentBadgeIndex(saved)];
            final near = <(Restaurant, double?)>[
              if (kHomeDemo) ...[
                (_demoNear('n1', '一蘭ラーメン', 'Ichiran Ramen', 'Ramen', 20, [1, 4]), 0.3),
                (_demoNear('n2', 'すし斎藤', 'Sushi Saito', 'Sushi', 25, [2, 5]), 0.7),
                (_demoNear('n3', '牛かつ京都', 'Gyukatsu Kyoto', 'Wagyu', 15, [0, 6]), 1.1),
              ] else
                for (final r in list) (r, pos == null ? null : LocationService.distance(pos.latitude, pos.longitude, r.lat, r.lng) / 1000),
            ];
            if (!kHomeDemo && pos != null) near.sort((a, b) => a.$2!.compareTo(b.$2!));
            near.removeRange(near.length < 10 ? near.length : 10, near.length);
            final bestPct = today.isEmpty ? 0 : today.map((r) => r.percent).reduce((a, b) => a > b ? a : b);
            final soonest = coupons.isEmpty ? 0 : coupons.map((c) => c.expiresAt.difference(DateTime.now()).inDays).reduce((a, b) => a < b ? a : b);

            return ListView(padding: const EdgeInsets.only(bottom: 16), children: [
              // Top bar: menu left, bell right.
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  InkWell(
                    onTap: () => shellKey.currentState?.openDrawer(),
                    child: const Padding(padding: EdgeInsets.all(4), child: _Burger()),
                  ),
                  InkWell(
                    key: const Key('bell'),
                    onTap: () => context.push('/notifications'),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Stack(clipBehavior: Clip.none, children: [
                        const Icn(Ic.bell, color: T.ink, size: 26),
                        if (unread > 0)
                          Positioned(
                            top: -3,
                            right: -3,
                            child: Container(
                              constraints: const BoxConstraints(minWidth: 14),
                              height: 14,
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              decoration: BoxDecoration(color: T.pink, borderRadius: BorderRadius.circular(7), border: Border.all(color: T.bg, width: 1.5)),
                              alignment: Alignment.center,
                              child: Text('$unread', style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w800)),
                            ),
                          ),
                      ]),
                    ),
                  ),
                ]),
              ),
              // Avatar, greeting, name, today pill.
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                child: Row(children: [
                  InkWell(
                    key: const Key('homeAvatar'),
                    customBorder: const CircleBorder(),
                    onTap: () => context.push('/profile'),
                    child: Container(
                      padding: const EdgeInsets.all(2.5),
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: T.pink),
                      child: CircleAvatar(
                        radius: 24,
                        backgroundColor: const Color(0xFF3A2A33),
                        child: Text(avatarEmoji(user?.avatar ?? '') ?? (name.characters.firstOrNull ?? '?'),
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(hello, style: const TextStyle(fontSize: 10.5, color: T.muted, letterSpacing: 1, fontWeight: FontWeight.w700)),
                      Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900, letterSpacing: -.4, height: 1.15)),
                    ]),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: T.pink, width: 1.2)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(l.homeToday, style: const TextStyle(fontSize: 8.5, color: T.muted, fontWeight: FontWeight.w800, letterSpacing: .6)),
                      Text(dayName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: T.pink)),
                    ]),
                  ),
                ]),
              ),
              // Total saved + badge + stamp levels.
              Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Colors.white, T.pinkDim]),
                  border: Border.all(color: T.pinkM.withValues(alpha: .6)),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [BoxShadow(color: Color(0x1AE8197A), blurRadius: 24, offset: Offset(0, 6))],
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  InkWell(
                    key: const Key('homeBadge'),
                    onTap: () => context.push('/badges'),
                    child: Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(l.homeTotalSaved, style: const TextStyle(fontSize: 9.5, color: T.muted, letterSpacing: 1.4, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 6),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(yen(saved), style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w900, letterSpacing: -1.5, height: 1)),
                          ),
                        ]),
                      ),
                      Column(mainAxisSize: MainAxisSize.min, children: [
                        BadgeMedal(badge, size: 78),
                        const SizedBox(height: 2),
                        Text(badge.name, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: badge.ink)),
                      ]),
                    ]),
                  ),
                  if (levels.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(height: 1, color: T.pinkM.withValues(alpha: .5)),
                    const SizedBox(height: 12),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text(l.homeStampsProgress, style: const TextStyle(fontSize: 9.5, color: T.muted, letterSpacing: 1.2, fontWeight: FontWeight.w800)),
                      InkWell(
                        key: const Key('stampsSeeAll'),
                        onTap: () => context.go('/stamps'),
                        child: Text(l.homeSeeAll, style: const TextStyle(fontSize: 11, color: T.pink, fontWeight: FontWeight.w800)),
                      ),
                    ]),
                    const SizedBox(height: 10),
                    Row(children: [
                      for (var i = 0; i < levels.length.clamp(0, 3); i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(
                          child: InkWell(
                            key: Key('level_${levels[i]}'),
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => context.go('/stamps'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: T.pinkM.withValues(alpha: .6))),
                              child: Column(children: [
                                Text.rich(TextSpan(children: [
                                  TextSpan(text: '${levels[i]}', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: T.ink)),
                                  const TextSpan(text: '/${K.stampsForCoupon}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: T.muted)),
                                ])),
                                const SizedBox(height: 3),
                                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                                  for (var d = 0; d < K.stampsForCoupon; d++)
                                    Container(width: 6, height: 6, margin: const EdgeInsets.symmetric(horizontal: 2), decoration: BoxDecoration(shape: BoxShape.circle, color: d < levels[i] ? T.pink : T.pinkM)),
                                ]),
                                const SizedBox(height: 4),
                                Text(
                                  byLevel[levels[i]] == 1 ? _t(lang, '1 restaurant', 'レストラン1軒') : _t(lang, '${byLevel[levels[i]]} restaurants', 'レストラン${byLevel[levels[i]]}軒'),
                                  style: const TextStyle(fontSize: 9.5, color: T.muted, fontWeight: FontWeight.w600),
                                ),
                              ]),
                            ),
                          ),
                        ),
                      ],
                    ]),
                  ],
                ]),
              ),
              // Coupons banner.
              if (coupons.isNotEmpty)
                InkWell(
                  key: const Key('couponBanner'),
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => context.push('/coupons'),
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: T.pinkDim,
                      border: Border.all(color: T.pinkM),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(color: T.pink, borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.confirmation_number_outlined, color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(l.homeCouponsReady(coupons.length).replaceFirst(RegExp(r'^1 coupon'), '1 coupon') + (coupons.length == 1 ? '!' : '!'),
                              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5, height: 1.2)),
                          Text(
                            _t(lang, '${coupons.first.percent}% off — $soonest days to expire', '${coupons.first.percent}%オフ — 期限まであと$soonest日'),
                            style: const TextStyle(fontSize: 11.5, color: T.muted, fontWeight: FontWeight.w600),
                          ),
                        ]),
                      ),
                      const Icn(Ic.chev, color: T.pink),
                    ]),
                  ),
                ),
              // Discount days today.
              if (today.isNotEmpty)
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  padding: const EdgeInsets.fromLTRB(16, 16, 0, 16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [T.pinkDim, T.pinkL]),
                    border: Border.all(color: T.pinkM.withValues(alpha: .7)),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(_t(lang, 'DISCOUNT DAYS TODAY', '今日の割引日'), style: const TextStyle(fontSize: 9.5, color: T.muted, letterSpacing: 1.2, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 4),
                            Text(_t(lang, '${today.length} Restaurants Active', '対象レストラン${today.length}軒'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, letterSpacing: -.3)),
                          ]),
                        ),
                        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                          Text(_t(lang, 'Discount up to', '最大割引'), style: const TextStyle(fontSize: 10.5, color: T.muted, fontWeight: FontWeight.w600)),
                          Text('$bestPct%', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: T.pink, height: 1, letterSpacing: -1)),
                        ]),
                      ]),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 168,
                      child: ListView(scrollDirection: Axis.horizontal, children: [
                        for (final r in today.take(8))
                          _TodayCard(
                            r: r,
                            lang: lang,
                            km: kHomeDemo
                                ? (r.id == 'd1' ? 1.1 : r.id == 'd2' ? 1.4 : 2.0)
                                : (pos == null ? null : LocationService.distance(pos.latitude, pos.longitude, r.lat, r.lng) / 1000),
                          ),
                      ]),
                    ),
                  ]),
                ),
              // Categories.
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
                child: Text(_t(lang, 'What would you like to eat?', '何を食べたい？'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: -.2)),
              ),
              SizedBox(
                height: 84,
                child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), children: [
                  for (final (icon, en, ja) in const [
                    (Icons.ramen_dining_outlined, 'Ramen', 'ラーメン'),
                    (Icons.set_meal_outlined, 'Sushi', '寿司'),
                    (Icons.lunch_dining_outlined, 'Tempura', '天ぷら'),
                    (Icons.outdoor_grill_outlined, 'BBQ', '焼肉'),
                    (Icons.coffee_outlined, 'Coffee', 'カフェ'),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: InkWell(
                        key: Key('cat_$en'),
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => context.go('/restaurants'),
                        child: SizedBox(
                          width: 62,
                          child: Column(children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: T.pinkM.withValues(alpha: .6))),
                              child: Icon(icon, color: T.pink, size: 26),
                            ),
                            const SizedBox(height: 6),
                            Text(_t(lang, en, ja), style: const TextStyle(fontSize: 11, color: T.pink, fontWeight: FontWeight.w700)),
                          ]),
                        ),
                      ),
                    ),
                ]),
              ),
              // Nearest restaurants: horizontal cards.
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text(_t(lang, 'Nearest Restaurants', '近くのレストラン'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: -.2)),
                  InkWell(
                    key: const Key('nearestSeeAll'),
                    onTap: () => context.go('/nearby'),
                    child: Text(_t(lang, 'See all', 'すべて見る'), style: const TextStyle(fontSize: 12, color: T.pink, fontWeight: FontWeight.w800)),
                  ),
                ]),
              ),
              if (near.isEmpty)
                EmptyState(icon: Icons.restaurant, text: l.noRestaurants)
              else
                SizedBox(
                  height: 232,
                  child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), children: [
                    for (final e in near) _NearCard(r: e.$1, km: e.$2, lang: lang),
                  ]),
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
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [bar(22), const SizedBox(height: 4.5), bar(22), const SizedBox(height: 4.5), bar(22)]);
  }
}

class _TodayCard extends StatelessWidget {
  final Restaurant r;
  final String lang;
  final double? km;
  const _TodayCard({required this.r, required this.lang, this.km});

  @override
  Widget build(BuildContext context) {
    const demoEmoji = {'d1': '🥩', 'd2': '🍤', 'd3': '🍣'};
    final emoji = kHomeDemo ? demoEmoji[r.id] : null;
    return Padding(
      padding: const EdgeInsets.only(right: 10, left: 0),
      child: InkWell(
        key: Key('today_${r.id}'),
        borderRadius: BorderRadius.circular(18),
        onTap: () => kHomeDemo ? null : context.push('/restaurant/${r.id}'),
        child: Container(
          width: 150,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: T.pinkM.withValues(alpha: .6))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: SizedBox(
                height: 70,
                width: double.infinity,
                child: emoji != null
                    ? Container(
                        decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF3B2A24), Color(0xFF6A3B2E)])),
                        alignment: Alignment.center,
                        child: Text(emoji, style: const TextStyle(fontSize: 34)))
                    : (r.photo.isEmpty
                        ? Container(color: T.pinkDim)
                        : Image.network(r.photo, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: T.pinkDim))),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(r.name(lang), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
                if (km != null) Text(_t(lang, '${km!.toStringAsFixed(1)} km away', 'ここから${km!.toStringAsFixed(1)}km'), style: const TextStyle(fontSize: 10.5, color: T.muted, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: T.pinkDim, borderRadius: BorderRadius.circular(10), border: Border.all(color: T.pink, width: 1)),
                    child: Text('${r.percent}% OFF', style: const TextStyle(color: T.pink, fontSize: 10, fontWeight: FontWeight.w900)),
                  ),
                  const Spacer(),
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(color: T.pinkDim, shape: BoxShape.circle, border: Border.all(color: T.pinkM)),
                    child: const Center(child: Icn(Ic.pin, size: 13, color: T.pink)),
                  ),
                ]),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _NearCard extends StatelessWidget {
  final Restaurant r;
  final double? km;
  final String lang;
  const _NearCard({required this.r, required this.km, required this.lang});

  @override
  Widget build(BuildContext context) {
    const demo = {
      'n1': ('🍜', Color(0xFFB5381C)),
      'n2': ('🍣', Color(0xFF1C3A5C)),
      'n3': ('🥩', Color(0xFF3B3A1C)),
    };
    final d = kHomeDemo ? demo[r.id] : null;
    final dayNames = [for (final i in (r.discountDays.toList()..sort())) DateFormat.E(lang).format(DateTime(2024, 1, 7 + i))];
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: InkWell(
        key: Key('near_${r.id}'),
        borderRadius: BorderRadius.circular(22),
        onTap: () => kHomeDemo ? null : context.push('/restaurant/${r.id}'),
        child: Container(
          width: 190,
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: T.pinkM.withValues(alpha: .6))),
          clipBehavior: Clip.antiAlias,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(
              height: 112,
              width: double.infinity,
              child: d != null
                  ? Container(
                      decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [d.$2, d.$2.withValues(alpha: .65)])),
                      alignment: Alignment.center,
                      child: Text(d.$1, style: const TextStyle(fontSize: 46)))
                  : (r.photo.isEmpty
                      ? Container(color: T.pinkDim)
                      : Image.network(r.photo, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: T.pinkDim))),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(r.name(lang), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                Text([if (r.category.isNotEmpty) r.category, if (km != null) '${km!.toStringAsFixed(1)} km'].join(' · '), style: const TextStyle(fontSize: 11.5, color: T.muted, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(spacing: 6, runSpacing: 4, children: [
                  for (final n in dayNames)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(color: T.pinkDim, borderRadius: BorderRadius.circular(10), border: Border.all(color: T.pinkM)),
                      child: Text(n, style: const TextStyle(fontSize: 10.5, color: T.pink, fontWeight: FontWeight.w800)),
                    ),
                ]),
              ]),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(color: T.pinkDim, borderRadius: BorderRadius.circular(10), border: Border.all(color: T.pinkM)),
                  child: Text.rich(TextSpan(children: [
                    TextSpan(text: '${r.percent}%', style: const TextStyle(color: T.pink, fontSize: 11, fontWeight: FontWeight.w900)),
                    const TextSpan(text: ' OFF', style: TextStyle(color: T.muted, fontSize: 9.5, fontWeight: FontWeight.w800)),
                  ])),
                ),
                const Spacer(),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(color: T.pinkDim, shape: BoxShape.circle, border: Border.all(color: T.pinkM)),
                  child: const Center(child: Icn(Ic.pin, size: 14, color: T.pink)),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
