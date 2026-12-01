import 'dart:ui';
import 'package:shared_preferences/shared_preferences.dart';

/// Phone language Japanese -> ja. Anything else -> en. A manual choice overrides.
class LocaleService {
  static const _key = 'tabetai_lang';

  /// [phone] is injectable for tests; defaults to the real phone language.
  static Locale fromPhone([Locale? phone]) {
    final code = (phone ?? PlatformDispatcher.instance.locale).languageCode;
    return Locale(code == 'ja' ? 'ja' : 'en');
  }

  static Future<Locale> load([Locale? phone]) async {
    final p = await SharedPreferences.getInstance();
    final saved = p.getString(_key);
    if (saved == 'ja' || saved == 'en') return Locale(saved!);
    return fromPhone(phone);
  }

  static Future<void> save(String code) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, code);
  }
}
