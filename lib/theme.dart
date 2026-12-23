import 'package:flutter/material.dart';

/// DiagnoSphereX visual tokens. Light mode is deliberately the default.
class C {
  static const Color navy = Color(0xFF17243B);
  static const Color teal = Color(0xFF168F91);
  static const Color cyan = Color(0xFF55C9D5);
  static const Color violet = Color(0xFF8B7CE8);
  static const Color ok = Color(0xFF239B78);
  static const Color am = Color(0xFFD49A35);
  static const Color rd = Color(0xFFD85D68);
}

bool isDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;
Color ink(BuildContext c) => isDark(c) ? const Color(0xFFF3F5FA) : const Color(0xFF202B42);
Color muted(BuildContext c) => isDark(c) ? const Color(0xFFADB7C8) : const Color(0xFF758198);

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: C.teal,
    brightness: brightness,
    primary: dark ? const Color(0xFF72D5CC) : C.teal,
    secondary: C.violet,
    surface: dark ? const Color(0xFF172033) : const Color(0xFFF9FAFE),
  );
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: dark ? const Color(0xFF101827) : const Color(0xFFF4F6FC),
    fontFamily: 'Roboto',
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: dark ? const Color(0xFFF3F5FA) : const Color(0xFF202B42),
      displayColor: dark ? const Color(0xFFF3F5FA) : const Color(0xFF202B42),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: inkFrom(dark),
      elevation: 0,
      centerTitle: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? Colors.white.withOpacity(.055) : Colors.white.withOpacity(.72),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: dark ? Colors.white24 : const Color(0xFFDCE3EF))),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: dark ? Colors.white24 : const Color(0xFFDCE3EF))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: C.teal, width: 1.5)),
    ),
  );
}
Color inkFrom(bool dark) => dark ? const Color(0xFFF3F5FA) : const Color(0xFF202B42);
