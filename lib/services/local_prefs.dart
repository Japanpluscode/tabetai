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
