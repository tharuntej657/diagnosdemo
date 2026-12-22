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
  // Liquid-glass hairlines (Convx BorderDark / BorderLight)
  final hair = d ? const Color(0x1FFFFFFF) : const Color(0x14000000);
  OutlineInputBorder ob(Color c, [double w = 1]) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: c, width: w));
  return base.copyWith(
    scaffoldBackgroundColor: Colors.transparent,
    textTheme: base.textTheme.apply(bodyColor: fg, displayColor: fg),
    appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent, elevation: 0, scrolledUnderElevation: 0, foregroundColor: fg),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: d ? Colors.white.withOpacity(.07) : Colors.white.withOpacity(.55),
      border: ob(hair),
      enabledBorder: ob(hair),
      focusedBorder: ob(C.teal.withOpacity(.9), 1.6),
      errorBorder: ob(C.rd.withOpacity(.8)),
      focusedErrorBorder: ob(C.rd, 1.6),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
      fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? C.teal : Colors.transparent),
      checkColor: const WidgetStatePropertyAll(Colors.white),
      side: BorderSide(color: muted0(d), width: 1.4),
    ),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: d ? C.cyan : C.teal)),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

Color muted0(bool d) => d ? const Color(0xFF9FB3CF) : const Color(0xFF5B6B86);
