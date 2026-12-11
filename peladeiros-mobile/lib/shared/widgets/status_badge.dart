import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  factory StatusBadge.fromMatchStatus(String status) {
    return switch (status) {
      'proposed' => const StatusBadge(
          label: 'Proposto',
          backgroundColor: AppColors.statusProposed,
          foregroundColor: AppColors.onStatusProposed,
        ),
      'confirmed' => const StatusBadge(
          label: 'Confirmado',
          backgroundColor: AppColors.statusConfirmed,
          foregroundColor: AppColors.onStatusConfirmed,
        ),
      'realized' => const StatusBadge(
          label: 'Realizado',
          backgroundColor: AppColors.statusCompleted,
          foregroundColor: AppColors.onStatusCompleted,
        ),
      'cancelled' => const StatusBadge(
          label: 'Cancelado',
          backgroundColor: AppColors.statusCancelled,
          foregroundColor: AppColors.onStatusCancelled,
        ),
      _ => StatusBadge(
          label: status,
          backgroundColor: AppColors.lightSurfaceContainerHigh,
          foregroundColor: AppColors.lightOnSurface,
        ),
    };
  }

  factory StatusBadge.fromRequestStatus(String status) {
    return switch (status) {
      'pending' => const StatusBadge(
          label: 'Pendente',
          backgroundColor: AppColors.statusProposed,
          foregroundColor: AppColors.onStatusProposed,
        ),
      'accepted' => const StatusBadge(
          label: 'Aceite',
          backgroundColor: AppColors.statusConfirmed,
          foregroundColor: AppColors.onStatusConfirmed,
        ),
      'rejected' => const StatusBadge(
          label: 'Recusado',
          backgroundColor: AppColors.statusCancelled,
          foregroundColor: AppColors.onStatusCancelled,
        ),
      _ => const StatusBadge(
          label: 'Cancelado',
          backgroundColor: AppColors.statusCompleted,
          foregroundColor: AppColors.onStatusCompleted,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppRadii.pill,
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: foregroundColor),
      ),
    );
  }
}
