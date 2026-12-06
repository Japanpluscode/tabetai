import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/icons.dart';
import '../../core/categories.dart';
import '../../core/demo.dart';
import 'discount_chips.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../services/location_service.dart';
import '../../services/providers.dart';
import '../../services/local_prefs.dart';
import '../../core/jst.dart';

/// Map (OpenStreetMap, no key) plus restaurants sorted by distance.
class NearbyPage extends ConsumerStatefulWidget {
  const NearbyPage({super.key});
  @override
  ConsumerState<NearbyPage> createState() => _NearbyPageState();
}

class _NearbyPageState extends ConsumerState<NearbyPage> {
  LocStatus? _status;
  double? _lat, _lng;
  double _km = 5;
  bool _todayOnly = false;
  bool _grid = false;
  String? _cat;
  String? _sel; // restaurant whose card is open under the map

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await LocationService.status(request: true);
    if (s == LocStatus.ok) {
      try {
        final p = await LocationService.fix();
        _lat = p.latitude;
        _lng = p.longitude;
      } catch (_) {}
    }
    if (mounted) setState(() => _status = s);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final lang = ref.watch(localeProvider).languageCode;
    final rests =
        ref.watch(restaurantsProvider).valueOrNull ?? const <Restaurant>[];
    final withDist = <(Restaurant, double?)>[
      for (final r in rests)
        (
          r,
          _lat == null || demoActive
              ? null
              : LocationService.distance(_lat!, _lng!, r.lat, r.lng)
        )
    ];
    if (_lat != null && !demoActive)
      withDist.sort((a, b) => a.$2!.compareTo(b.$2!));
    final now = jstNow();
    final shown = withDist.where((e) {
      if (_todayOnly && !e.$1.isDiscountDay(now)) return false;
      if (_cat != null && e.$1.category != _cat) return false;
      if (!demoActive && e.$2 != null && e.$2! > _km * 1000) return false;
      return true;
    }).toList();
    final city = ref.watch(cityProvider);
    final cats = cuisineNames;
    final miles = ref.watch(localSettingsProvider).miles;
    String dist(double m) => miles
        ? '${(m / 1609.34).toStringAsFixed(1)} mi'
        : '${(m / 1000).toStringAsFixed(1)} km';
    Widget legend(Widget mark, String t) =>
        Row(mainAxisSize: MainAxisSize.min, children: [
          mark,
          const SizedBox(width: 6),
          Text(t, style: const TextStyle(fontSize: 11, color: T.muted)),
        ]);
    Widget toggleBtn(IconData i, bool on, VoidCallback f) => InkWell(
          onTap: f,
          child: Container(
            width: 44,
            height: 40,
            decoration: BoxDecoration(color: on ? T.pinkL : Colors.white),
            child: Icon(i, size: 20, color: on ? T.pink : T.muted),
          ),
        );
    Widget photo(Restaurant r, double size) => ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            width: size,
            height: size,
            child: r.photo.isEmpty
                ? Container(color: T.pinkDim)
                : Image.network(r.photo,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: T.pinkDim)),
          ),
        );
    Widget row(Restaurant r, double? m) {
      return InkWell(
        key: Key('near_${r.id}'),
        onTap: () => context.push('/restaurant/${r.id}'),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: T.border)),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            photo(r, 68),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.name(lang),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 16)),
                    const SizedBox(height: 2),
                    Row(children: [
                      Flexible(
                        child: Text(
                            '${cuisineLabel(context, r.category)}${m == null ? '' : ' · ${dist(m)}'} · ',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: T.muted, fontSize: 12.5)),
                      ),
                      const Icon(Icons.star_rounded, size: 14, color: T.gold),
                      Text(' ${r.ratingAvg.toStringAsFixed(1)} ',
                          style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: T.gold)),
                      Text('(${r.ratingCount})',
                          style:
                              const TextStyle(fontSize: 12.5, color: T.muted)),
                    ]),
                    const SizedBox(height: 8),
                    DiscountChips(r, fontSize: 11.5),
                  ]),
            ),
          ]),
        ),
      );
    }

    Widget cell(Restaurant r, double? m) => InkWell(
          key: Key('near_${r.id}'),
          onTap: () => context.push('/restaurant/${r.id}'),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: T.border)),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              AspectRatio(
                  aspectRatio: 1.6,
                  child:
                      LayoutBuilder(builder: (_, c) => photo(r, c.maxWidth))),
              const SizedBox(height: 10),
              Text(r.name(lang),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 14)),
              Text(
                  '${cuisineLabel(context, r.category)}${m == null ? '' : ' · ${dist(m)}'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: T.muted, fontSize: 12)),
              const SizedBox(height: 8),
              DiscountChips(r),
            ]),
          ),
        );

    return Scaffold(
      backgroundColor: T.bg,
      body: SafeArea(
        child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              Row(children: [
                Flexible(
                  child: InkWell(
                    key: const Key('nearCity'),
                    onTap: () => context.push('/location'),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icn(Ic.pin, size: 16, color: T.pink),
                        const SizedBox(width: 6),
                        Flexible(
                            child: Text(city ?? l.myLocation,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14))),
                      ]),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Row(children: [
                    toggleBtn(Icons.view_list_rounded, !_grid,
                        () => setState(() => _grid = false)),
                    toggleBtn(Icons.grid_view_rounded, _grid,
                        () => setState(() => _grid = true)),
                  ]),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: InkWell(
                      key: const Key('nearCategory'),
                      onTap: () async {
                        final v = await showModalBottomSheet<String>(
                          context: context,
                          backgroundColor: Colors.white,
                          builder: (ctx) => SafeArea(
                            child: ListView(shrinkWrap: true, children: [
                              ListTile(
                                  title: Text(l.allCategories),
                                  trailing: _cat == null
                                      ? const Icon(Icons.check, color: T.pink)
                                      : null,
                                  onTap: () => Navigator.pop(ctx, '')),
                              for (final c in cats)
                                ListTile(
                                    title: Text(cuisineLabel(context, c)),
                                    trailing: _cat == c
                                        ? const Icon(Icons.check, color: T.pink)
                                        : null,
                                    onTap: () => Navigator.pop(ctx, c)),
                            ]),
                          ),
                        );
                        if (v != null)
                          setState(() => _cat = v.isEmpty ? null : v);
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 9),
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: T.pink)),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Flexible(
                              child: Text(
                                  _cat == null
                                      ? l.allCategories
                                      : cuisineLabel(context, _cat!),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      color: T.pink,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13))),
                          const Icon(Icons.keyboard_arrow_down_rounded,
                              color: T.pink, size: 18),
                        ]),
                      ),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18)),
                child: Column(children: [
                  Row(children: [
                    Expanded(
                        child: Text(l.nbDistance,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 14))),
                    Text(
                        miles
                            ? '${(_km * 0.621371).toStringAsFixed(1)} mi'
                            : l.nbKm(_km == _km.roundToDouble()
                                ? _km.toStringAsFixed(0)
                                : _km.toStringAsFixed(1)),
                        style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            color: T.pink,
                            fontSize: 15)),
                  ]),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                        trackHeight: 4,
                        activeTrackColor: const Color(0xFF2979FF),
                        thumbColor: const Color(0xFF2979FF),
                        inactiveTrackColor: const Color(0xFFE0DADD)),
                    child: Slider(
                        value: _km,
                        min: .5,
                        max: 10,
                        divisions: 19,
                        onChanged: (v) => setState(() => _km = v)),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(miles ? '0.3 mi' : '0.5 km',
                              style: const TextStyle(
                                  fontSize: 10, color: T.muted2)),
                          Text(miles ? '6.2 mi' : '10 km',
                              style: const TextStyle(
                                  fontSize: 10, color: T.muted2)),
                        ]),
                  ),
                  Row(children: [
                    Expanded(
                        child: Text(l.rstDiscountOnly,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 14))),
                    Switch(
                        value: _todayOnly,
                        activeThumbColor: Colors.white,
                        activeTrackColor: T.pink,
                        inactiveTrackColor: const Color(0xFFD9D9D9),
                        inactiveThumbColor: Colors.white,
                        trackOutlineColor:
                            const WidgetStatePropertyAll(Colors.transparent),
                        onChanged: (v) => setState(() => _todayOnly = v)),
                  ]),
                ]),
              ),
              if (_status != null && _status != LocStatus.ok)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: ElevatedButton(
                    onPressed: () => _status == LocStatus.serviceOff
                        ? LocationService.openLocationSettings()
                        : LocationService.openAppSettings(),
                    child: Text(l.openSettings),
                  ),
                ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                    color: T.pinkL,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: T.border)),
                clipBehavior: Clip.antiAlias,
                child: Column(children: [
                  SizedBox(
                    height: 200,
                    child: LayoutBuilder(builder: (context, c) {
                      final size = Size(c.maxWidth, 200);
                      // Stable view: around the phone when known, else fit every restaurant (so pins never jump or fall off the map).
                      final pts = rests.isEmpty
                          ? shown.map((e) => e.$1).toList()
                          : rests;
                      final minLat = pts.isEmpty
                              ? 35.68
                              : pts.map((r) => r.lat).reduce(math.min),
                          maxLat = pts.isEmpty
                              ? 35.68
                              : pts.map((r) => r.lat).reduce(math.max);
                      final minLng = pts.isEmpty
                              ? 139.76
                              : pts.map((r) => r.lng).reduce(math.min),
                          maxLng = pts.isEmpty
                              ? 139.76
                              : pts.map((r) => r.lng).reduce(math.max);
                      final cLat =
                          (demoActive ? null : _lat) ?? (minLat + maxLat) / 2;
                      final cLng =
                          (demoActive ? null : _lng) ?? (minLng + maxLng) / 2;
                      final fitM = math.max(
                          math.max(
                                  (maxLat - minLat) * 110540,
                                  (maxLng - minLng) *
                                      111320 *
                                      math.cos(cLat * math.pi / 180)) /
                              2 *
                              1.25,
                          500.0);
                      final pxPerM = (size.height / 2 - 18) /
                          (_lat == null || demoActive ? fitM : _km * 1000);
                      Offset pos(double lat, double lng) {
                        final dx = (lng - cLng) *
                            111320 *
                            math.cos(cLat * math.pi / 180);
                        final dy = (lat - cLat) * 110540;
                        return Offset(size.width / 2 + dx * pxPerM,
                            size.height / 2 - dy * pxPerM);
                      }

                      return Stack(children: [
                        Positioned.fill(
                            child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => setState(() => _sel = null),
                                child: CustomPaint(painter: _MapPainter()))),
                        for (final e in shown)
                          Builder(builder: (_) {
                            final o = pos(e.$1.lat, e.$1.lng);
                            final hot = e.$1.isDiscountDay(now);
                            final picked = _sel == e.$1.id;
                            final d = hot ? 14.0 : 10.0;
                            final box = d + (hot || picked ? 16 : 0);
                            return Positioned(
                              left: o.dx - 20,
                              top: o.dy - 20,
                              width: 40,
                              height: 40,
                              child: GestureDetector(
                                key: Key('pin_${e.$1.id}'),
                                behavior: HitTestBehavior.opaque,
                                onTap: () => setState(() => _sel = e.$1.id),
                                child: Center(
                                  child: Container(
                                    width: box,
                                    height: box,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                        color: hot || picked
                                            ? T.pink.withValues(alpha: .22)
                                            : null,
                                        shape: BoxShape.circle,
                                        border: picked
                                            ? Border.all(
                                                color: T.pink, width: 1.5)
                                            : null),
                                    child: Container(
                                      width: d,
                                      height: d,
                                      decoration: BoxDecoration(
                                          color: hot
                                              ? T.pink
                                              : const Color(0xFFC5A3B8),
                                          shape: BoxShape.circle,
                                          border: hot
                                              ? Border.all(
                                                  color: Colors.white, width: 2)
                                              : null),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        Positioned(
                          left: size.width / 2 - 7,
                          top: size.height / 2 - 7,
                          child: Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                  color: T.pink,
                                  borderRadius: BorderRadius.circular(3),
                                  border: Border.all(
                                      color: Colors.white, width: 2))),
                        ),
                      ]);
                    }),
                  ),
                  if (_sel != null && shown.any((e) => e.$1.id == _sel))
                    Builder(builder: (_) {
                      final e = shown.firstWhere((e) => e.$1.id == _sel);
                      return Container(
                        key: const Key('mapCard'),
                        color: Colors.white,
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                        child: row(e.$1, e.$2),
                      );
                    }),
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    child: Wrap(spacing: 16, runSpacing: 4, children: [
                      legend(
                          Container(
                              width: 9,
                              height: 9,
                              decoration: const BoxDecoration(
                                  color: T.pink, shape: BoxShape.circle)),
                          l.nbLegendDiscount),
                      legend(
                          Container(
                              width: 9,
                              height: 9,
                              decoration: const BoxDecoration(
                                  color: Color(0xFFC5A3B8),
                                  shape: BoxShape.circle)),
                          l.nbLegendNone),
                      legend(
                          Container(
                              width: 9,
                              height: 9,
                              decoration: BoxDecoration(
                                  color: T.pink,
                                  borderRadius: BorderRadius.circular(2))),
                          l.nbLegendYou),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text.rich(TextSpan(children: [
                  TextSpan(
                      text: l.nbTitle,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w900)),
                  TextSpan(
                      text: '  (${shown.length})',
                      style: const TextStyle(
                          fontSize: 13,
                          color: T.muted,
                          fontWeight: FontWeight.w600)),
                ])),
              ),
              if (shown.isEmpty)
                SizedBox(
                    height: 160,
                    child:
                        EmptyState(icon: Icons.near_me, text: l.noRestaurants))
              else if (_grid)
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: .86,
                  children: [for (final e in shown) cell(e.$1, e.$2)],
                )
              else
                for (final e in shown) row(e.$1, e.$2),
            ]),
      ),
    );
  }
}

/// Soft pink street map: blocks, roads and a dashed search ring.
class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
        Offset.zero & size, Paint()..color = const Color(0xFFF8EDF3));
    final rnd = math.Random(11);
    final block = Paint()..color = const Color(0xFFEFD9E5);
    for (var i = 0; i < 16; i++) {
      final w = 36 + rnd.nextDouble() * 40;
      final h = 22 + rnd.nextDouble() * 28;
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(rnd.nextDouble() * (size.width - w),
                  rnd.nextDouble() * (size.height - h), w, h),
              const Radius.circular(3)),
          block);
    }
    final road = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..strokeWidth = 5;
    final thin = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..strokeWidth = 2.5;
    for (final x in [size.width * .22, size.width * .52, size.width * .8]) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height),
          x == size.width * .52 ? road : thin);
    }
    for (final y in [size.height * .3, size.height * .72]) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y),
          y == size.height * .3 ? road : thin);
    }
    final ring = Paint()
      ..color = const Color(0x55E8197A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.height / 2 - 12;
    const dashes = 48;
    for (var i = 0; i < dashes; i += 2) {
      canvas.drawArc(Rect.fromCircle(center: c, radius: r),
          i * 2 * math.pi / dashes, 2 * math.pi / dashes, false, ring);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
