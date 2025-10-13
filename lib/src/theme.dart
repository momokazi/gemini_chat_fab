import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

ThemeData appTheme() {
  // 1 primary + 2-3 neutrals + 1 accent
  const primary = Color(0xFF2D6CF6); // brand blue
  const neutralBg = Color(0xFFF7F8FB); // light surface
  const neutralSurface = Color(0xFFFFFFFF);
  const neutralText = Color(0xFF0F172A); // slate-900
  const accent = Color(0xFF0BBFA5); // teal accent

  final scheme = ColorScheme.fromSeed(
    seedColor: primary,
    primary: primary,
    secondary: accent,
    brightness: Brightness.light,
    background: neutralBg,
    surface: neutralSurface,
    onBackground: neutralText,
    onSurface: neutralText,
  );

  final textTheme = TextTheme(
    headlineSmall: GoogleFonts.inter(
      fontWeight: FontWeight.w700,
      color: scheme.onBackground,
    ),
    bodyMedium: GoogleFonts.inter(
      height: 1.5,
      fontSize: 15,
      color: scheme.onSurface,
    ),
    labelLarge: GoogleFonts.inter(
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
      color: scheme.onPrimary,
    ),
  );

  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      centerTitle: true,
      elevation: 0,
      backgroundColor: neutralSurface,
      surfaceTintColor: neutralSurface,
      titleTextStyle: GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: neutralText,
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      hintStyle: TextStyle(color: Color(0xFF64748B)),
    ),
  );
}
