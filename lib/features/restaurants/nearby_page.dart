import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../core/icons.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../services/location_service.dart';
import '../../services/providers.dart';
import '../../services/local_prefs.dart';
import '../../core/errors.dart';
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
    final rests = ref.watch(restaurantsProvider).valueOrNull ?? const <Restaurant>[];
    final withDist = <(Restaurant, double?)>[
      for (final r in rests) (r, _lat == null ? null : LocationService.distance(_lat!, _lng!, r.lat, r.lng))
    ];
    if (_lat != null) withDist.sort((a, b) => a.$2!.compareTo(b.$2!));
    final now = jstNow();
    final shown = withDist.where((e) {
      if (_todayOnly && !e.$1.isDiscountDay(now)) return false;
      if (_cat != null && e.$1.category != _cat) return false;
      if (e.$2 != null && e.$2! > _km * 1000) return false;
      return true;
    }).toList();
    final city = ref.watch(cityProvider);
    final cats = {for (final r in rests) if (r.category.isNotEmpty) r.category}.toList()..sort();
    final miles = ref.watch(localSettingsProvider).miles;
    String dist(double m) => miles ? '${(m / 1609.34).toStringAsFixed(1)} mi' : '${(m / 1000).toStringAsFixed(1)} km';
    Widget dot(Color c, {bool halo = false, double size = 14}) => Container(
          width: halo ? size + 14 : size,
          height: halo ? size + 14 : size,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: halo ? c.withValues(alpha: .25) : null, shape: BoxShape.circle),
          child: Container(width: size, height: size, decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2))),
        );
    Widget legend(Widget mark, String t) => Row(mainAxisSize: MainAxisSize.min, children: [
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
    Widget dayChip(int d, bool today) => Container(
          margin: const EdgeInsets.only(right: 6),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
              color: today ? T.pink : T.pinkL, borderRadius: BorderRadius.circular(12), border: Border.all(color: today ? T.pink : T.pinkM)),
          child: Text(dayNames(l, [d]), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: today ? Colors.white : T.muted)),
        );
    Widget offChip(int pct) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(color: T.card2, borderRadius: BorderRadius.circular(14), border: Border.all(color: T.border)),
          child: Text.rich(TextSpan(children: [
            TextSpan(text: '$pct%', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: T.muted)),
            TextSpan(text: ' ${l.rstOff}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 10, color: T.muted2)),
          ])),
        );
    Widget photo(Restaurant r, double size) => ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            width: size,
            height: size,
            child: r.photo.isEmpty
                ? Container(color: T.pinkDim)
                : Image.network(r.photo, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: T.pinkDim)),
          ),
        );
    Widget row(Restaurant r, double? m) {
      final todayDay = jstNow().weekday % 7;
      return InkWell(
        key: Key('near_${r.id}'),
        onTap: () => context.push('/restaurant/${r.id}'),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: T.border)),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            photo(r, 68),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(r.name(lang), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 2),
                Row(children: [
                  Flexible(
                    child: Text('${r.category}${m == null ? '' : ' · ${dist(m)}'} · ',
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: T.muted, fontSize: 12.5)),
                  ),
                  const Icon(Icons.star_rounded, size: 14, color: T.gold),
                  Text(' ${r.ratingAvg.toStringAsFixed(1)} ', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: T.gold)),
                  Text('(${r.ratingCount})', style: const TextStyle(fontSize: 12.5, color: T.muted)),
                ]),
                const SizedBox(height: 8),
                Wrap(runSpacing: 6, children: [
                  for (final d in r.discountDays) dayChip(d, d == todayDay),
                  offChip(r.percent),
                ]),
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
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: T.border)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              AspectRatio(aspectRatio: 1.6, child: LayoutBuilder(builder: (_, c) => photo(r, c.maxWidth))),
              const SizedBox(height: 10),
              Text(r.name(lang), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
              Text('${r.category}${m == null ? '' : ' · ${dist(m)}'}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: T.muted, fontSize: 12)),
              const SizedBox(height: 8),
              offChip(r.percent),
            ]),
          ),
        );

    return Scaffold(
      backgroundColor: T.bg,
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
          Row(children: [
            InkWell(
              key: const Key('nearCity'),
              onTap: () => context.push('/location'),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icn(Ic.pin, size: 16, color: T.pink),
                  const SizedBox(width: 6),
                  Text(city ?? l.myLocation, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                ]),
              ),
            ),
            const SizedBox(width: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Row(children: [
                toggleBtn(Icons.view_list_rounded, !_grid, () => setState(() => _grid = false)),
                toggleBtn(Icons.grid_view_rounded, _grid, () => setState(() => _grid = true)),
              ]),
            ),
            const Spacer(),
            InkWell(
              key: const Key('nearCategory'),
              onTap: () async {
                final v = await showModalBottomSheet<String>(
                  context: context,
                  backgroundColor: Colors.white,
                  builder: (ctx) => SafeArea(
                    child: ListView(shrinkWrap: true, children: [
                      ListTile(title: Text(l.allCategories), trailing: _cat == null ? const Icon(Icons.check, color: T.pink) : null, onTap: () => Navigator.pop(ctx, '')),
                      for (final c in cats) ListTile(title: Text(c), trailing: _cat == c ? const Icon(Icons.check, color: T.pink) : null, onTap: () => Navigator.pop(ctx, c)),
                    ]),
                  ),
                );
                if (v != null) setState(() => _cat = v.isEmpty ? null : v);
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: T.pink)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(_cat ?? l.allCategories, style: const TextStyle(color: T.pink, fontWeight: FontWeight.w700, fontSize: 13)),
                  const Icon(Icons.keyboard_arrow_down_rounded, color: T.pink, size: 18),
                ]),
              ),
            ),
          ]),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
            child: Column(children: [
              Row(children: [
                Expanded(child: Text(l.nbDistance, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14))),
                Text(miles ? '${(_km * 0.621371).toStringAsFixed(1)} mi' : l.nbKm(_km == _km.roundToDouble() ? _km.toStringAsFixed(0) : _km.toStringAsFixed(1)),
                    style: const TextStyle(fontWeight: FontWeight.w900, color: T.pink, fontSize: 15)),
              ]),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(trackHeight: 4, activeTrackColor: const Color(0xFF2979FF), thumbColor: const Color(0xFF2979FF), inactiveTrackColor: const Color(0xFFE0DADD)),
                child: Slider(value: _km, min: .5, max: 10, divisions: 19, onChanged: (v) => setState(() => _km = v)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text(miles ? '0.3 mi' : '0.5 km', style: const TextStyle(fontSize: 10, color: T.muted2)),
                  Text(miles ? '6.2 mi' : '10 km', style: const TextStyle(fontSize: 10, color: T.muted2)),
                ]),
              ),
              Row(children: [
                Expanded(child: Text(l.rstDiscountOnly, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14))),
                Switch(
                    value: _todayOnly,
                    activeThumbColor: Colors.white,
                    activeTrackColor: T.pink,
                    inactiveTrackColor: const Color(0xFFD9D9D9),
                    inactiveThumbColor: Colors.white,
                    trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
                    onChanged: (v) => setState(() => _todayOnly = v)),
              ]),
            ]),
          ),
          if (_status != null && _status != LocStatus.ok)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: ElevatedButton(
                onPressed: () => _status == LocStatus.serviceOff ? LocationService.openLocationSettings() : LocationService.openAppSettings(),
                child: Text(l.openSettings),
              ),
            ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(color: T.pinkL, borderRadius: BorderRadius.circular(18), border: Border.all(color: T.border)),
            clipBehavior: Clip.antiAlias,
            child: Column(children: [
              SizedBox(
                height: 200,
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: LatLng(_lat ?? (shown.isNotEmpty ? shown.first.$1.lat : 35.6812), _lng ?? (shown.isNotEmpty ? shown.first.$1.lng : 139.7671)),
                    initialZoom: 13.5,
                  ),
                  children: [
                    TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.tabetaiapp.app'),
                    MarkerLayer(markers: [
                      for (final e in shown)
                        Marker(
                          point: LatLng(e.$1.lat, e.$1.lng),
                          width: 36,
                          height: 36,
                          child: GestureDetector(
                            onTap: () => context.push('/restaurant/${e.$1.id}'),
                            child: e.$1.isDiscountDay(now) ? dot(T.pink, halo: true) : dot(const Color(0xFFC5A3B8), size: 12),
                          ),
                        ),
                      if (_lat != null)
                        Marker(
                            point: LatLng(_lat!, _lng!),
                            width: 18,
                            height: 18,
                            child: Container(decoration: BoxDecoration(color: T.pink, borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.white, width: 2)))),
                    ]),
                  ],
                ),
              ),
              Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Wrap(spacing: 16, runSpacing: 4, children: [
                  legend(Container(width: 9, height: 9, decoration: const BoxDecoration(color: T.pink, shape: BoxShape.circle)), l.nbLegendDiscount),
                  legend(Container(width: 9, height: 9, decoration: const BoxDecoration(color: Color(0xFFC5A3B8), shape: BoxShape.circle)), l.nbLegendNone),
                  legend(Container(width: 9, height: 9, decoration: BoxDecoration(color: T.pink, borderRadius: BorderRadius.circular(2))), l.nbLegendYou),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text.rich(TextSpan(children: [
              TextSpan(text: l.nbTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
              TextSpan(text: '  (${shown.length})', style: const TextStyle(fontSize: 13, color: T.muted, fontWeight: FontWeight.w600)),
            ])),
          ),
          if (shown.isEmpty)
            SizedBox(height: 160, child: EmptyState(icon: Icons.near_me, text: l.noRestaurants))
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
