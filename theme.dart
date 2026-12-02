import 'package:flutter/material.dart';

class C {
  static const navy = Color(0xFF0B1F44), teal = Color(0xFF0FB5AE), cyan = Color(0xFF38BDF8);
  static const violet = Color(0xFF7C5CFF), ok = Color(0xFF16A34A), am = Color(0xFFF59E0B), rd = Color(0xFFE5484D);
}

bool isDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;
Color ink(BuildContext c) => isDark(c) ? const Color(0xFFEAF2FF) : C.navy;
Color muted(BuildContext c) => isDark(c) ? const Color(0xFF9FB3CF) : const Color(0xFF5B6B86);

ThemeData buildTheme(Brightness b) {
  final d = b == Brightness.dark;
  final base = ThemeData(
    brightness: b,
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: C.teal, brightness: b, primary: d ? C.cyan : C.navy),
  );
  final fg = d ? const Color(0xFFEAF2FF) : C.navy;
  return base.copyWith(
    scaffoldBackgroundColor: Colors.transparent,
    textTheme: base.textTheme.apply(bodyColor: fg, displayColor: fg),
    appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent, elevation: 0, scrolledUnderElevation: 0, foregroundColor: fg),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white.withOpacity(d ? .08 : .7),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
