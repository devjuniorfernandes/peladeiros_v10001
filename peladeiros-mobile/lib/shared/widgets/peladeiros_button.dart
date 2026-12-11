import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

enum PeladeirosButtonVariant { primary, secondary, destructive }

class PeladeirosButton extends StatelessWidget {
  const PeladeirosButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = PeladeirosButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.fullWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final PeladeirosButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (variant) {
      PeladeirosButtonVariant.primary => (AppColors.brandGreen, AppColors.onBrandGreen),
      PeladeirosButtonVariant.secondary => (AppColors.lightSurfaceContainer, AppColors.lightOnSurface),
      PeladeirosButtonVariant.destructive => (
          AppColors.statusCancelledContainer,
          AppColors.onStatusCancelledContainer
        ),
    };

    final child = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: fg),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20, color: fg),
                const SizedBox(width: AppSpacing.sm),
              ],
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(color: fg),
              ),
            ],
          );

    return SizedBox(
      width: fullWidth ? double.infinity : null,
      height: AppSpacing.primaryButtonHeight,
      child: FilledButton(
        onPressed: isLoading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          disabledBackgroundColor: AppColors.lightSurfaceContainerHigh,
          disabledForegroundColor: AppColors.lightOnSurfaceVariant,
          shape: RoundedRectangleBorder(borderRadius: AppRadii.card),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          elevation: 0,
        ),
        child: child,
      ),
    );
  }
}
