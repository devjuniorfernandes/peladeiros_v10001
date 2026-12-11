import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../models/domain_models.dart';
import 'status_badge.dart';
import 'team_shield.dart';

class MatchCard extends StatelessWidget {
  const MatchCard({
    super.key,
    required this.match,
    required this.onTap,
  });

  final MatchModel match;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasScore = match.result != null;
    final centerBadge = hasScore ? match.result!.scoreLabel : 'VS';

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.card,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.lightSurface,
          borderRadius: AppRadii.card,
          border: Border.all(
            color: match.needsResultAttention
                ? AppColors.statusDraw
                : AppColors.lightOutlineVariant,
            width: match.needsResultAttention ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            if (match.needsResultAttention) ...[
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.statusDrawContainer,
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded,
                        size: 16, color: AppColors.statusDraw),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        match.attentionLabel ?? 'Aguarda registo de resultado',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.onStatusDrawContainer,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                StatusBadge.fromMatchStatus(match.status),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.lightSurfaceContainer,
                    borderRadius: AppRadii.pill,
                  ),
                  child: Text(
                    match.formattedDateTime,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.lightOnSurface,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      TeamShield(emblemUrl: match.invitingTeam?.emblemUrl, size: 42),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        match.invitingTeam?.name ?? 'Equipa A',
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.statusConfirmedContainer,
                    borderRadius: BorderRadius.circular(AppRadii.sm),
                  ),
                  child: Text(
                    centerBadge,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: AppColors.brandGreen,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      TeamShield(
                        emblemUrl: match.invitedTeam?.emblemUrl,
                        size: 42,
                        accentColor: AppColors.statusProposed,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        match.invitedTeam?.name ?? 'Equipa B',
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.lightOnSurfaceVariant),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class MatchLifecycleStepper extends StatelessWidget {
  const MatchLifecycleStepper({super.key, required this.match});

  final MatchModel match;

  int get _activeStep {
    if (match.status == 'cancelled') return -1;
    if (match.status == 'realized' && match.result?.status == 'confirmed') return 3;
    if (match.result != null) return 2;
    if (match.status == 'confirmed') return 1;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    const labels = ['Proposto', 'Confirmado', 'Realizado', 'Concluído'];
    final active = _activeStep;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.lightSurfaceContainerLow,
        borderRadius: AppRadii.card,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Estado do Confronto', style: Theme.of(context).textTheme.labelMedium),
              StatusBadge.fromMatchStatus(match.status),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: List.generate(labels.length, (i) {
              final reached = active >= i;
              final barColor = match.status == 'cancelled'
                  ? AppColors.statusCancelled
                  : reached
                      ? (i == 0 ? AppColors.statusProposed : AppColors.brandGreen)
                      : AppColors.lightOutlineVariant;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: i < 3 ? AppSpacing.xs : 0),
                  child: Column(
                    children: [
                      Container(
                        height: 6,
                        decoration: BoxDecoration(color: barColor, borderRadius: AppRadii.pill),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        labels[i],
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: reached
                                  ? AppColors.lightOnSurface
                                  : AppColors.lightOnSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
