import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Favourite restaurant ids, kept on this phone.
class FavouritesNotifier extends StateNotifier<Set<String>> {
  FavouritesNotifier() : super(const {}) {
    _load();
  }
  Future<void> _load() async {
    try {
      final p = await SharedPreferences.getInstance();
      state = (p.getStringList('favourites') ?? const []).toSet();
    } catch (_) {}
  }

  Future<void> toggle(String id) async {
    final s = {...state};
    s.contains(id) ? s.remove(id) : s.add(id);
    state = s;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setStringList('favourites', s.toList());
    } catch (_) {}
  }
}

final favouritesProvider = StateNotifierProvider<FavouritesNotifier, Set<String>>((_) => FavouritesNotifier());

/// City chosen by the user (null = not chosen).
class CityNotifier extends StateNotifier<String?> {
  CityNotifier() : super(null) {
    _load();
  }
  Future<void> _load() async {
    try {
      state = (await SharedPreferences.getInstance()).getString('city');
    } catch (_) {}
  }

  Future<void> set(String city) async {
    state = city;
    try {
      await (await SharedPreferences.getInstance()).setString('city', city);
    } catch (_) {}
  }
}

final cityProvider = StateNotifierProvider<CityNotifier, String?>((_) => CityNotifier());

/// Small on-phone settings: GPS use, personalised offers, distance unit.
class LocalSettings {
  final bool gps;
  final bool personalised;
  final bool miles;
  const LocalSettings({this.gps = true, this.personalised = true, this.miles = false});
  LocalSettings copy({bool? gps, bool? personalised, bool? miles}) =>
      LocalSettings(gps: gps ?? this.gps, personalised: personalised ?? this.personalised, miles: miles ?? this.miles);
}

class LocalSettingsNotifier extends StateNotifier<LocalSettings> {
  LocalSettingsNotifier() : super(const LocalSettings()) {
    _load();
  }
  Future<void> _load() async {
    try {
      final p = await SharedPreferences.getInstance();
      state = LocalSettings(
          gps: p.getBool('s_gps') ?? true, personalised: p.getBool('s_personal') ?? true, miles: p.getBool('s_miles') ?? false);
    } catch (_) {}
  }

  Future<void> _save(String k, bool v) async {
    try {
      await (await SharedPreferences.getInstance()).setBool(k, v);
    } catch (_) {}
  }

  void setGps(bool v) {
    state = state.copy(gps: v);
    _save('s_gps', v);
  }

  void setPersonalised(bool v) {
    state = state.copy(personalised: v);
    _save('s_personal', v);
  }

  void setMiles(bool v) {
    state = state.copy(miles: v);
    _save('s_miles', v);
  }
}

final localSettingsProvider = StateNotifierProvider<LocalSettingsNotifier, LocalSettings>((_) => LocalSettingsNotifier());
