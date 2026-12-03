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
import 'restaurant_card.dart';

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
      if (e.$2 != null && e.$2! > _km * 1000) return false;
      return true;
    }).toList();
    return Scaffold(
      backgroundColor: T.bg,
      body: SafeArea(child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
            child: Column(children: [
              Row(children: [
                const Icn(Ic.pin, size: 18, color: T.pink),
                const SizedBox(width: 8),
                Expanded(child: Text(l.nearYou, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18))),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                Text(l.nbDistance, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                Expanded(
                  child: Slider(value: _km, min: .5, max: 10, divisions: 19, activeColor: T.pink, onChanged: (v) => setState(() => _km = v)),
                ),
                Text(l.nbKm(_km.toStringAsFixed(1)), style: const TextStyle(fontWeight: FontWeight.w800, color: T.pink, fontSize: 13)),
              ]),
              Row(children: [
                Expanded(child: Text(l.rstDiscountOnly, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13))),
                Switch(value: _todayOnly, activeThumbColor: Colors.white, activeTrackColor: T.pink, onChanged: (v) => setState(() => _todayOnly = v)),
              ]),
            ]),
          ),
        ),
        if (_status != null && _status != LocStatus.ok)
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: () => _status == LocStatus.serviceOff ? LocationService.openLocationSettings() : LocationService.openAppSettings(),
              child: Text(l.openSettings),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: SizedBox(
            height: 200,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: LatLng(_lat ?? (shown.isNotEmpty ? shown.first.$1.lat : 35.6812), _lng ?? (shown.isNotEmpty ? shown.first.$1.lng : 139.7671)),
                  initialZoom: 13.5,
                ),
                children: [
                  TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.tabetaiapp.app'),
                  MarkerLayer(markers: [
                    if (_lat != null)
                      Marker(point: LatLng(_lat!, _lng!), width: 18, height: 18, child: Container(decoration: BoxDecoration(color: const Color(0xFF1E88E5), shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3)))),
                    for (final e in shown)
                      Marker(
                        point: LatLng(e.$1.lat, e.$1.lng),
                        width: 40,
                        height: 40,
                        child: GestureDetector(
                          onTap: () => context.push('/restaurant/${e.$1.id}'),
                          child: const Icon(Icons.location_on, color: T.pink, size: 40),
                        ),
                      ),
                  ]),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: shown.isEmpty
              ? EmptyState(icon: Icons.near_me, text: l.noRestaurants)
              : ListView(padding: const EdgeInsets.all(16), children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(l.nbCount(shown.length), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                  ),
                  for (final e in shown) RestaurantCard(r: e.$1, lang: lang, distanceM: e.$2),
                ]),
        ),
      ])),
    );
  }
}
