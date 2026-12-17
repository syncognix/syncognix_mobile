import 'package:flutter/material.dart';

/// Official Syncognix Brand Design System (Dark & Light Themes)
/// Derived from https://syncognix.com/
class SyncognixColors {
  const SyncognixColors._();

  // Dark Brand Core
  static const Color background = Color(0xFF0B1010);
  static const Color onyx = Color(0xFF0F1212);
  static const Color surface = Color(0xFF151D1D);
  static const Color surfaceSoft = Color(0xFF192221);
  static const Color surfaceElevated = Color(0xFF1B2926);

  // Light Brand Core
  static const Color lightBackground = Color(0xFFF6F8F7);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceSoft = Color(0xFFEEF5F2);
  static const Color lightBorder = Color(0xFFD6E1DB);
  static const Color lightInk = Color(0xFF0B1010);
  static const Color lightMuted = Color(0xFF455650);
  static const Color lightAccentText = Color(0xFF2F6352);

  // Brand Greens
  static const Color primaryGreen = Color(0xFF91E3BC);
  static const Color mint = Color(0xFF8ED8BD);
  static const Color brandFrom = Color(0xFF6FB39C);
  static const Color brandTo = Color(0xFF15684F);
  static const Color accentSoft = Color(0xFF223E34);
  static const Color accentText = Color(0xFFACE6CC);

  // Neutrals & Borders
  static const Color white = Color(0xFFFFFFFF);
  static const Color foreground = Color(0xFFF6F8F7);
  static const Color mist = Color(0xFFE2E8E8);
  static const Color muted = Color(0xFFB1C1BD);
  static const Color line = Color(0xFF2C3836);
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
      Color(0xFF0D2119),
      Color(0xFF091611),
      background,
    ],
    stops: [0.0, 0.55, 1.0],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient lightHeroGlowGradient = LinearGradient(
    colors: [
      Color(0xFFE8F2EE),
      Color(0xFFF1F7F4),
      lightBackground,
    ],
    stops: [0.0, 0.55, 1.0],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Context-aware color helpers
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color bg(BuildContext context) =>
      isDark(context) ? background : lightBackground;

  static Color cardBg(BuildContext context, {bool highlighted = false}) {
    if (isDark(context)) {
      return highlighted ? surfaceElevated : surface;
    }
    return highlighted ? lightSurfaceSoft : lightSurface;
  }

  static Color surfaceSoftBg(BuildContext context) =>
      isDark(context) ? surfaceSoft : lightSurfaceSoft;

  static Color accentSoftBg(BuildContext context) =>
      isDark(context) ? accentSoft : lightSurfaceSoft;

  static Color footerBg(BuildContext context) =>
      isDark(context) ? onyx : lightSurfaceSoft;

  static Color border(BuildContext context) =>
      isDark(context) ? line : lightBorder;

  static Color textPrimary(BuildContext context) =>
      isDark(context) ? white : lightInk;

  static Color textSecondary(BuildContext context) =>
      isDark(context) ? muted : lightMuted;

  static Color chipText(BuildContext context) =>
      isDark(context) ? mist : lightInk;

  static Color brandAccent(BuildContext context) =>
      isDark(context) ? primaryGreen : brandTo;

  static Color onBrand(BuildContext context) =>
      isDark(context) ? background : white;

  static Color accentLabel(BuildContext context) =>
      isDark(context) ? accentText : lightAccentText;

  static Color navBg(BuildContext context) =>
      isDark(context) ? onyx : lightSurface;
}

class SyncognixTheme {
  const SyncognixTheme._();

  static final ThemeData darkTheme = _buildDarkTheme();
  static final ThemeData lightTheme = _buildLightTheme();

  static ThemeData _buildDarkTheme() {
    final baseTextTheme = ThemeData.dark().textTheme;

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
      appBarTheme: AppBarTheme(
        backgroundColor: SyncognixColors.background,
        foregroundColor: SyncognixColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: baseTextTheme.titleLarge?.copyWith(
            fontSize: 20, letterSpacing: -0.45, fontWeight: FontWeight.w700),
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
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
          borderSide:
              const BorderSide(color: SyncognixColors.primaryGreen, width: 1.5),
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
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color:
                selected ? SyncognixColors.primaryGreen : SyncognixColors.muted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color:
                selected ? SyncognixColors.primaryGreen : SyncognixColors.muted,
          );
        }),
      ),
    );
  }

  static ThemeData _buildLightTheme() {
    final baseTextTheme = ThemeData.light().textTheme;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: SyncognixColors.lightBackground,
      colorScheme: const ColorScheme.light(
        primary: SyncognixColors.brandTo,
        onPrimary: SyncognixColors.white,
        secondary: SyncognixColors.primaryGreen,
        onSecondary: SyncognixColors.lightInk,
        surface: SyncognixColors.lightSurface,
        onSurface: SyncognixColors.lightInk,
        error: Color(0xFFDC2626),
        onError: SyncognixColors.white,
        outline: SyncognixColors.lightBorder,
      ),
      textTheme: baseTextTheme.copyWith(
        displayLarge: baseTextTheme.displayLarge?.copyWith(
          color: SyncognixColors.lightInk,
          fontWeight: FontWeight.w700,
          letterSpacing: -1.2,
          height: 1.08,
        ),
        displayMedium: baseTextTheme.displayMedium?.copyWith(
          color: SyncognixColors.lightInk,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.8,
          height: 1.12,
        ),
        headlineLarge: baseTextTheme.headlineLarge?.copyWith(
          color: SyncognixColors.lightInk,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.6,
          height: 1.15,
        ),
        headlineMedium: baseTextTheme.headlineMedium?.copyWith(
          color: SyncognixColors.lightInk,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
          height: 1.2,
        ),
        titleLarge: baseTextTheme.titleLarge?.copyWith(
          color: SyncognixColors.lightInk,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
        titleMedium: baseTextTheme.titleMedium?.copyWith(
          color: SyncognixColors.lightInk,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: baseTextTheme.bodyLarge?.copyWith(
          color: SyncognixColors.lightInk,
          height: 1.55,
        ),
        bodyMedium: baseTextTheme.bodyMedium?.copyWith(
          color: SyncognixColors.lightMuted,
          height: 1.5,
        ),
        labelLarge: baseTextTheme.labelLarge?.copyWith(
          color: SyncognixColors.lightInk,
          fontWeight: FontWeight.w600,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: SyncognixColors.lightSurface,
        foregroundColor: SyncognixColors.lightInk,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: baseTextTheme.titleLarge?.copyWith(
            fontSize: 20, letterSpacing: -0.45, fontWeight: FontWeight.w700),
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: SyncognixColors.lightSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: SyncognixColors.lightBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: SyncognixColors.lightSurface,
        hintStyle:
            const TextStyle(color: SyncognixColors.lightMuted, fontSize: 14),
        labelStyle:
            const TextStyle(color: SyncognixColors.lightMuted, fontSize: 14),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: SyncognixColors.lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: SyncognixColors.lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: SyncognixColors.brandTo, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFDC2626)),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: SyncognixColors.lightBorder,
        thickness: 1,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: SyncognixColors.lightSurface,
        indicatorColor: SyncognixColors.lightSurfaceSoft,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color:
                selected ? SyncognixColors.brandTo : SyncognixColors.lightMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color:
                selected ? SyncognixColors.brandTo : SyncognixColors.lightMuted,
          );
        }),
      ),
    );
  }
}
