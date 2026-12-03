import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/errors.dart';
import '../../core/icons.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../services/location_service.dart';
import '../../services/providers.dart';
import 'restaurant_card.dart';

enum SortMode { recommended, nearest, rated }

class RestaurantsPage extends ConsumerStatefulWidget {
  const RestaurantsPage({super.key});
  @override
  ConsumerState<RestaurantsPage> createState() => _RestaurantsPageState();
}

class _RestaurantsPageState extends ConsumerState<RestaurantsPage> {
  String _q = '';
  final Set<String> _cats = {};
  double? _maxKm;
  double? _minRating;
  int? _minDisc;
  double? _lat, _lng;
  bool _todayOnly = false;
  int? _day;
  bool _grid = true;
  SortMode _sort = SortMode.recommended;

  Future<void> _ensureLocation() async {
    if (_lat != null) return;
    try {
      if (await LocationService.status(request: true) == LocStatus.ok) {
        final p = await LocationService.fix();
        if (mounted)
          setState(() {
            _lat = p.latitude;
            _lng = p.longitude;
          });
      }
    } catch (_) {}
  }

  double? _dist(Restaurant r) => _lat == null
      ? null
      : LocationService.distance(_lat!, _lng!, r.lat, r.lng) / 1000;

  List<Restaurant> _apply(List<Restaurant> all, DateTime now) {
    final list = all.where((r) {
      if (_q.isNotEmpty &&
          !('${r.nameJa} ${r.nameEn} ${r.category}'
              .toLowerCase()
              .contains(_q.toLowerCase()))) return false;
      if (_cats.isNotEmpty && !_cats.contains(r.category)) return false;
      if (_todayOnly && !r.isDiscountDay(now)) return false;
      if (_day != null && !r.discountDays.contains(_day)) return false;
      if (_maxKm != null && (_dist(r) ?? 0) > _maxKm!) return false;
      if (_minRating != null && r.ratingAvg < _minRating!) return false;
      if (_minDisc != null && r.percent < _minDisc!) return false;
      return true;
    }).toList();
    switch (_sort) {
      case SortMode.recommended:
        list.sort((a, b) => b.percent != a.percent
            ? b.percent.compareTo(a.percent)
            : b.ratingAvg.compareTo(a.ratingAvg));
      case SortMode.rated:
        list.sort((a, b) => b.ratingAvg.compareTo(a.ratingAvg));
      case SortMode.nearest:
        if (_lat != null) list.sort((a, b) => _dist(a)!.compareTo(_dist(b)!));
    }
    return list;
  }

  Future<void> _openFilters(List<Restaurant> all, DateTime now) async {
    final l = AppLocalizations.of(context)!;
    final counts = <String, int>{};
    for (final r in all) {
      if (r.category.isNotEmpty)
        counts[r.category] = (counts[r.category] ?? 0) + 1;
    }
    final cats = counts.keys.toList()
      ..sort((a, b) => counts[b]!.compareTo(counts[a]!));
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) {
          void change(VoidCallback f) {
            setState(f);
            set(() {});
          }

          Widget caption(String t) => Padding(
                padding: const EdgeInsets.only(top: 14, bottom: 10),
                child: Text(t,
                    style: const TextStyle(
                        fontSize: 11,
                        color: T.muted,
                        fontWeight: FontWeight.w800,
                        letterSpacing: .8)),
              );
          Widget chip(String t, bool on, VoidCallback f, {int? n, Key? key}) =>
              InkWell(
                key: key,
                onTap: f,
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                  decoration: BoxDecoration(
                      color: on ? T.pink : T.pinkL.withValues(alpha: .5),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: on ? T.pink : T.pinkM)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(t,
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: on ? Colors.white : T.ink)),
                    if (n != null) ...[
                      const SizedBox(width: 6),
                      Text('$n',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: on ? Colors.white70 : T.muted)),
                    ],
                  ]),
                ),
              );
          final shown = _apply(all, now).length;
          return SafeArea(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 16, 10),
                child: Row(children: [
                  Expanded(
                      child: Text(l.fltTitle,
                          style: const TextStyle(
                              fontWeight: FontWeight.w900, fontSize: 21))),
                  InkWell(
                    key: const Key('fltClose'),
                    onTap: () => Navigator.pop(ctx),
                    customBorder: const CircleBorder(),
                    child: Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                            color: Color(0xFFF1E7EE), shape: BoxShape.circle),
                        child: const Icon(Icons.close, size: 18)),
                  ),
                ]),
              ),
              const Divider(height: 1, color: T.border),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        caption(l.fltFood),
                        Wrap(spacing: 8, runSpacing: 8, children: [
                          for (final c in cats)
                            chip(
                                c,
                                _cats.contains(c),
                                () => change(() => _cats.contains(c)
                                    ? _cats.remove(c)
                                    : _cats.add(c)),
                                n: counts[c],
                                key: Key('fltCat_$c')),
                        ]),
                        const Divider(height: 28, color: T.border),
                        Text(l.fltDistance,
                            style: const TextStyle(
                                fontSize: 11,
                                color: T.muted,
                                fontWeight: FontWeight.w800,
                                letterSpacing: .8)),
                        const SizedBox(height: 10),
                        Wrap(spacing: 8, runSpacing: 8, children: [
                          for (final km in const [1, 2, 5])
                            chip(l.fltUnder(km), _maxKm == km.toDouble(),
                                () async {
                              if (_maxKm == km.toDouble()) {
                                change(() => _maxKm = null);
                              } else {
                                await _ensureLocation();
                                change(() => _maxKm = km.toDouble());
                              }
                            }, key: Key('fltKm_$km')),
                        ]),
                        const Divider(height: 28, color: T.border),
                        Text(l.fltRating,
                            style: const TextStyle(
                                fontSize: 11,
                                color: T.muted,
                                fontWeight: FontWeight.w800,
                                letterSpacing: .8)),
                        const SizedBox(height: 10),
                        Wrap(spacing: 8, runSpacing: 8, children: [
                          for (final v in const [4.5, 4.7, 4.8])
                            chip(
                                '$v+ ★',
                                _minRating == v,
                                () => change(() =>
                                    _minRating = _minRating == v ? null : v),
                                key: Key('fltRating_$v')),
                        ]),
                        const Divider(height: 28, color: T.border),
                        Text(l.fltMinDisc,
                            style: const TextStyle(
                                fontSize: 11,
                                color: T.muted,
                                fontWeight: FontWeight.w800,
                                letterSpacing: .8)),
                        const SizedBox(height: 10),
                        Wrap(spacing: 8, runSpacing: 8, children: [
                          for (final v in const [15, 20, 25])
                            chip(
                                v == 25 ? '$v%' : '$v%+',
                                _minDisc == v,
                                () => change(
                                    () => _minDisc = _minDisc == v ? null : v),
                                key: Key('fltDisc_$v')),
                        ]),
                        const Divider(height: 28, color: T.border),
                        Text(l.fltSort,
                            style: const TextStyle(
                                fontSize: 11,
                                color: T.muted,
                                fontWeight: FontWeight.w800,
                                letterSpacing: .8)),
                        const SizedBox(height: 10),
                        Wrap(spacing: 8, runSpacing: 8, children: [
                          chip(l.sortRecommended, _sort == SortMode.recommended,
                              () => change(() => _sort = SortMode.recommended),
                              key: const Key('fltSortRec')),
                          chip(l.sortNearest, _sort == SortMode.nearest,
                              () async {
                            await _ensureLocation();
                            change(() => _sort = SortMode.nearest);
                          }, key: const Key('fltSortNear')),
                          chip(l.sortTop, _sort == SortMode.rated,
                              () => change(() => _sort = SortMode.rated),
                              key: const Key('fltSortTop')),
                        ]),
                      ]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    key: const Key('fltShow'),
                    onPressed: () => Navigator.pop(ctx),
                    style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        elevation: 6,
                        shadowColor: const Color(0x66E8197A)),
                    child: Text(l.fltShow(shown),
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 16)),
                  ),
                ),
              ),
            ]),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final lang = ref.watch(localeProvider).languageCode;
    final rests = ref.watch(restaurantsProvider);
    return Scaffold(
      backgroundColor: T.bg,
      body: SafeArea(
        child: rests.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ErrorRetry(
              message: loadErrorText(context, e),
              retry: l.retry,
              onRetry: () => ref.invalidate(restaurantsProvider)),
          data: (all) {
            final now = jstNow();
            final todayCount = all.where((r) => r.isDiscountDay(now)).length;
            final list = _apply(all, now);
            Widget pill(Widget child, {VoidCallback? onTap, bool on = false}) =>
                InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                        color: on ? T.pinkL : Colors.white,
                        borderRadius: BorderRadius.circular(14)),
                    child: child,
                  ),
                );
            return ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                children: [
                  Row(children: [
                    pill(Row(children: [
                      const Icn(Ic.pin, size: 16, color: T.pink),
                      const SizedBox(width: 6),
                      Text(l.tabRestaurants,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 13)),
                    ])),
                    const SizedBox(width: 8),
                    pill(
                        const Icon(Icons.grid_view_rounded,
                            size: 18, color: T.pink),
                        on: _grid,
                        onTap: () => setState(() => _grid = true)),
                    const SizedBox(width: 4),
                    pill(
                        const Icon(Icons.view_list_rounded,
                            size: 18, color: T.pink),
                        on: !_grid,
                        onTap: () => setState(() => _grid = false)),
                    const Spacer(),
                    pill(
                      Row(children: [
                        const Icn(Ic.filter, size: 16, color: T.ink),
                        const SizedBox(width: 6),
                        Text(l.fltFilter,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 13)),
                        if (_cats.isNotEmpty ||
                            _maxKm != null ||
                            _minRating != null ||
                            _minDisc != null ||
                            _sort != SortMode.recommended) ...[
                          const SizedBox(width: 6),
                          Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                  color: T.pink, shape: BoxShape.circle)),
                        ],
                      ]),
                      onTap: () => _openFilters(all, now),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  TextField(
                    onChanged: (v) => setState(() => _q = v),
                    decoration: InputDecoration(
                      prefixIcon: const Padding(
                          padding: EdgeInsets.all(14),
                          child: Icn(Ic.search, size: 18)),
                      hintText: l.rstSearch,
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18)),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(l.rstDiscountOnly,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 14)),
                                    Text(l.rstTodayCount(todayCount),
                                        style: const TextStyle(
                                            fontSize: 11, color: T.muted)),
                                    const SizedBox(height: 4),
                                    Text(l.rstFilterByDay,
                                        style: const TextStyle(
                                            fontSize: 11,
                                            color: T.pink,
                                            fontWeight: FontWeight.w800)),
                                  ]),
                            ),
                            Switch(
                                value: _todayOnly,
                                activeThumbColor: Colors.white,
                                activeTrackColor: T.pink,
                                onChanged: (v) =>
                                    setState(() => _todayOnly = v)),
                          ]),
                          const SizedBox(height: 10),
                          Row(children: [
                            for (var d = 0; d < 7; d++)
                              Expanded(
                                child: Padding(
                                  padding:
                                      EdgeInsets.only(right: d < 6 ? 6 : 0),
                                  child: InkWell(
                                    onTap: () => setState(
                                        () => _day = _day == d ? null : d),
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 8),
                                      decoration: BoxDecoration(
                                          color: _day == d ? T.pink : T.pinkL,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                              color: _day == d
                                                  ? T.pink
                                                  : T.border)),
                                      child: Column(children: [
                                        Text(dayLabel(l, d),
                                            style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                                color: _day == d
                                                    ? Colors.white
                                                    : T.muted)),
                                        Text(
                                            '${all.where((r) => r.discountDays.contains(d)).length}',
                                            style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w800,
                                                color: _day == d
                                                    ? Colors.white
                                                    : T.ink)),
                                      ]),
                                    ),
                                  ),
                                ),
                              ),
                          ]),
                        ]),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, 18, 0, 12),
                    child: Text.rich(TextSpan(children: [
                      TextSpan(
                          text: l.rstAll,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w900)),
                      TextSpan(
                          text: '  (${list.length})',
                          style: const TextStyle(fontSize: 13, color: T.muted)),
                    ])),
                  ),
                  if (list.isEmpty)
                    EmptyState(icon: Icons.restaurant, text: l.noRestaurants)
                  else if (_grid)
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: .72,
                      children: [
                        for (final r in list) RestaurantTile(r: r, lang: lang)
                      ],
                    )
                  else
                    for (final r in list) RestaurantCard(r: r, lang: lang),
                ]);
          },
        ),
      ),
    );
  }
}

String dayLabel(AppLocalizations l, int d) => dayNames(l, [d]);

/// Grid card from the mockup: photo, name, category, discount days, percent, pin.
class RestaurantTile extends StatelessWidget {
  final Restaurant r;
  final String lang;
  const RestaurantTile({super.key, required this.r, required this.lang});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final today = r.isDiscountDay(jstNow());
    return InkWell(
      onTap: () => context.push('/restaurant/${r.id}'),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: today
                ? Border.all(color: T.pink.withValues(alpha: .35))
                : null),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Stack(fit: StackFit.expand, children: [
              r.photo.isEmpty
                  ? Container(
                      color: T.pinkDim,
                      child: const Icon(Icons.restaurant, color: T.pink))
                  : Image.network(r.photo,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          Container(color: T.pinkDim)),
              if (today)
                Positioned(
                  left: 8,
                  top: 8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .9),
                        borderRadius: BorderRadius.circular(8)),
                    child: Text(l.rstOpenToday,
                        style: const TextStyle(
                            color: T.pink,
                            fontSize: 10,
                            fontWeight: FontWeight.w800)),
                  ),
                ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(r.name(lang),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 14)),
              Text(r.category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: T.muted)),
              const SizedBox(height: 6),
              Wrap(spacing: 4, runSpacing: 4, children: [
                for (final d in r.discountDays.take(4))
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                        color: d == jstNow().weekday % 7 ? T.pink : T.pinkL,
                        borderRadius: BorderRadius.circular(8)),
                    child: Text(dayLabel(l, d),
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: d == jstNow().weekday % 7
                                ? Colors.white
                                : T.pink)),
                  ),
              ]),
              const SizedBox(height: 6),
              Text('${r.percentNow()}% ${l.rstOff}',
                  style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: T.muted)),
            ]),
          ),
        ]),
      ),
    );
  }
}
