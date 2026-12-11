import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/models/domain_models.dart';
import '../../../shared/widgets/async_state_view.dart';
import '../../../shared/widgets/match_card.dart';
import '../../../shared/widgets/peladeiros_button.dart';
import '../../../shared/widgets/position_pitch_card.dart';
import '../../../shared/widgets/segmented_pill_tabs.dart';
import '../../../shared/widgets/team_shield.dart';

class PlayerProfileScreen extends ConsumerStatefulWidget {
  const PlayerProfileScreen(
      {super.key, this.userId, this.isOwnProfile = false});

  final int? userId;
  final bool isOwnProfile;

  @override
  ConsumerState<PlayerProfileScreen> createState() =>
      _PlayerProfileScreenState();
}

class _PlayerProfileScreenState extends ConsumerState<PlayerProfileScreen> {
  int _tabIndex = 0;
  bool _isLoading = true;
  String? _error;
  PlayerProfileModel? _profile;
  List<TeamModel> _teams = const [];
  List<MatchModel> _recentMatches = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final session = ref.read(authSessionProvider);
      final targetId = widget.userId ?? session.userId;
      if (targetId == null) {
        setState(() => _error = 'Perfil não disponível.');
        return;
      }

      final isSelf = widget.isOwnProfile ||
          (widget.userId != null && widget.userId == session.userId);
      if (isSelf && session.playerProfile == null) {
        setState(() {
          _profile = null;
          _error = null;
        });
        return;
      }

      final repo = ref.read(repositoryProvider);
      final profile = await repo.getPlayer(targetId);
      final teams = await repo.getPlayerTeams(targetId);
      final matchesPaged = await repo.getPlayerMatches(targetId);
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _teams = teams;
        _recentMatches = matchesPaged.items;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _invitePlayerToManagedTeam() async {
    if (_profile == null) return;
    try {
      final myTeams = await ref.read(repositoryProvider).getMyTeams();
      if (!mounted || myTeams.managed.isEmpty) return;

      final selected = await showPeladeirosBottomSheetPicker<TeamModel>(
        context: context,
        title: 'Convidar para qual equipa?',
        items: myTeams.managed,
        labelBuilder: (t) => t.name,
      );
      if (selected == null || !mounted) return;

      await ref
          .read(repositoryProvider)
          .invitePlayer(selected.id, _profile!.userId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Convite enviado para ${_profile!.fullName}!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final session = ref.watch(authSessionProvider);
    final isSelf = widget.isOwnProfile ||
        (widget.userId != null && widget.userId == session.userId);

    final actions = isSelf
        ? [
            IconButton(
              tooltip: 'Editar Perfil',
              onPressed: () async {
                final changed = await context.push<bool>('/profile/edit');
                if (changed == true) _load();
              },
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Convites e Solicitações',
              onPressed: () => context.push('/invitations'),
              icon: const Icon(Icons.mail_outline),
            ),
            IconButton(
              tooltip: 'Definições',
              onPressed: () => context.push('/settings'),
              icon: const Icon(Icons.settings_outlined),
            ),
          ]
        : (session.managedTeamsCount > 0
            ? [
                IconButton(
                  tooltip: 'Convidar para Equipa',
                  onPressed: _invitePlayerToManagedTeam,
                  icon: const Icon(Icons.person_add_alt_1),
                ),
              ]
            : null);

    if (_isLoading || _profile == null || _error != null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(isSelf ? 'Meu Perfil' : 'Perfil do Jogador'),
          actions: actions,
        ),
        body: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.brandGreen))
            : _profile == null && isSelf && _error == null
                ? EmptyStateView(
                    icon: Icons.person_add_alt_1_outlined,
                    title: 'Completa o teu Perfil de Jogador',
                    subtitle:
                        'Ainda não criaste o teu perfil de jogador. Adiciona a tua foto, posição e localização para participar em equipas e vagas.',
                    actionLabel: 'Criar Perfil de Jogador',
                    onAction: () async {
                      await context.push('/onboarding/register-player');
                      await ref.read(authSessionProvider.notifier).refreshMe();
                      _load();
                    },
                  )
                : ErrorStateView(
                    message: _error ?? 'Perfil não encontrado.',
                    onRetry: _load,
                  ),
      );
    }

    final profile = _profile!;

    return Scaffold(
      body: RefreshIndicator(
        color: AppColors.brandGreen,
        onRefresh: _load,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverAppBar(
              expandedHeight: 180,
              pinned: true,
              stretch: true,
              backgroundColor: AppColors.brandGreen,
              foregroundColor: Colors.white,
              automaticallyImplyLeading: !widget.isOwnProfile,
              leading: !widget.isOwnProfile
                  ? Padding(
                      padding: const EdgeInsets.all(8),
                      child: CircleAvatar(
                        backgroundColor: Colors.black.withValues(alpha: 0.28),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: const Icon(Icons.chevron_left,
                              color: Colors.white),
                          onPressed: () => context.pop(),
                        ),
                      ),
                    )
                  : null,
              actions: actions,
              flexibleSpace: LayoutBuilder(
                builder: (context, constraints) {
                  final topPadding = MediaQuery.paddingOf(context).top;
                  final collapsed =
                      constraints.maxHeight <= kToolbarHeight + topPadding + 28;
                  return FlexibleSpaceBar(
                    centerTitle: false,
                    titlePadding: EdgeInsetsDirectional.only(
                      start: widget.isOwnProfile ? 16 : 56,
                      bottom: 14,
                      end: 16,
                    ),
                    stretchModes: const [
                      StretchMode.zoomBackground,
                      StretchMode.fadeTitle,
                    ],
                    title: AnimatedOpacity(
                      duration: const Duration(milliseconds: 180),
                      opacity: collapsed ? 1.0 : 0.0,
                      child: Text(
                        profile.fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                    background: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF044D0B),
                            AppColors.brandGreen,
                            Color(0xFF159A24),
                          ],
                        ),
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Positioned(
                            right: -34,
                            top: -28,
                            child: Container(
                              width: 150,
                              height: 150,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.08),
                              ),
                            ),
                          ),
                          Positioned(
                            left: -26,
                            bottom: -30,
                            child: Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.06),
                              ),
                            ),
                          ),
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 18),
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.22),
                                      blurRadius: 16,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: PlayerAvatar(
                                  photoUrl: profile.photoUrl,
                                  name: profile.fullName,
                                  size: 84,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.pageMargin),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Text(
                    profile.fullName,
                    style: textTheme.displayMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.location_on,
                          size: 18, color: AppColors.lightOnSurfaceVariant),
                      const SizedBox(width: AppSpacing.xs),
                      Text(_profile!.locationLabel,
                          style: textTheme.labelMedium),
                    ],
                  ),
                  if (_profile!.bio != null && _profile!.bio!.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      _profile!.bio!,
                      style: textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      _StatCell(
                          label: 'Partidas',
                          value: '${_profile!.matchesCount}'),
                      Container(
                          width: 1,
                          height: 36,
                          color: AppColors.lightOutlineVariant),
                      _StatCell(
                          label: 'Golos', value: '${_profile!.goalsCount}'),
                      Container(
                          width: 1,
                          height: 36,
                          color: AppColors.lightOutlineVariant),
                      _StatCell(
                          label: 'Equipas', value: '${_profile!.teamsCount}'),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  SegmentedPillTabs(
                    labels: const ['Perfil', 'Equipas', 'Confrontos'],
                    selectedIndex: _tabIndex,
                    onSelected: (i) => setState(() => _tabIndex = i),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (_tabIndex == 0) ...[
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.statusConfirmedContainer,
                        borderRadius: AppRadii.card,
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.location_on_outlined,
                              color: AppColors.brandGreen, size: 24),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Localização',
                                    style: textTheme.titleMedium),
                                const SizedBox(height: 2),
                                Text(
                                  'Província: ${_profile!.province?.name ?? 'Por definir'}',
                                  style: textTheme.bodySmall,
                                ),
                                Text(
                                  'Localidade: ${_profile!.municipality?.name ?? 'Por definir'}',
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          if (isSelf)
                            TextButton(
                              onPressed: () async {
                                final changed =
                                    await context.push<bool>('/profile/edit');
                                if (changed == true) _load();
                              },
                              child: const Text('Alterar'),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    PositionPitchCard(
                      positionCode: _profile!.position,
                      positionLabel: _profile!.positionLabel,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.statusDrawContainer,
                        borderRadius: AppRadii.card,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Equipas', style: textTheme.headlineSmall),
                          Text('Equipas às quais pertence',
                              style: textTheme.bodySmall),
                          const SizedBox(height: AppSpacing.md),
                          if (_teams.isEmpty)
                            Text('Ainda sem equipas associadas.',
                                style: textTheme.bodyMedium)
                          else
                            Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.sm,
                              children: _teams
                                  .map(
                                    (t) => InkWell(
                                      onTap: () =>
                                          context.push('/teams/${t.id}'),
                                      child: Container(
                                        width: 84,
                                        height: 84,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: AppColors.lightSurface,
                                          borderRadius: AppRadii.input,
                                        ),
                                        child: TeamShield(
                                            emblemUrl: t.emblemUrl, size: 48),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                        ],
                      ),
                    ),
                  ] else if (_tabIndex == 1) ...[
                    Text(
                        isSelf
                            ? 'As minhas Equipas (${_teams.length})'
                            : 'Equipas (${_teams.length})',
                        style: textTheme.headlineSmall),
                    const SizedBox(height: AppSpacing.md),
                    if (_teams.isEmpty)
                      const EmptyStateView(
                        icon: Icons.groups_outlined,
                        title: 'Ainda sem equipas',
                        subtitle:
                            'Descobre equipas na tua zona para pedir adesão.',
                      )
                    else
                      ..._teams.map(
                        (t) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: ListTile(
                            tileColor: AppColors.statusConfirmedContainer,
                            shape: RoundedRectangleBorder(
                                borderRadius: AppRadii.card),
                            leading:
                                TeamShield(emblemUrl: t.emblemUrl, size: 44),
                            title: Row(
                              children: [
                                Flexible(
                                  child: Text(t.name,
                                      style: textTheme.titleMedium,
                                      overflow: TextOverflow.ellipsis),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                TeamOriginBadge(
                                    isOfficial: t.isOfficial, compact: true),
                              ],
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  t.isManager
                                      ? 'Administrador • ${t.locationLabel}'
                                      : 'Jogador • ${t.locationLabel}',
                                  style: textTheme.bodySmall,
                                ),
                                const SizedBox(height: 2),
                                TeamRatingInline(
                                  ratingAverage: t.ratingAverage,
                                  ratingsCount: t.ratingsCount,
                                ),
                              ],
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => context.push('/teams/${t.id}'),
                          ),
                        ),
                      ),
                  ] else ...[
                    Text('Histórico de Confrontos (Recentes)',
                        style: textTheme.headlineSmall),
                    const SizedBox(height: AppSpacing.md),
                    if (_recentMatches.isEmpty)
                      const EmptyStateView(
                        icon: Icons.sports_soccer_outlined,
                        title: 'Ainda sem confrontos registados',
                        subtitle:
                            'Os jogos concluídos e confirmados aparecerão aqui.',
                      )
                    else
                      ..._recentMatches.take(5).map(
                            (m) => Padding(
                              padding:
                                  const EdgeInsets.only(bottom: AppSpacing.sm),
                              child: MatchCard(
                                match: m,
                                onTap: () => context.push('/matches/${m.id}'),
                              ),
                            ),
                          ),
                    const SizedBox(height: AppSpacing.md),
                    PeladeirosButton(
                      label: 'Ver todos os confrontos',
                      variant: PeladeirosButtonVariant.secondary,
                      onPressed: () => context.go('/matches'),
                    ),
                  ],
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        children: [
          Text(label, style: textTheme.bodySmall),
          Text(
            value,
            style: textTheme.headlineLarge?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
