import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../colors/app_colors.dart';

/// Shared Typography Component using Plus Jakarta Sans
class AppTypography {
  /// Base Google Font method: Plus Jakarta Sans
  static TextStyle plusJakartaSans({
    TextStyle? textStyle,
    Color? color,
    Color? backgroundColor,
    double? fontSize,
    FontWeight? fontWeight,
    FontStyle? fontStyle,
    double? letterSpacing,
    double? wordSpacing,
    TextBaseline? textBaseline,
    double? height,
    Locale? locale,
    Paint? foreground,
    Paint? background,
    List<Shadow>? shadows,
    TextDecoration? decoration,
    Color? decorationColor,
    TextDecorationStyle? decorationStyle,
    double? decorationThickness,
  }) {
    return GoogleFonts.plusJakartaSans(
      textStyle: textStyle,
      color: color,
      backgroundColor: backgroundColor,
      fontSize: fontSize,
      fontWeight: fontWeight,
      fontStyle: fontStyle,
      letterSpacing: letterSpacing,
      wordSpacing: wordSpacing,
      textBaseline: textBaseline,
      height: height,
      locale: locale,
      foreground: foreground,
      background: background,
      shadows: shadows,
      decoration: decoration,
      decorationColor: decorationColor,
      decorationStyle: decorationStyle,
      decorationThickness: decorationThickness,
    );
  }

  /// Global TextTheme untuk diterapkan pada ThemeData aplikasi
  static TextTheme textTheme([TextTheme? base]) {
    return GoogleFonts.plusJakartaSansTextTheme(base);
  }

  // ===========================================================================
  // Design System Typography Presets
  // ===========================================================================

  /// Heading 1 / Judul Besar (24px, Bold)
  static TextStyle get h1 => plusJakartaSans(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        color: AppColors.titleText,
        letterSpacing: -0.3,
        height: 1.25,
      );

  /// Heading 2 / Judul Halaman / Banner (20px, Bold)
  static TextStyle get h2 => plusJakartaSans(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.titleText,
        letterSpacing: -0.2,
        height: 1.3,
      );

  /// Heading 3 / Subjudul Seksi (16px, Semi-Bold)
  static TextStyle get h3 => plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.titleText,
        letterSpacing: -0.1,
        height: 1.35,
      );

  /// Body Large (14px, Regular)
  static TextStyle get bodyLarge => plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.bodyText,
        height: 1.5,
      );

  /// Body Medium (13px, Regular)
  static TextStyle get bodyMedium => plusJakartaSans(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: AppColors.bodyText,
        height: 1.45,
      );

  /// Body Small / Keterangan (12px, Regular)
  static TextStyle get bodySmall => plusJakartaSans(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColors.subtitleText,
        height: 1.4,
      );

  /// Caption / Metadata / Waktu (11px, Medium)
  static TextStyle get caption => plusJakartaSans(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: AppColors.mutedText,
        height: 1.3,
      );

  /// Button Text (14px, Semi-Bold)
  static TextStyle get button => plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Colors.white,
        letterSpacing: 0.2,
      );
}
