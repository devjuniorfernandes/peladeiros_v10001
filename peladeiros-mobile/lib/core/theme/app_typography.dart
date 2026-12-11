import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTypography {
  const AppTypography._();

  static TextTheme lightTextTheme() {
    return TextTheme(
      displayLarge: GoogleFonts.plusJakartaSans(
        fontSize: 36,
        height: 42 / 36,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        color: AppColors.lightOnSurface,
      ),
      displayMedium: GoogleFonts.plusJakartaSans(
        fontSize: 28,
        height: 34 / 28,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
        color: AppColors.lightOnSurface,
      ),
      headlineLarge: GoogleFonts.plusJakartaSans(
        fontSize: 24,
        height: 30 / 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: AppColors.lightOnSurface,
      ),
      headlineMedium: GoogleFonts.plusJakartaSans(
        fontSize: 20,
        height: 26 / 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: AppColors.lightOnSurface,
      ),
      headlineSmall: GoogleFonts.plusJakartaSans(
        fontSize: 17,
        height: 22 / 17,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.1,
        color: AppColors.lightOnSurface,
      ),
      titleMedium: GoogleFonts.plusJakartaSans(
        fontSize: 15,
        height: 20 / 15,
        fontWeight: FontWeight.w700,
        color: AppColors.lightOnSurface,
      ),
      bodyLarge: GoogleFonts.instrumentSans(
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w400,
        color: AppColors.lightOnSurface,
      ),
      bodyMedium: GoogleFonts.instrumentSans(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w400,
        color: AppColors.lightOnSurfaceVariant,
      ),
      bodySmall: GoogleFonts.instrumentSans(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        color: AppColors.lightOnSurfaceVariant,
      ),
      labelLarge: GoogleFonts.plusJakartaSans(
        fontSize: 15,
        height: 20 / 15,
        fontWeight: FontWeight.w700,
        color: AppColors.lightOnSurface,
      ),
      labelMedium: GoogleFonts.plusJakartaSans(
        fontSize: 13,
        height: 18 / 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: AppColors.lightOnSurface,
      ),
      labelSmall: GoogleFonts.plusJakartaSans(
        fontSize: 11,
        height: 14 / 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
        color: AppColors.lightOnSurface,
      ),
    );
  }

  static TextStyle monoMedium({Color? color}) => GoogleFonts.redHatMono(
        fontSize: 13,
        height: 18 / 13,
        fontWeight: FontWeight.w500,
        color: color ?? AppColors.lightOnSurface,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}
