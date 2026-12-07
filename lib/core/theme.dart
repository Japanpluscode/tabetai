import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class T {
  static const pink = Color(0xFFE8197A);
  static const pinkLight = Color(0xFFF050A0);
  static const pinkDim = Color(0x1AE8197A);
  static const pinkL = Color(0xFFFDE8F2);
  static const pinkM = Color(0xFFF6B5D3);
  static const bg = Color(0xFFF7F0F5);
  static const card = Colors.white;
  static const card2 = Color(0xFFF2E8F0);
  static const card3 = Color(0xFFEAD8E8);
  static const border = Color(0x24DC78B4);
  static const ink = Color(0xFF1A1010);
  static const muted = Color(0xFF9A6080);
  static const muted2 = Color(0xFFC8A0C0);
  static const green = Color(0xFF00A86B);
  static const greenDim = Color(0x1F00A86B);
  static const gold = Color(0xFFF5B301);
  static const error = Color(0xFFC92A2A);
  static const headerA = Color(0xFFF9D5E8);
  static const headerB = Color(0xFFEDD5F5);
  static const dotOff = Color(0xFFE3D2DE);
  static const rMut = Color(0xFF7A6B73);
  static const rLine = Color(0xFFF0E3EC);
  static const ok = Color(0xFF1E9E5A);
  static const okL = Color(0xFFE4F6EC);
  static const warn = Color(0xFFB86E00);
  static const warnL = Color(0xFFFFF3DC);
  static const track = Color(0xFFEADCE6);
  // Old names, kept so existing screens keep compiling.
  static const orange = pink;
  static const mute = muted;
  static const red = error;

  static const headerGradient = LinearGradient(
    begin: Alignment(-0.34, -0.94),
    end: Alignment(0.34, 0.94),
    colors: [headerA, headerB],
  );
}

/// Logo only: M PLUS Rounded 1c, weight 900 (bundled in assets/fonts), letter-spacing -0.6.
TextStyle logoStyle({double size = 20, Color color = T.pink}) =>
    TextStyle(fontFamily: 'MPlusRounded1c', fontSize: size, fontWeight: FontWeight.w900, letterSpacing: -0.6, color: color);

ThemeData buildTheme(Locale locale) {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: T.pink, primary: T.pink, surface: T.bg),
    scaffoldBackgroundColor: T.bg,
  );
  final text = locale.languageCode == 'ja'
      ? GoogleFonts.notoSansJpTextTheme(base.textTheme)
      : base.textTheme.apply(fontFamily: 'Poppins');
  return base.copyWith(
    textTheme: text.apply(bodyColor: T.ink, displayColor: T.ink),
    appBarTheme: const AppBarTheme(
      backgroundColor: T.bg,
      elevation: 0,
      foregroundColor: T.ink,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: T.pink, width: 1.5)),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: T.error)),
      focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: T.error)),
      labelStyle: const TextStyle(color: T.muted),
      hintStyle: const TextStyle(color: T.muted2),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: T.ink,
        minimumSize: const Size.fromHeight(52),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
      ),
    ),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: T.pink, textStyle: const TextStyle(fontWeight: FontWeight.w800))),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: T.orange,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        elevation: 0,
        shadowColor: const Color(0x52E8197A),
      ),
    ),
  );
}
