import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';

/// A random id made once per install. It tells two phones apart (the Android "build id" is the same on
/// many phones, so it cannot be used). A reinstall makes a new id, which means one more SMS code. That is intended.
class DeviceIdService {
  static const _key = 'tabetai_device_id';
  static String? _cached;

  static String generate([Random? rng]) {
    final r = rng ?? Random.secure();
    return List.generate(32, (_) => r.nextInt(16).toRadixString(16)).join();
  }

  static Future<String> get() async {
    if (_cached != null) return _cached!;
    final p = await SharedPreferences.getInstance();
    var id = p.getString(_key);
    if (id == null || id.length < 8) {
      id = generate();
      await p.setString(_key, id);
    }
    return _cached = id;
  }

  /// For tests.
  static void resetCache() => _cached = null;
}
