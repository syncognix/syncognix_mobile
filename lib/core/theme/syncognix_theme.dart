import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SyncognixColors {
  const SyncognixColors._();

  // Brand Core
  static const Color background = Color(0xFF07110D);
  static const Color onyx = Color(0xFF0F1212);
  static const Color surface = Color(0xFF101C17);
  static const Color surfaceSoft = Color(0xFF131D19);
  static const Color surfaceElevated = Color(0xFF17251F);

  // Brand Greens
  static const Color primaryGreen = Color(0xFF78A984);
  static const Color mint = Color(0xFF82B8A5);
  static const Color brandFrom = Color(0xFF6FB39C);
  static const Color brandTo = Color(0xFF40806A);
  static const Color accentSoft = Color(0xFF1D2B27);
  static const Color accentText = Color(0xFF9ACBB9);

  // Neutrals & Borders
  static const Color white = Color(0xFFFFFFFF);
  static const Color foreground = Color(0xFFF6F9F8);
  static const Color mist = Color(0xFFE2E8E8);
  static const Color muted = Color(0xFFA9B5B1);
  static const Color line = Color(0xFF23352D);
  static const Color lineSubtle = Color(0x1FFFFFFF);

  // Semantic
  static const Color success = Color(0xFF4ADE80);
  static const Color warning = Color(0xFFFBBF24);
  static const Color danger = Color(0xFFF87171);

  static const LinearGradient brandGradient = LinearGradient(
    colors: [brandFrom, brandTo],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGlowGradient = LinearGradient(
    colors: [
      Color(0xFF0B1C15),
      background,
      Color(0xFF060E0B),
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

class SyncognixTheme {
  const SyncognixTheme._();

  static ThemeData get darkTheme {
    final baseTextTheme = GoogleFonts.interTextTheme(ThemeData.dark().textTheme);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: SyncognixColors.background,
      colorScheme: const ColorScheme.dark(
        primary: SyncognixColors.primaryGreen,
        onPrimary: SyncognixColors.background,
        secondary: SyncognixColors.mint,
        onSecondary: SyncognixColors.background,
        surface: SyncognixColors.surface,
        onSurface: SyncognixColors.white,
        error: SyncognixColors.danger,
        onError: SyncognixColors.background,
        outline: SyncognixColors.line,
      ),
      textTheme: baseTextTheme.copyWith(
        displayLarge: baseTextTheme.displayLarge?.copyWith(
          color: SyncognixColors.white,
          fontWeight: FontWeight.w700,
          letterSpacing: -1.2,
          height: 1.08,
        ),
        displayMedium: baseTextTheme.displayMedium?.copyWith(
          color: SyncognixColors.white,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.8,
          height: 1.12,
        ),
        headlineLarge: baseTextTheme.headlineLarge?.copyWith(
          color: SyncognixColors.white,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.6,
          height: 1.15,
        ),
        headlineMedium: baseTextTheme.headlineMedium?.copyWith(
          color: SyncognixColors.white,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
          height: 1.2,
        ),
        titleLarge: baseTextTheme.titleLarge?.copyWith(
          color: SyncognixColors.white,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
        titleMedium: baseTextTheme.titleMedium?.copyWith(
          color: SyncognixColors.white,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: baseTextTheme.bodyLarge?.copyWith(
          color: SyncognixColors.foreground,
          height: 1.55,
        ),
        bodyMedium: baseTextTheme.bodyMedium?.copyWith(
          color: SyncognixColors.muted,
          height: 1.5,
        ),
        labelLarge: baseTextTheme.labelLarge?.copyWith(
          color: SyncognixColors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: SyncognixColors.background,
        foregroundColor: SyncognixColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: SyncognixColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: SyncognixColors.line),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: SyncognixColors.surfaceSoft,
        hintStyle: const TextStyle(color: SyncognixColors.muted, fontSize: 14),
        labelStyle: const TextStyle(color: SyncognixColors.muted, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: SyncognixColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: SyncognixColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: SyncognixColors.primaryGreen, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: SyncognixColors.danger),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: SyncognixColors.line,
        thickness: 1,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: SyncognixColors.onyx,
        indicatorColor: SyncognixColors.accentSoft,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return GoogleFonts.inter(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? SyncognixColors.primaryGreen : SyncognixColors.muted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color: selected ? SyncognixColors.primaryGreen : SyncognixColors.muted,
          );
        }),
      ),
    );
  }
}
