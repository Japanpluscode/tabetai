import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants.dart';
import '../../core/errors.dart';
import '../../core/icons.dart';
import '../../core/labels.dart';
import '../../core/theme.dart';
import '../restaurants/discount_chips.dart';
import '../stamps/stamps_page.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../services/local_prefs.dart';
import '../../services/providers.dart';
import '../restaurants/restaurant_card.dart';

/// Opening this page counts as one "view" for the paywall (blueprint P1).
class RestaurantDetailPage extends ConsumerStatefulWidget {
  final String id;
  const RestaurantDetailPage({super.key, required this.id});
  @override
  ConsumerState<RestaurantDetailPage> createState() => _RestaurantDetailPageState();
}

class _RestaurantDetailPageState extends ConsumerState<RestaurantDetailPage> {
  String _menuCat = 'main';
  bool _showHours = false;
  // "See in English" (English app language only): translated texts by key, whether they are shown, and what is loading.
  final Map<String, Map<String, String>> _en = {};
  final Set<String> _showEn = {}, _loadingEn = {};

  Future<void> _toggleEn(String kind) async {
    if (_showEn.contains(kind)) {
      setState(() => _showEn.remove(kind));
      return;
    }
    if (!_en.containsKey(kind)) {
      setState(() => _loadingEn.add(kind));
      try {
        _en[kind] = await ref.read(translateServiceProvider).fetch(widget.id, kind);
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText(context, e))));
      }
      if (!mounted) return;
      _loadingEn.remove(kind);
    }
    setState(() {
      if (_en.containsKey(kind)) _showEn.add(kind);
    });
  }

  String _tr(String kind, String key, String original) => _showEn.contains(kind) ? (_en[kind]?[key] ?? original) : original;

  Widget _enButton(String kind, String lang) {
    if (lang != 'en') return const SizedBox.shrink();
    final on = _showEn.contains(kind), loading = _loadingEn.contains(kind);
    final label = on ? 'Show original' : (kind == 'menu' ? 'See menu in English' : 'See reviews in English');
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: InkWell(
          key: Key('translate_$kind'),
          onTap: loading ? null : () => _toggleEn(kind),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(color: on ? T.pink : T.pinkL, borderRadius: BorderRadius.circular(20), border: Border.all(color: T.pinkM)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (loading)
                const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: T.pink))
              else
                Icon(Icons.translate_rounded, size: 16, color: on ? Colors.white : T.pink),
              const SizedBox(width: 8),
              Text(loading ? 'Translating…' : label, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: on ? Colors.white : T.pink)),
            ]),
          ),
        ),
      ),
    );
  }
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _countView());
  }

  Future<void> _countView() async {
    final user = ref.read(userProvider).valueOrNull;
    if (user?.subscribed == true) return;
    final needs = await ref.read(paywallServiceProvider).registerView(widget.id);
    if (needs && mounted) ref.read(wallVisibleProvider.notifier).state = true;
  }

  String _hoursText(Restaurant r, int d, String lang) {
    if (r.hours.isEmpty) return lang == 'ja' ? '毎日営業' : 'Open daily';
    final ranges = (r.hours['$d'] as List?)?.cast<Map>();
    if (ranges == null || ranges.isEmpty) return lang == 'ja' ? '定休日' : 'Closed';
    return ranges.map((x) => '${x['open']} – ${x['close']}').join(', ');
  }

  void _showDish(Dish d) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (c) => SafeArea(
        minimum: const EdgeInsets.only(bottom: 20),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Center(child: Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 14), decoration: BoxDecoration(color: T.border, borderRadius: BorderRadius.circular(3)))),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: AspectRatio(
                aspectRatio: 16 / 10,
                child: d.photo.isEmpty
                    ? Container(color: T.pinkDim, child: const Icon(Icons.restaurant, color: T.pink, size: 40))
                    : Image.network(d.photo, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: T.pinkDim)),
              ),
            ),
            const SizedBox(height: 16),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: Text(_tr('menu', '${d.id}.name', d.name), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20))),
              const SizedBox(width: 12),
              if (d.price > 0) Text(yen(d.price), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: T.pink)),
            ]),
            if (d.description.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(_tr('menu', '${d.id}.description', d.description), style: const TextStyle(fontSize: 14, color: T.muted, height: 1.45)),
            ],
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final lang = ref.watch(localeProvider).languageCode;
    final rAsync = ref.watch(restaurantProvider(widget.id));
    final dishes = ref.watch(dishesProvider(widget.id)).valueOrNull ?? const <Dish>[];
    final reviews = ref.watch(reviewsProvider(widget.id)).valueOrNull ?? const <Review>[];
    final myUid = ref.watch(userProvider).valueOrNull?.uid;
    final nowJst = DateTime.now().toUtc().add(const Duration(hours: 9));
    final usedToday = (ref.watch(visitsProvider).valueOrNull ?? const <Visit>[]).any((v) {
      final t = v.createdAt.toUtc().add(const Duration(hours: 9));
      return v.rid == widget.id && const {'approved', 'edited', 'held'}.contains(v.status) && t.year == nowJst.year && t.month == nowJst.month && t.day == nowJst.day;
    });
    final stamps = ref.watch(stampsProvider).valueOrNull ?? const <StampCard>[];
    final coupons = ref.watch(couponsProvider).valueOrNull ?? const <Coupon>[];
    return rAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(appBar: AppBar(), body: ErrorRetry(message: loadErrorText(context, e), retry: l.retry, onRetry: () => ref.invalidate(restaurantProvider(widget.id)))),
      data: (r) {
        final today = r.isDiscountDay(jstNow());
        final my = stamps.where((s) => s.rid == r.id).fold<int>(0, (a, s) => a + s.count);
        final coupon = coupons.where((c) => c.rid == r.id && c.isAvailable).toList();
        final blocked = r.status != 'approved';
        final nowDow = jstNow().weekday % 7;
        int? nextDay;
        for (var i = 1; i <= 7; i++) {
          if (r.discountDays.contains((nowDow + i) % 7)) {
            nextDay = (nowDow + i) % 7;
            break;
          }
        }
        return Scaffold(
          backgroundColor: T.bg,
          body: ListView(padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 28), children: [
            SizedBox(
              height: 200,
              child: Stack(fit: StackFit.expand, children: [
                r.photo.isEmpty
                    ? Container(color: T.pinkDim)
                    : Image.network(r.photo, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: T.pinkDim)),
                Container(
                    decoration: const BoxDecoration(
                        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x66000000), Color(0x00000000), Color(0x66000000)]))),
                Positioned(
                  left: 16,
                  top: MediaQuery.of(context).padding.top + 8,
                  child: InkWell(
                    onTap: () => context.canPop() ? context.pop() : context.go('/home'),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(color: Colors.black.withValues(alpha: .35), borderRadius: BorderRadius.circular(12)),
                      alignment: Alignment.center,
                      child: const Icn(Ic.back, color: Colors.white, size: 20, stroke: 2),
                    ),
                  ),
                ),
                Positioned(
                  right: 16,
                  top: MediaQuery.of(context).padding.top + 8,
                  child: Consumer(builder: (context, ref, _) {
                    final fav = ref.watch(favouritesProvider).contains(r.id);
                    return InkWell(
                      onTap: () => ref.read(favouritesProvider.notifier).toggle(r.id),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(color: Colors.black.withValues(alpha: .35), borderRadius: BorderRadius.circular(12)),
                        alignment: Alignment.center,
                        child: Icon(fav ? Icons.favorite : Icons.favorite_border, color: fav ? T.pink : Colors.white, size: 22),
                      ),
                    );
                  }),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(r.nameJa, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: -.5)),
                    const SizedBox(height: 2),
                    Text([if (r.nameEn.isNotEmpty) r.nameEn, if (r.category.isNotEmpty) r.category].join(' · '),
                        style: const TextStyle(fontSize: 14, color: T.muted)),
                  ]),
                ),
                if (today)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: T.card2, borderRadius: BorderRadius.circular(14), border: Border.all(color: T.border)),
                  child: Text('${r.percentNow()}% ${l.rstOff}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: T.muted)),
                ),
              ]),
            ),
            Container(
              margin: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(l.detDiscountDays, style: const TextStyle(fontSize: 11, color: T.muted, fontWeight: FontWeight.w800, letterSpacing: .8))),
                  if (today)
                    Text(l.detTodayBanner, style: const TextStyle(fontSize: 12, color: T.green, fontWeight: FontWeight.w800))
                  else if (nextDay != null)
                    Text(l.detNext(dayNames(l, [nextDay])), style: const TextStyle(fontSize: 12, color: T.muted)),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                    child: DiscountChips(r, fontSize: 12.5),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () => launchUrl(Uri.parse('https://www.google.com/maps/search/?api=1&query=${r.lat},${r.lng}'), mode: LaunchMode.externalApplication),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(color: T.pinkL, borderRadius: BorderRadius.circular(12), border: Border.all(color: T.pinkM)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icn(Ic.pin, size: 14, color: T.pink),
                        const SizedBox(width: 6),
                        Text(l.detGoThere, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: T.pink)),
                      ]),
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  const Icon(Icons.shopping_bag_outlined, size: 16, color: T.pink),
                  const SizedBox(width: 8),
                  Expanded(child: Text(l.minPurchaseLong(yen(r.minPurchase)), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
                ]),
                if (r.address.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(children: [
                    const Icon(Icons.place_outlined, size: 16, color: T.pink),
                    const SizedBox(width: 8),
                    Expanded(child: Text(r.address, style: const TextStyle(fontSize: 12, color: T.muted))),
                  ]),
                ],
                const SizedBox(height: 8),
                InkWell(
                  key: const Key('hoursToggle'),
                  onTap: () => setState(() => _showHours = !_showHours),
                  child: Row(children: [
                    const Icon(Icons.schedule_rounded, size: 16, color: T.pink),
                    const SizedBox(width: 8),
                    Expanded(child: Text(lang == 'ja' ? '営業時間' : 'Opening hours', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))),
                    Icon(_showHours ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded, size: 20, color: T.muted),
                  ]),
                ),
                if (_showHours)
                  Padding(
                    key: const Key('hoursList'),
                    padding: const EdgeInsets.only(top: 8, left: 24),
                    child: Column(children: [
                      for (final d in const [1, 2, 3, 4, 5, 6, 0])
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(children: [
                            SizedBox(width: 56, child: Text(dayNames(l, [d]), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: d == nowDow ? T.pink : T.ink))),
                            Text(_hoursText(r, d, lang), style: TextStyle(fontSize: 12, color: d == nowDow ? T.pink : T.muted)),
                          ]),
                        ),
                    ]),
                  ),
              ]),
            ),
            Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: r.photo.isEmpty
                          ? Container(color: T.pinkDim)
                          : Image.network(r.photo, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: T.pinkDim)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(r.name(lang), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                      if (r.category.isNotEmpty) Text(r.category, style: const TextStyle(fontSize: 12, color: T.muted)),
                    ]),
                  ),
                  Text('${my.clamp(0, K.stampsForCoupon)}/${K.stampsForCoupon}', style: const TextStyle(color: T.muted, fontWeight: FontWeight.w700)),
                ]),
                const SizedBox(height: 12),
                StampSlots(my.clamp(0, K.stampsForCoupon)),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(value: my.clamp(0, K.stampsForCoupon) / K.stampsForCoupon, minHeight: 4, color: T.pink, backgroundColor: T.track),
                ),
                const SizedBox(height: 6),
                Text(my >= K.stampsForCoupon ? l.stampsUnlocked : l.stampsMoreVisit(K.stampsForCoupon - my),
                    style: const TextStyle(fontSize: 11, color: T.muted)),
                if (coupon.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  InkWell(
                    onTap: () => context.push('/coupon/${coupon.first.id}'),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(gradient: const LinearGradient(colors: [T.pink, T.pinkLight]), borderRadius: BorderRadius.circular(14)),
                      child: Text('${coupon.first.percent}% · ${l.couponRules}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
              child: Row(children: [
                Expanded(child: Text(l.detRatings, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: const Color(0xFFE4F6EC), borderRadius: BorderRadius.circular(12)),
                  child: Text('✓ ${l.detVerified}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: T.green)),
                ),
              ]),
            ),
            Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
              child: Row(children: [
                Column(children: [
                  Text(r.ratingCount == 0 ? '–' : r.ratingAvg.toStringAsFixed(1), style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w900, height: 1)),
                  const SizedBox(height: 6),
                  Row(children: [for (var i = 1; i <= 5; i++) Icon(Icons.star_rounded, size: 16, color: i <= r.ratingAvg.round() ? T.gold : T.track)]),
                  const SizedBox(height: 4),
                  Text(l.detRatingsCount(r.ratingCount), style: const TextStyle(fontSize: 11, color: T.muted)),
                ]),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(children: [
                    for (final e in (r.tagCounts.entries.where((e) => e.value > 0).toList()..sort((a, b) => b.value.compareTo(a.value))).take(3))
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Column(children: [
                          Row(children: [
                            Expanded(child: Text(ratingTagLabel(l, e.key), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))),
                            Text('${(e.value * 100 / (r.ratingCount == 0 ? 1 : r.ratingCount)).round().clamp(0, 100)}%',
                                style: const TextStyle(fontSize: 12, color: T.muted, fontWeight: FontWeight.w600)),
                          ]),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                                value: (e.value / (r.ratingCount == 0 ? 1 : r.ratingCount)).clamp(0.0, 1.0), minHeight: 5, color: T.pink, backgroundColor: T.track),
                          ),
                        ]),
                      ),
                  ]),
                ),
              ]),
            ),
            if (reviews.any((x) => x.comment.isNotEmpty)) _enButton('reviews', lang),
            for (final rv in reviews)
              Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Text(rv.uid == myUid ? l.reviewYou : (rv.name.isEmpty ? '—' : rv.name), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                    const SizedBox(width: 8),
                    for (var i = 1; i <= 5; i++) Icon(i <= rv.stars ? Icons.star_rounded : Icons.star_outline_rounded, size: 14, color: i <= rv.stars ? T.gold : T.muted2),
                    const Spacer(),
                    Text(timeAgo(l, rv.createdAt, DateTime.now()), style: const TextStyle(fontSize: 12, color: T.muted)),
                  ]),
                  if (rv.comment.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(_tr('reviews', rv.id, rv.comment), style: const TextStyle(fontSize: 14, height: 1.35)),
                  ],
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                    if (rv.tags.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: T.pinkL, borderRadius: BorderRadius.circular(12)),
                        child: Text(ratingTagLabel(l, rv.tags.first), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: T.pink)),
                      ),
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.check_rounded, size: 13, color: T.green),
                      const SizedBox(width: 3),
                      Text(l.detVerifiedVisit, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: T.green)),
                    ]),
                  ]),
                ]),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Container(
                decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: T.pinkM))),
                child: Row(children: [
                  for (final c in const ['main', 'starter', 'dessert', 'drinks'])
                    Expanded(
                      child: InkWell(
                        key: Key('menuTab_$c'),
                        onTap: () => setState(() => _menuCat = c),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: _menuCat == c ? T.pink : Colors.transparent, width: 2))),
                          child: Text(menuCategoryLabel(l, c),
                              style: TextStyle(fontSize: 14, fontWeight: _menuCat == c ? FontWeight.w800 : FontWeight.w500, color: _menuCat == c ? T.pink : T.muted)),
                        ),
                      ),
                    ),
                ]),
              ),
            ),
            if (dishes.isNotEmpty) _enButton('menu', lang),
            if (dishes.where((d) => d.category == _menuCat).isEmpty)
              Padding(padding: const EdgeInsets.all(28), child: Center(child: Text(l.noDishes, style: const TextStyle(color: T.muted))))
            else
              for (final d in dishes.where((d) => d.category == _menuCat))
                InkWell(
                  key: Key('dish_${d.name}'),
                  onTap: () => _showDish(d),
                  child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: T.border))),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(_tr('menu', '${d.id}.name', d.name), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                        if (d.description.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(_tr('menu', '${d.id}.description', d.description), style: const TextStyle(fontSize: 13, color: T.muted, height: 1.35)),
                        ],
                        if (d.price > 0) ...[
                          const SizedBox(height: 8),
                          Text(yen(d.price), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: T.pink)),
                        ],
                      ]),
                    ),
                    const SizedBox(width: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: SizedBox(
                        width: 76,
                        height: 76,
                        child: d.photo.isEmpty
                            ? Container(color: T.pinkDim)
                            : Image.network(d.photo, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: T.pinkDim)),
                      ),
                    ),
                  ]),
                ),
                ),
            if (!blocked)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                child: Column(children: [
                  ElevatedButton(key: const Key('scanHere'), onPressed: usedToday ? null : () => context.push('/scan?rid=${r.id}'), child: Text(usedToday ? l.usedTodayBtn : l.scanHere)),
                  if (usedToday) Padding(padding: const EdgeInsets.only(top: 10), child: Text(l.usedTodayNote, key: const Key('usedTodayNote'), textAlign: TextAlign.center, style: const TextStyle(color: T.muted, fontSize: 13, height: 1.4))),
                ]),
              ),
          ]),
        );
      },
    );
  }
}
