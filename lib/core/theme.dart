import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class T {
  static const orange = Color(0xFFE8197A);
  static const bg = Color(0xFFF7F0F5);
  static const ink = Color(0xFF241A21);
  static const mute = Color(0xFF7A6B75);
  static const card = Colors.white;
  static const green = Color(0xFF1E9E5A);
  static const red = Color(0xFFD93B3B);
}

ThemeData buildTheme(Locale locale) {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: T.orange, primary: T.orange),
    scaffoldBackgroundColor: T.bg,
  );
  final text = locale.languageCode == 'ja'
      ? GoogleFonts.notoSansJpTextTheme(base.textTheme)
      : GoogleFonts.interTextTheme(base.textTheme);
  return base.copyWith(
    textTheme: text.apply(bodyColor: T.ink, displayColor: T.ink),
    appBarTheme: const AppBarTheme(
      backgroundColor: T.bg,
      elevation: 0,
      foregroundColor: T.ink,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: T.orange,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
  );
}
