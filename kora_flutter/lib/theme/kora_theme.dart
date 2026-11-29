import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class KoraColors {
  // Brand & Semantic
  static const Color accentStart = Color(0xFF4F46E5);
  static const Color accentEnd = Color(0xFF7C3AED);
  static const Color success = Color(0xFF16A34A);
  static const Color onSuccess = Color(0xFF272727);
  static const Color warning = Color(0xFFD97706);
  static const Color onWarning = Color(0xFF2A2A2A);

  // Light Palette
  static const Color lightPrimary = Color(0xFF4338CA);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightPrimaryContainer = Color(0xFFEEF2FF);
  static const Color lightOnPrimaryContainer = Color(0xFF312E81);
  static const Color lightSecondary = Color(0xFF52525B);
  static const Color lightOnSecondary = Color(0xFFFFFFFF);
  static const Color lightSecondaryContainer = Color(0xFFF4F4F5);
  static const Color lightOnSecondaryContainer = Color(0xFF27272A);
  static const Color lightError = Color(0xFFDC2626);
  static const Color lightOnError = Color(0xFFFFFFFF);
  static const Color lightErrorContainer = Color(0xFFFEE2E2);
  static const Color lightOnErrorContainer = Color(0xFF991B1B);
  static const Color lightBackground = Color(0xFFF5F5F7);
  static const Color lightOnBackground = Color(0xFF111114);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceDim = Color(0xFFE8E8ED);
  static const Color lightSurfaceBright = Color(0xFFFFFFFF);
  static const Color lightSurfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color lightSurfaceContainerLow = Color(0xFFFFFFFF);
  static const Color lightSurfaceContainer = Color(0xFFF2F2F6);
  static const Color lightSurfaceContainerHigh = Color(0xFFE6E6EC);
  static const Color lightSurfaceContainerHighest = Color(0xFFDCDCE4);
  static const Color lightOnSurface = Color(0xFF111114);
  static const Color lightOnSurfaceVariant = Color(0xFF52525E);
  static const Color lightOutline = Color(0xFF71717A);
  static const Color lightOutlineVariant = Color(0xFFE4E4EB);

  // Dark Palette
  static const Color darkPrimary = Color(0xFFC7D2FE);
  static const Color darkOnPrimary = Color(0xFF1E1B4B);
  static const Color darkPrimaryContainer = Color(0xFF312E81);
  static const Color darkOnPrimaryContainer = Color(0xFFE0E7FF);
  static const Color darkSecondary = Color(0xFFD4D4D8);
  static const Color darkOnSecondary = Color(0xFF18181B);
  static const Color darkSecondaryContainer = Color(0xFF27272F);
  static const Color darkOnSecondaryContainer = Color(0xFFE4E4E7);
  static const Color darkError = Color(0xFFFCA5A5);
  static const Color darkOnError = Color(0xFF7F1D1D);
  static const Color darkErrorContainer = Color(0xFF7F1D1D);
  static const Color darkOnErrorContainer = Color(0xFFFEE2E2);
  static const Color darkBackground = Color(0xFF0F0F12);
  static const Color darkOnBackground = Color(0xFFF4F4F6);
  static const Color darkSurface = Color(0xFF111114);
  static const Color darkSurfaceDim = Color(0xFF0B0B0E);
  static const Color darkSurfaceBright = Color(0xFF2C2C35);
  static const Color darkSurfaceContainerLowest = Color(0xFF0B0B0E);
  static const Color darkSurfaceContainerLow = Color(0xFF18181D);
  static const Color darkSurfaceContainer = Color(0xFF1E1E25);
  static const Color darkSurfaceContainerHigh = Color(0xFF272730);
  static const Color darkSurfaceContainerHighest = Color(0xFF32323D);
  static const Color darkOnSurface = Color(0xFFF4F4F6);
  static const Color darkOnSurfaceVariant = Color(0xFFA1A1AA);
  static const Color darkOutline = Color(0xFF71717A);
  static const Color darkOutlineVariant = Color(0xFF2C2C36);

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentStart, accentEnd],
  );

  static const LinearGradient accentHorizontalGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [accentStart, accentEnd],
  );
}

class KoraPalette {
  const KoraPalette({
    required this.isDark,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.error,
    required this.errorContainer,
    required this.onErrorContainer,
    required this.background,
    required this.surface,
    required this.surfaceContainerLow,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceContainerHighest,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.outlineVariant,
    required this.cardBg,
    required this.pillBg,
  });

  final bool isDark;
  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color error;
  final Color errorContainer;
  final Color onErrorContainer;
  final Color background;
  final Color surface;
  final Color surfaceContainerLow;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color surfaceContainerHighest;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color outlineVariant;
  final Color cardBg;
  final Color pillBg;

  Color get borderColor => outlineVariant.withOpacity(0.6);
  Color get dividerColor => outlineVariant.withOpacity(0.4);

  List<BoxShadow> get cardShadow => isDark
      ? const []
      : const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ];

  static const KoraPalette light = KoraPalette(
    isDark: false,
    primary: KoraColors.lightPrimary,
    onPrimary: KoraColors.lightOnPrimary,
    primaryContainer: KoraColors.lightPrimaryContainer,
    onPrimaryContainer: KoraColors.lightOnPrimaryContainer,
    error: KoraColors.lightError,
    errorContainer: KoraColors.lightErrorContainer,
    onErrorContainer: KoraColors.lightOnErrorContainer,
    background: KoraColors.lightBackground,
    surface: KoraColors.lightSurface,
    surfaceContainerLow: KoraColors.lightSurfaceContainerLow,
    surfaceContainer: KoraColors.lightSurfaceContainer,
    surfaceContainerHigh: KoraColors.lightSurfaceContainerHigh,
    surfaceContainerHighest: KoraColors.lightSurfaceContainerHighest,
    onSurface: KoraColors.lightOnSurface,
    onSurfaceVariant: KoraColors.lightOnSurfaceVariant,
    outlineVariant: KoraColors.lightOutlineVariant,
    cardBg: KoraColors.lightSurfaceContainerLow,
    pillBg: KoraColors.lightSurfaceContainer,
  );

  static const KoraPalette dark = KoraPalette(
    isDark: true,
    primary: KoraColors.darkPrimary,
    onPrimary: KoraColors.darkOnPrimary,
    primaryContainer: KoraColors.darkPrimaryContainer,
    onPrimaryContainer: KoraColors.darkOnPrimaryContainer,
    error: KoraColors.darkError,
    errorContainer: KoraColors.darkErrorContainer,
    onErrorContainer: KoraColors.darkOnErrorContainer,
    background: KoraColors.darkSurface,
    surface: KoraColors.darkSurface,
    surfaceContainerLow: KoraColors.darkSurfaceContainerLow,
    surfaceContainer: KoraColors.darkSurfaceContainer,
    surfaceContainerHigh: KoraColors.darkSurfaceContainerHigh,
    surfaceContainerHighest: KoraColors.darkSurfaceContainerHighest,
    onSurface: KoraColors.darkOnSurface,
    onSurfaceVariant: KoraColors.darkOnSurfaceVariant,
    outlineVariant: KoraColors.darkOutlineVariant,
    cardBg: KoraColors.darkSurfaceContainer,
    pillBg: KoraColors.darkSurfaceContainer,
  );

  static KoraPalette of(bool isDark) => isDark ? dark : light;
}

class KoraTypography {
  static TextStyle displayLgMobile(Color color) => GoogleFonts.plusJakartaSans(
        fontSize: 28,
        height: 34 / 28,
        letterSpacing: -0.4,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle headlineLg(Color color) => GoogleFonts.plusJakartaSans(
        fontSize: 24,
        height: 30 / 24,
        letterSpacing: -0.3,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle headlineMd(Color color) => GoogleFonts.plusJakartaSans(
        fontSize: 20,
        height: 26 / 20,
        letterSpacing: -0.2,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle titleMd(Color color) => GoogleFonts.plusJakartaSans(
        fontSize: 16,
        height: 22 / 16,
        letterSpacing: 0,
        fontWeight: FontWeight.w500,
        color: color,
      );

  static TextStyle bodyLg(Color color) => GoogleFonts.inter(
        fontSize: 16,
        height: 24 / 16,
        letterSpacing: 0,
        fontWeight: FontWeight.w400,
        color: color,
      );

  static TextStyle bodyMd(Color color) => GoogleFonts.inter(
        fontSize: 14,
        height: 20 / 14,
        letterSpacing: 0,
        fontWeight: FontWeight.w400,
        color: color,
      );

  static TextStyle labelLg(Color color) => GoogleFonts.inter(
        fontSize: 14,
        height: 20 / 14,
        letterSpacing: 0,
        fontWeight: FontWeight.w500,
        color: color,
      );

  static TextStyle labelSm(Color color, {bool tabular = false}) =>
      GoogleFonts.inter(
        fontSize: 12,
        height: 16 / 12,
        letterSpacing: 0.1,
        fontWeight: FontWeight.w500,
        color: color,
        fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
      );
}

class KoraRadii {
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 28;
  static const double full = 999;
}
