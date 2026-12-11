import 'package:material_ui/material_ui.dart';
import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

class PeladeirosStatusColors extends ThemeExtension<PeladeirosStatusColors> {
  const PeladeirosStatusColors({
    required this.proposed,
    required this.proposedContainer,
    required this.onProposedContainer,
    required this.confirmed,
    required this.confirmedContainer,
    required this.onConfirmedContainer,
    required this.completed,
    required this.completedContainer,
    required this.onCompletedContainer,
    required this.draw,
    required this.drawContainer,
    required this.onDrawContainer,
    required this.cancelled,
    required this.cancelledContainer,
    required this.onCancelledContainer,
  });

  final Color proposed;
  final Color proposedContainer;
  final Color onProposedContainer;
  final Color confirmed;
  final Color confirmedContainer;
  final Color onConfirmedContainer;
  final Color completed;
  final Color completedContainer;
  final Color onCompletedContainer;
  final Color draw;
  final Color drawContainer;
  final Color onDrawContainer;
  final Color cancelled;
  final Color cancelledContainer;
  final Color onCancelledContainer;

  static const PeladeirosStatusColors standard = PeladeirosStatusColors(
    proposed: AppColors.statusProposed,
    proposedContainer: AppColors.statusProposedContainer,
    onProposedContainer: AppColors.onStatusProposedContainer,
    confirmed: AppColors.statusConfirmed,
    confirmedContainer: AppColors.statusConfirmedContainer,
    onConfirmedContainer: AppColors.onStatusConfirmedContainer,
    completed: AppColors.statusCompleted,
    completedContainer: AppColors.statusCompletedContainer,
    onCompletedContainer: AppColors.onStatusCompletedContainer,
    draw: AppColors.statusDraw,
    drawContainer: AppColors.statusDrawContainer,
    onDrawContainer: AppColors.onStatusDrawContainer,
    cancelled: AppColors.statusCancelled,
    cancelledContainer: AppColors.statusCancelledContainer,
    onCancelledContainer: AppColors.onStatusCancelledContainer,
  );

  @override
  PeladeirosStatusColors copyWith({
    Color? proposed,
    Color? proposedContainer,
    Color? onProposedContainer,
    Color? confirmed,
    Color? confirmedContainer,
    Color? onConfirmedContainer,
    Color? completed,
    Color? completedContainer,
    Color? onCompletedContainer,
    Color? draw,
    Color? drawContainer,
    Color? onDrawContainer,
    Color? cancelled,
    Color? cancelledContainer,
    Color? onCancelledContainer,
  }) {
    return PeladeirosStatusColors(
      proposed: proposed ?? this.proposed,
      proposedContainer: proposedContainer ?? this.proposedContainer,
      onProposedContainer: onProposedContainer ?? this.onProposedContainer,
      confirmed: confirmed ?? this.confirmed,
      confirmedContainer: confirmedContainer ?? this.confirmedContainer,
      onConfirmedContainer: onConfirmedContainer ?? this.onConfirmedContainer,
      completed: completed ?? this.completed,
      completedContainer: completedContainer ?? this.completedContainer,
      onCompletedContainer: onCompletedContainer ?? this.onCompletedContainer,
      draw: draw ?? this.draw,
      drawContainer: drawContainer ?? this.drawContainer,
      onDrawContainer: onDrawContainer ?? this.onDrawContainer,
      cancelled: cancelled ?? this.cancelled,
      cancelledContainer: cancelledContainer ?? this.cancelledContainer,
      onCancelledContainer: onCancelledContainer ?? this.onCancelledContainer,
    );
  }

  @override
  PeladeirosStatusColors lerp(ThemeExtension<PeladeirosStatusColors>? other, double t) {
    if (other is! PeladeirosStatusColors) return this;
    return this;
  }
}

class AppTheme {
  const AppTheme._();

  static ThemeData light() {
    final colorScheme = const ColorScheme.light(
      primary: AppColors.brandGreen,
      onPrimary: AppColors.onBrandGreen,
      primaryContainer: AppColors.statusConfirmedContainer,
      onPrimaryContainer: AppColors.onStatusConfirmedContainer,
      secondary: AppColors.lightSecondary,
      onSecondary: Colors.white,
      error: AppColors.statusCancelled,
      onError: Colors.white,
      errorContainer: AppColors.statusCancelledContainer,
      onErrorContainer: AppColors.onStatusCancelledContainer,
      surface: AppColors.lightSurface,
      onSurface: AppColors.lightOnSurface,
      onSurfaceVariant: AppColors.lightOnSurfaceVariant,
      outline: AppColors.lightOutline,
      outlineVariant: AppColors.lightOutlineVariant,
      surfaceContainerLow: AppColors.lightSurfaceContainerLow,
      surfaceContainer: AppColors.lightSurfaceContainer,
      surfaceContainerHigh: AppColors.lightSurfaceContainerHigh,
      surfaceContainerHighest: AppColors.lightSurfaceContainerHighest,
    );

    final textTheme = AppTypography.lightTextTheme();

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.lightSurface,
      textTheme: textTheme,
      extensions: const [PeladeirosStatusColors.standard],
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.lightSurface,
        foregroundColor: AppColors.lightOnSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineMedium?.copyWith(
          color: AppColors.lightOnSurface,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.lightSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: const BorderSide(color: AppColors.lightOutlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: const BorderSide(color: AppColors.lightOutlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: const BorderSide(color: AppColors.brandGreen, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: const BorderSide(color: AppColors.statusCancelled),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.lightSurface,
        selectedItemColor: AppColors.brandGreen,
        unselectedItemColor: AppColors.lightOnSurfaceVariant,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.lightSurface,
        selectedColor: AppColors.statusConfirmedContainer,
        checkmarkColor: AppColors.brandGreen,
        labelStyle: const TextStyle(
          color: AppColors.lightOnSurface,
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: const TextStyle(
          color: AppColors.onStatusConfirmedContainer,
          fontWeight: FontWeight.w700,
        ),
        side: const BorderSide(color: AppColors.lightOutlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  static ThemeData dark() {
    const colorScheme = ColorScheme.dark(
      primary: AppColors.darkPrimary,
      onPrimary: AppColors.darkOnPrimary,
      primaryContainer: AppColors.brandGreen,
      onPrimaryContainer: Colors.white,
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF690005),
      surface: AppColors.darkSurface,
      onSurface: AppColors.darkOnSurface,
      onSurfaceVariant: AppColors.darkOnSurfaceVariant,
      outlineVariant: AppColors.darkOutlineVariant,
      surfaceContainer: AppColors.darkSurfaceContainer,
    );

    final darkTextTheme = AppTypography.lightTextTheme().apply(
      bodyColor: AppColors.darkOnSurface,
      displayColor: AppColors.darkOnSurface,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.darkBackground,
      textTheme: darkTextTheme,
      extensions: const [PeladeirosStatusColors.standard],
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkSurface,
        foregroundColor: AppColors.darkOnSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: darkTextTheme.headlineMedium?.copyWith(
          color: AppColors.darkOnSurface,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.darkSurface,
        selectedItemColor: AppColors.darkPrimary,
        unselectedItemColor: AppColors.darkOnSurfaceVariant,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.darkSurfaceContainer,
        selectedColor: AppColors.brandGreen,
        checkmarkColor: Colors.white,
        labelStyle: const TextStyle(
          color: AppColors.darkOnSurface,
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
        side: const BorderSide(color: AppColors.darkOutlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
