import 'dart:ui';
import 'package:shared_preferences/shared_preferences.dart';

/// Phone language Japanese -> ja. Anything else -> en. A manual choice overrides.
class LocaleService {
  static const _key = 'tabetai_lang';

  static Locale fromPhone() {
    final code = PlatformDispatcher.instance.locale.languageCode;
    return Locale(code == 'ja' ? 'ja' : 'en');
  }

  static Future<Locale> load() async {
    final p = await SharedPreferences.getInstance();
    final saved = p.getString(_key);
    if (saved == 'ja' || saved == 'en') return Locale(saved!);
    return fromPhone();
  }

  static Future<void> save(String code) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, code);
  }
}
