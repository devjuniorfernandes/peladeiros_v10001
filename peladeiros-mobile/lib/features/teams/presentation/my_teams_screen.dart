import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/models/domain_models.dart';
import '../../../shared/widgets/async_state_view.dart';
import '../../../shared/widgets/team_shield.dart';

final myTeamsProvider =
    FutureProvider.autoDispose<({List<TeamModel> managed, List<TeamModel> member})>((ref) {
  return ref.read(repositoryProvider).getMyTeams();
});

class MyTeamsScreen extends ConsumerWidget {
  const MyTeamsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncTeams = ref.watch(myTeamsProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Minhas Equipas'),
        actions: [
          IconButton(
            tooltip: 'Criar Equipa',
            onPressed: () => context.push('/onboarding/register-team'),
            icon: const Icon(Icons.add_circle_outline, color: AppColors.brandGreen),
          ),
        ],
      ),
      body: asyncTeams.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.brandGreen)),
        error: (err, _) => ErrorStateView(
          message: err.toString(),
          onRetry: () => ref.invalidate(myTeamsProvider),
        ),
        data: (result) {
          if (result.managed.isEmpty && result.member.isEmpty) {
            return EmptyStateView(
              icon: Icons.groups_outlined,
              title: 'Ainda não pertences a nenhuma equipa',
              subtitle: 'Cria a tua própria equipa ou descobre equipas na tua zona.',
              actionLabel: 'Criar Equipa',
              onAction: () => context.push('/onboarding/register-team'),
            );
          }

          return RefreshIndicator(
            color: AppColors.brandGreen,
            onRefresh: () async => ref.invalidate(myTeamsProvider),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.pageMargin),
              children: [
                if (result.managed.isNotEmpty) ...[
                  Text('Equipas que Administro (${result.managed.length})',
                      style: textTheme.headlineSmall),
                  const SizedBox(height: AppSpacing.sm),
                  ...result.managed
                      .map((team) => _TeamRow(team: team, highlight: true)),
                  const SizedBox(height: AppSpacing.lg),
                ],
                if (result.member.isNotEmpty) ...[
                  Text('Equipas onde Jogo (${result.member.length})', style: textTheme.headlineSmall),
                  const SizedBox(height: AppSpacing.sm),
                  ...result.member.map((team) => _TeamRow(team: team)),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TeamRow extends StatelessWidget {
  const _TeamRow({required this.team, this.highlight = false});

  final TeamModel team;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: InkWell(
        onTap: () => context.push('/teams/${team.id}'),
        borderRadius: AppRadii.card,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: highlight ? AppColors.statusConfirmedContainer : AppColors.lightSurfaceContainerLow,
            borderRadius: AppRadii.card,
          ),
          child: Row(
            children: [
              TeamShield(emblemUrl: team.emblemUrl, size: 46),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(team.name,
                              style: textTheme.titleMedium,
                              overflow: TextOverflow.ellipsis),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        TeamOriginBadge(isOfficial: team.isOfficial, compact: true),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      highlight
                          ? 'Administrador • ${team.locationLabel}'
                          : team.locationLabel,
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: 2),
                    TeamRatingInline(
                      ratingAverage: team.ratingAverage,
                      ratingsCount: team.ratingsCount,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
