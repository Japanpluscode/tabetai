import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    return Scaffold(
      appBar: AppBar(title: Text(l.nearYou)),
      body: Column(children: [
        if (_status != null && _status != LocStatus.ok)
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: () => _status == LocStatus.serviceOff ? LocationService.openLocationSettings() : LocationService.openAppSettings(),
              child: Text(l.openSettings),
            ),
          ),
        Expanded(
          child: withDist.isEmpty
              ? EmptyState(icon: Icons.near_me, text: l.noRestaurants)
              : ListView(padding: const EdgeInsets.all(16), children: [
                  for (final e in withDist) RestaurantCard(r: e.$1, lang: lang, distanceM: e.$2),
                ]),
        ),
      ]),
    );
  }
}
