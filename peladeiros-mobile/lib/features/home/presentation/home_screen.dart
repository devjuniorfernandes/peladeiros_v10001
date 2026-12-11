import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/models/domain_models.dart';
import '../../../shared/widgets/async_state_view.dart';
import '../../../shared/widgets/match_card.dart';
import '../../../shared/widgets/peladeiros_brand_mark.dart';
import '../../../shared/widgets/team_shield.dart';

final homeDataProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) {
  final zone = ref.watch(activeZoneProvider);
  final profile = ref.watch(authSessionProvider).playerProfile;
  final provinceId = zone.province?.id ?? profile?.province?.id;
  final municipalityId = zone.municipality?.id ?? profile?.municipality?.id;
  return ref.read(repositoryProvider).getHome(
        provinceId: provinceId,
        municipalityId: municipalityId,
      );
});

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _openLocationZoneSheet(BuildContext context, WidgetRef ref) async {
    final repo = ref.read(repositoryProvider);
    final session = ref.read(authSessionProvider);
    final currentZone = ref.read(activeZoneProvider);

    LocationItem? selectedProvince =
        currentZone.province ?? session.playerProfile?.province;
    LocationItem? selectedMunicipality =
        currentZone.municipality ?? session.playerProfile?.municipality;

    List<LocationItem> provinces = const [];
    List<LocationItem> municipalities = const [];
    try {
      provinces = await repo.getProvinces();
      if (selectedProvince != null) {
        municipalities = await repo.getMunicipalities(selectedProvince.id);
      } else if (provinces.isNotEmpty) {
        selectedProvince = provinces.firstWhere(
          (p) => p.code == 'LUA',
          orElse: () => provinces.first,
        );
        municipalities = await repo.getMunicipalities(selectedProvince.id);
        selectedMunicipality =
            municipalities.isNotEmpty ? municipalities.first : null;
      }
    } catch (_) {}

    if (!context.mounted) return;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final tTheme = Theme.of(ctx).textTheme;
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Definir Província e Localidade',
                        style: tTheme.headlineMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'A tua zona define as equipas na tua região e as vagas abertas mostradas para ti.',
                      style: tTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text('Província', style: tTheme.labelMedium),
                    const SizedBox(height: AppSpacing.xs),
                    ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: AppRadii.input,
                        side: const BorderSide(
                            color: AppColors.lightOutlineVariant),
                      ),
                      leading: const Icon(Icons.location_on_outlined,
                          color: AppColors.brandGreen),
                      title: Text(
                          selectedProvince?.name ?? 'Seleccionar província'),
                      trailing: const Icon(Icons.expand_more),
                      onTap: () async {
                        final picked =
                            await showPeladeirosBottomSheetPicker<LocationItem>(
                          context: ctx,
                          title: 'Seleccionar Província',
                          items: provinces,
                          labelBuilder: (p) => p.name,
                          selectedItem: selectedProvince,
                        );
                        if (picked != null) {
                          final muns = await repo.getMunicipalities(picked.id);
                          setModalState(() {
                            selectedProvince = picked;
                            municipalities = muns;
                            selectedMunicipality =
                                muns.isNotEmpty ? muns.first : null;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text('Localidade', style: tTheme.labelMedium),
                    const SizedBox(height: AppSpacing.xs),
                    ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: AppRadii.input,
                        side: const BorderSide(
                            color: AppColors.lightOutlineVariant),
                      ),
                      leading: const Icon(Icons.place_outlined,
                          color: AppColors.brandGreen),
                      title: Text(selectedMunicipality?.name ??
                          'Seleccionar localidade'),
                      trailing: const Icon(Icons.expand_more),
                      onTap: municipalities.isEmpty
                          ? null
                          : () async {
                              final picked =
                                  await showPeladeirosBottomSheetPicker<
                                      LocationItem>(
                                context: ctx,
                                title: 'Seleccionar Localidade',
                                items: municipalities,
                                labelBuilder: (m) => m.name,
                                selectedItem: selectedMunicipality,
                              );
                              if (picked != null) {
                                setModalState(
                                    () => selectedMunicipality = picked);
                              }
                            },
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.brandGreen,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(
                            AppSpacing.primaryButtonHeight),
                        shape: RoundedRectangleBorder(
                            borderRadius: AppRadii.card),
                      ),
                      onPressed: selectedProvince != null &&
                              selectedMunicipality != null
                          ? () => Navigator.pop(ctx, true)
                          : null,
                      child: const Text('Guardar Localidade'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (saved == true &&
        selectedProvince != null &&
        selectedMunicipality != null) {
      await ref.read(activeZoneProvider.notifier).setZone(
            province: selectedProvince!,
            municipality: selectedMunicipality!,
          );
      if (session.playerProfile != null) {
        try {
          await repo.updatePlayerProfile({
            'full_name': session.playerProfile!.fullName,
            'position': session.playerProfile!.position,
            'province_id': selectedProvince!.id,
            'municipality_id': selectedMunicipality!.id,
            if (session.playerProfile!.bio != null)
              'bio': session.playerProfile!.bio,
          });
          await ref.read(authSessionProvider.notifier).refreshMe();
        } catch (_) {}
      }
      ref.invalidate(homeDataProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Localidade definida para ${selectedMunicipality!.name}, ${selectedProvince!.name}.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeAsync = ref.watch(homeDataProvider);
    final session = ref.watch(authSessionProvider);
    final zone = ref.watch(activeZoneProvider);
    final textTheme = Theme.of(context).textTheme;
    final activeLocationLabel = zone.isConfigured
        ? zone.label
        : (session.playerProfile?.locationLabel ?? 'Definir localidade');
    final homeUnreadCount = homeAsync.maybeWhen(
      data: (payload) {
        final data = (payload['data'] as Map<String, dynamic>?) ?? const {};
        final pending =
            (data['pending_counts'] as Map<String, dynamic>?) ?? const {};
        return (pending['unread_notifications'] as num?)?.toInt() ??
            session.unreadNotificationsCount;
      },
      orElse: () => session.unreadNotificationsCount,
    );

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Row(
          children: [
            const PeladeirosBrandMark(size: 32),
            const SizedBox(width: AppSpacing.sm),
            Text('Peladeiros', style: textTheme.headlineMedium),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Definir Localidade',
            onPressed: () => _openLocationZoneSheet(context, ref),
            icon: Icon(
              zone.isConfigured || session.playerProfile?.municipality != null
                  ? Icons.location_on
                  : Icons.location_on_outlined,
              color: AppColors.brandGreen,
            ),
          ),
          IconButton(
            tooltip: 'Convites e Solicitações',
            onPressed: () => context.push('/invitations'),
            icon: const Icon(Icons.mail_outline),
          ),
          IconButton(
            tooltip: 'Notificações',
            onPressed: () async {
              await context.push('/notifications');
              ref.invalidate(homeDataProvider);
            },
            icon: Badge(
              isLabelVisible: homeUnreadCount > 0,
              label: Text('$homeUnreadCount'),
              backgroundColor: AppColors.brandGreen,
              child: const Icon(Icons.notifications_none),
            ),
          ),
        ],
      ),
      body: homeAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.brandGreen)),
        error: (err, _) => ErrorStateView(
          message: err.toString(),
          onRetry: () => ref.invalidate(homeDataProvider),
        ),
        data: (payload) {
          final data = (payload['data'] as Map<String, dynamic>?) ?? const {};
          final upcomingJson = data['upcoming_match'] as Map<String, dynamic>?;
          final upcomingMatch = upcomingJson != null ? MatchModel.fromJson(upcomingJson) : null;
          final awaitingResultMatches =
              ((data['matches_awaiting_result'] as List<dynamic>?) ?? const [])
                  .map((e) => MatchModel.fromJson(e as Map<String, dynamic>))
                  .toList();
          final joinedOpenMatches =
              ((data['joined_open_matches'] as List<dynamic>?) ?? const [])
                  .map((e) => MatchModel.fromJson(e as Map<String, dynamic>))
                  .toList();
          final pending = (data['pending_counts'] as Map<String, dynamic>?) ?? const {};
          final teams = ((data['recommended_teams'] as List<dynamic>?) ?? const [])
              .map((e) => TeamModel.fromJson(e as Map<String, dynamic>))
              .toList();

          final teamInvitations = (pending['team_invitations'] as num?)?.toInt() ?? 0;
          final teamJoinRequests = (pending['team_join_requests'] as num?)?.toInt() ?? 0;
          final matchInvitations = (pending['match_invitations'] as num?)?.toInt() ?? 0;
          final firstManagedTeamId = (pending['first_managed_team_id'] as num?)?.toInt();

          return RefreshIndicator(
            color: AppColors.brandGreen,
            onRefresh: () async => ref.invalidate(homeDataProvider),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.pageMargin),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Olá, ${session.displayName.split(' ').first}!',
                            style: textTheme.headlineLarge,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          InkWell(
                            onTap: () => _openLocationZoneSheet(context, ref),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.location_on_outlined,
                                    size: 14, color: AppColors.brandGreen),
                                const SizedBox(width: 4),
                                Text(
                                  activeLocationLabel,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: AppColors.brandGreen,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (session.managedTeamsCount > 0)
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.brandGreen,
                          foregroundColor: Colors.white,
                          shape: const StadiumBorder(),
                        ),
                        onPressed: () => context.push('/matches/new'),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Marcar Jogo'),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                if (teamJoinRequests > 0 && firstManagedTeamId != null) ...[
                  _HomeAlertBanner(
                    icon: Icons.group_add_outlined,
                    text: 'Tens $teamJoinRequests pedido(s) de adesão na tua equipa.',
                    onTap: () => context.push('/teams/$firstManagedTeamId/roster?tab=pedidos'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                if (matchInvitations > 0) ...[
                  _HomeAlertBanner(
                    icon: Icons.sports_soccer_outlined,
                    text: 'Tens $matchInvitations convite(s) de partida para responder.',
                    onTap: () => context.go('/matches'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                if (teamInvitations > 0) ...[
                  _HomeAlertBanner(
                    icon: Icons.mark_email_unread,
                    text: 'Tens $teamInvitations convite(s) de equipa pendente(s).',
                    onTap: () => context.push('/invitations'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                if (teamJoinRequests > 0 || matchInvitations > 0 || teamInvitations > 0)
                  const SizedBox(height: AppSpacing.sm),
                Text('Próximo Confronto', style: textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.sm),
                if (upcomingMatch != null)
                  MatchCard(
                    match: upcomingMatch,
                    onTap: () => context.push('/matches/${upcomingMatch.id}'),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.lightSurfaceContainerLow,
                      borderRadius: AppRadii.card,
                    ),
                    child: Text(
                      'Ainda sem próximos confrontos agendados. Descobre equipas ou vagas abertas na tua zona.',
                      style: textTheme.bodyMedium,
                    ),
                  ),
                if (awaitingResultMatches.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          color: AppColors.statusDraw, size: 20),
                      const SizedBox(width: AppSpacing.xs),
                      Text('Atenção — Aguardar Resultado',
                          style: textTheme.headlineSmall),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ...awaitingResultMatches.map(
                    (m) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: MatchCard(
                        match: m,
                        onTap: () => context.push('/matches/${m.id}'),
                      ),
                    ),
                  ),
                ],
                if (joinedOpenMatches.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xl),
                  Text('Minhas Inscrições em Vagas',
                      style: textTheme.headlineSmall),
                  const SizedBox(height: AppSpacing.sm),
                  ...joinedOpenMatches.map(
                    (m) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: MatchCard(
                        match: m,
                        onTap: () => context.push('/matches/${m.id}'),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Equipas na tua região', style: textTheme.headlineSmall),
                    TextButton(
                      onPressed: () => context.go('/discover'),
                      child: const Text('Descobrir'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                if (teams.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.lightSurfaceContainerLow,
                      borderRadius: AppRadii.card,
                    ),
                    child: Text(
                      'Ainda não existem equipas registadas na tua região. Explora outras regiões em Descobrir.',
                      style: textTheme.bodyMedium,
                    ),
                  )
                else
                  ...teams.map(
                  (team) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: AppRadii.card,
                        side: const BorderSide(color: AppColors.lightOutlineVariant),
                      ),
                      leading: TeamShield(emblemUrl: team.emblemUrl, size: 44),
                      title: Row(
                        children: [
                          Flexible(
                            child: Text(team.name,
                                style: textTheme.titleMedium,
                                overflow: TextOverflow.ellipsis),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          TeamOriginBadge(
                              isOfficial: team.isOfficial, compact: true),
                        ],
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(team.locationLabel, style: textTheme.bodySmall),
                          const SizedBox(height: 2),
                          TeamRatingInline(
                            ratingAverage: team.ratingAverage,
                            ratingsCount: team.ratingsCount,
                          ),
                        ],
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/teams/${team.id}'),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _HomeAlertBanner extends StatelessWidget {
  const _HomeAlertBanner({
    required this.icon,
    required this.text,
    required this.onTap,
  });

  final IconData icon;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.card,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.statusConfirmedContainer,
          borderRadius: AppRadii.card,
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.brandGreen),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                text,
                style: textTheme.labelMedium?.copyWith(
                  color: AppColors.onStatusConfirmedContainer,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.brandGreen),
          ],
        ),
      ),
    );
  }
}
