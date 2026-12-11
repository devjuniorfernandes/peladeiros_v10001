import 'package:material_ui/material_ui.dart';

/// Tokens oficiais extraídos 1:1 do Google Stitch (Peladeiros — Design System).
class AppColors {
  const AppColors._();

  // Brand
  static const Color brandGreen = Color(0xFF087F14);
  static const Color onBrandGreen = Color(0xFFFFFFFF);
  static const Color primary = brandGreen;
  static const Color textSecondary = lightOnSurfaceVariant;

  // Match Lifecycle & Outcomes (Semantic)
  static const Color statusProposed = Color(0xFF1D63DC);
  static const Color onStatusProposed = Color(0xFFFFFFFF);
  static const Color statusProposedContainer = Color(0xFFEDF3FC);
  static const Color onStatusProposedContainer = Color(0xFF134296);

  static const Color statusConfirmed = Color(0xFF087F14);
  static const Color onStatusConfirmed = Color(0xFFFFFFFF);
  static const Color statusConfirmedContainer = Color(0xFFEBF7ED);
  static const Color onStatusConfirmedContainer = Color(0xFF054F0D);

  static const Color statusCompleted = Color(0xFF5A6056);
  static const Color onStatusCompleted = Color(0xFFFFFFFF);
  static const Color statusCompletedContainer = Color(0xFFF2F4F3);
  static const Color onStatusCompletedContainer = Color(0xFF2C3229);

  static const Color statusDraw = Color(0xFFA16207);
  static const Color onStatusDraw = Color(0xFFFFFFFF);
  static const Color statusDrawContainer = Color(0xFFFDF6E9);
  static const Color onStatusDrawContainer = Color(0xFF713F12);

  static const Color statusCancelled = Color(0xFFBA1A1A);
  static const Color onStatusCancelled = Color(0xFFFFFFFF);
  static const Color statusCancelledContainer = Color(0xFFFDECEC);
  static const Color onStatusCancelledContainer = Color(0xFF93000A);

  // Light Palette
  static const Color lightPrimary = Color(0xFF00630B);
  static const Color lightSecondary = Color(0xFF3F6838);
  static const Color lightBackground = Color(0xFFF7F8F7);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceContainerLow = Color(0xFFF7F8F7);
  static const Color lightSurfaceContainer = Color(0xFFF2F4F3);
  static const Color lightSurfaceContainerHigh = Color(0xFFEAEDEB);
  static const Color lightSurfaceContainerHighest = Color(0xFFE0E4E1);
  static const Color lightOnSurface = Color(0xFF111814);
  static const Color lightOnSurfaceVariant = Color(0xFF4A524C);
  static const Color lightOutline = Color(0xFF737C75);
  static const Color lightOutlineVariant = Color(0xFFD5DBD7);

  // Dark Palette (Tokens oficiais preparados)
  static const Color darkPrimary = Color(0xFF75DD69);
  static const Color darkOnPrimary = Color(0xFF003A03);
  static const Color darkBackground = Color(0xFF0F150D);
  static const Color darkSurface = Color(0xFF151B13);
  static const Color darkSurfaceContainer = Color(0xFF1B2119);
  static const Color darkOnSurface = Color(0xFFDEE5D7);
  static const Color darkOnSurfaceVariant = Color(0xFFBECAB7);
  static const Color darkOutlineVariant = Color(0xFF3F4A3B);
}
