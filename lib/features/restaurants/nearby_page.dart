import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/icons.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../services/location_service.dart';
import '../../services/providers.dart';
import 'restaurant_card.dart';

/// Restaurants sorted by distance. Replace the list with google_maps_flutter markers
/// if you want a map (needs a Maps API key); the data and rules stay the same.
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
