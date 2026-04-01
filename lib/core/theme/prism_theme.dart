import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/palette.dart';

ThemeData buildPrismTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: PrismPalette.primary,
      primary: PrismPalette.primary,
      surface: PrismPalette.surface,
      onPrimary: Colors.white,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: PrismPalette.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: PrismPalette.surface,
      foregroundColor: PrismPalette.secondary,
      elevation: 0,
      centerTitle: true,
    ),
    cardTheme: CardThemeData(
      color: PrismPalette.surface,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: PrismPalette.primary,
      foregroundColor: Colors.white,
      elevation: 8,
    ),
  );

  final textTheme = GoogleFonts.notoSansDevanagariTextTheme(base.textTheme);

  return base.copyWith(
    textTheme: textTheme.copyWith(
      headlineLarge: textTheme.headlineLarge?.copyWith(
        fontWeight: FontWeight.bold,
        color: PrismPalette.secondary,
      ),
      titleLarge: textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w600,
        color: PrismPalette.secondary,
      ),
      bodyLarge: textTheme.bodyLarge?.copyWith(color: PrismPalette.secondary),
    ),
  );
}
