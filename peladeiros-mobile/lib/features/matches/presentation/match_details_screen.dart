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
import '../../../shared/widgets/team_shield.dart';

class MatchDetailsScreen extends ConsumerStatefulWidget {
  const MatchDetailsScreen({super.key, required this.matchId});

  final int matchId;

  @override
  ConsumerState<MatchDetailsScreen> createState() => _MatchDetailsScreenState();
}

class _MatchDetailsScreenState extends ConsumerState<MatchDetailsScreen> {
  bool _isLoading = true;
  bool _isActing = false;
  String? _error;
  MatchModel? _match;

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
      final m = await ref.read(repositoryProvider).getMatch(widget.matchId);
      if (mounted) setState(() => _match = m);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _runAction(Future<MatchModel> Function() action) async {
    setState(() => _isActing = true);
    try {
      final updated = await action();
      if (mounted) setState(() => _match = updated);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _isActing = false);
    }
  }

  Future<void> _openSubmitResultSheet() async {
    final match = _match;
    if (match == null) return;

    final repo = ref.read(repositoryProvider);
    List<Map<String, dynamic>> hostPlayers = const [];
    List<Map<String, dynamic>> guestPlayers = const [];
    try {
      if (match.invitingTeam != null) {
        hostPlayers = await repo.getTeamPlayers(match.invitingTeam!.id);
      }
      if (match.invitedTeam != null) {
        guestPlayers = await repo.getTeamPlayers(match.invitedTeam!.id);
      }
    } catch (_) {}

    if (!mounted) return;

    final hostCtrl = TextEditingController(
      text: (match.result?.invitingTeamScore ?? 0).toString(),
    );
    final guestCtrl = TextEditingController(
      text: (match.result?.invitedTeamScore ?? 0).toString(),
    );
    final goalsByKey =
        <String, ({int teamId, int userId, String name, int count})>{};

    final submitted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final allCandidates = [
              for (final p in hostPlayers)
                (
                  teamId: match.invitingTeam!.id,
                  teamName: match.invitingTeam!.name,
                  userId: (p['user_id'] as num).toInt(),
                  name: (p['player_profile']
                              as Map<String, dynamic>?)?['full_name']
                          ?.toString() ??
                      'Jogador',
                ),
              for (final p in guestPlayers)
                (
                  teamId: match.invitedTeam!.id,
                  teamName: match.invitedTeam!.name,
                  userId: (p['user_id'] as num).toInt(),
                  name: (p['player_profile']
                              as Map<String, dynamic>?)?['full_name']
                          ?.toString() ??
                      'Jogador',
                ),
              for (final p in match.openParticipants)
                if (match.invitingTeam != null)
                  (
                    teamId: match.invitingTeam!.id,
                    teamName: 'Vaga Aberta',
                    userId: p.userId,
                    name: p.fullName,
                  ),
            ];

            return Padding(
              padding: EdgeInsets.only(
                left: AppSpacing.xl,
                right: AppSpacing.xl,
                top: AppSpacing.xl,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.xl,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Registar Resultado',
                        style: Theme.of(ctx).textTheme.headlineMedium),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: hostCtrl,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            decoration: InputDecoration(
                              labelText:
                                  match.invitingTeam?.name ?? 'Anfitrião',
                            ),
                          ),
                        ),
                        const Padding(
                          padding:
                              EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                          child: Text('–',
                              style: TextStyle(
                                  fontSize: 24, fontWeight: FontWeight.bold)),
                        ),
                        Expanded(
                          child: TextField(
                            controller: guestCtrl,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            decoration: InputDecoration(
                              labelText: match.invitedTeam?.name ?? 'Convidado',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Marcadores de Golos (opcional)',
                            style: Theme.of(ctx).textTheme.titleMedium),
                        if (allCandidates.isNotEmpty)
                          TextButton.icon(
                            onPressed: () async {
                              final picked =
                                  await showPeladeirosBottomSheetPicker(
                                context: ctx,
                                title: 'Escolher Marcador',
                                items: allCandidates,
                                labelBuilder: (c) =>
                                    '${c.name} (${c.teamName})',
                              );
                              if (picked != null) {
                                final key = '${picked.teamId}_${picked.userId}';
                                setModalState(() {
                                  final existing = goalsByKey[key];
                                  goalsByKey[key] = (
                                    teamId: picked.teamId,
                                    userId: picked.userId,
                                    name: picked.name,
                                    count: (existing?.count ?? 0) + 1,
                                  );
                                });
                              }
                            },
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('Adicionar'),
                          ),
                      ],
                    ),
                    if (goalsByKey.isNotEmpty)
                      ...goalsByKey.entries.map((entry) {
                        final g = entry.value;
                        return ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.sports_soccer,
                              color: AppColors.brandGreen, size: 20),
                          title: Text(g.name),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline,
                                    size: 20),
                                onPressed: () {
                                  setModalState(() {
                                    if (g.count <= 1) {
                                      goalsByKey.remove(entry.key);
                                    } else {
                                      goalsByKey[entry.key] = (
                                        teamId: g.teamId,
                                        userId: g.userId,
                                        name: g.name,
                                        count: g.count - 1,
                                      );
                                    }
                                  });
                                },
                              ),
                              Text('${g.count}',
                                  style: Theme.of(ctx).textTheme.titleMedium),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline,
                                    size: 20, color: AppColors.brandGreen),
                                onPressed: () {
                                  setModalState(() {
                                    goalsByKey[entry.key] = (
                                      teamId: g.teamId,
                                      userId: g.userId,
                                      name: g.name,
                                      count: g.count + 1,
                                    );
                                  });
                                },
                              ),
                            ],
                          ),
                        );
                      }),
                    const SizedBox(height: AppSpacing.lg),
                    PeladeirosButton(
                      label: 'Submeter Resultado',
                      onPressed: () => Navigator.pop(ctx, true),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (submitted == true) {
      final h = int.tryParse(hostCtrl.text) ?? 0;
      final g = int.tryParse(guestCtrl.text) ?? 0;
      final goalsPayload = goalsByKey.values
          .map((e) => {
                'team_id': e.teamId,
                'player_user_id': e.userId,
                'goals_count': e.count,
              })
          .toList();

      await _runAction(
        () => repo.submitMatchResult(widget.matchId, h, g, goals: goalsPayload),
      );
    }
  }

  Future<void> _confirmCancel() async {
    final reasonCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancelar Partida?'),
        content: TextField(
          controller: reasonCtrl,
          maxLines: 2,
          decoration: const InputDecoration(hintText: 'Motivo (opcional)'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Voltar')),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: AppColors.statusCancelled),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _runAction(
        () => ref.read(repositoryProvider).cancelMatch(
              widget.matchId,
              reason: reasonCtrl.text.trim().isNotEmpty
                  ? reasonCtrl.text.trim()
                  : null,
            ),
      );
    }
  }

  Future<void> _openContestModal() async {
    final reasonCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Contestar Resultado'),
        content: TextField(
          controller: reasonCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
              hintText: 'Explica o motivo da contestação...'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Voltar')),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: AppColors.statusCancelled),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Contestar'),
          ),
        ],
      ),
    );

    if (confirmed == true && reasonCtrl.text.trim().length >= 5) {
      await _runAction(
        () => ref
            .read(repositoryProvider)
            .contestMatchResult(widget.matchId, reasonCtrl.text.trim()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    if (_isLoading) {
      return const Scaffold(
        body: Center(
            child: CircularProgressIndicator(color: AppColors.brandGreen)),
      );
    }

    if (_error != null || _match == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detalhes do Confronto')),
        body: ErrorStateView(
            message: _error ?? 'Confronto não encontrado.', onRetry: _load),
      );
    }

    final match = _match!;
    final actions = match.allowedActions;

    return Scaffold(
      appBar: AppBar(title: const Text('Detalhes do Confronto')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        children: [
          MatchLifecycleStepper(match: match),
          if (match.needsResultAttention) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.statusDrawContainer,
                borderRadius: AppRadii.card,
                border: Border.all(color: AppColors.statusDraw),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded,
                      color: AppColors.statusDraw),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      match.attentionLabel ?? 'Aguarda registo de resultado',
                      style: textTheme.labelMedium?.copyWith(
                        color: AppColors.onStatusDrawContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.statusProposedContainer,
              borderRadius: AppRadii.card,
            ),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: match.invitingTeam != null
                        ? () => context.push('/teams/${match.invitingTeam!.id}')
                        : null,
                    child: Column(
                      children: [
                        TeamShield(
                            emblemUrl: match.invitingTeam?.emblemUrl, size: 56),
                        const SizedBox(height: AppSpacing.xs),
                        Text(match.invitingTeam?.name ?? '',
                            style: textTheme.titleMedium,
                            textAlign: TextAlign.center),
                        Text('Anfitrião', style: textTheme.bodySmall),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: AppColors.brandGreen,
                    borderRadius: BorderRadius.circular(AppRadii.sm),
                  ),
                  child: Text(
                    match.result?.scoreLabel ?? 'VS',
                    style:
                        textTheme.headlineMedium?.copyWith(color: Colors.white),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: match.invitedTeam != null
                        ? () => context.push('/teams/${match.invitedTeam!.id}')
                        : null,
                    child: Column(
                      children: [
                        TeamShield(
                          emblemUrl: match.invitedTeam?.emblemUrl,
                          size: 56,
                          accentColor: AppColors.statusProposed,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(match.invitedTeam?.name ?? '',
                            style: textTheme.titleMedium,
                            textAlign: TextAlign.center),
                        Text('Convidado', style: textTheme.bodySmall),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            decoration: BoxDecoration(
              borderRadius: AppRadii.card,
              border: Border.all(color: AppColors.lightOutlineVariant),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.calendar_month,
                      color: AppColors.brandGreen),
                  title: Text('Data e Hora', style: textTheme.bodySmall),
                  subtitle: Text(match.formattedDateTime,
                      style: textTheme.titleMedium),
                ),
                const Divider(height: 1),
                ListTile(
                  leading:
                      const Icon(Icons.stadium, color: AppColors.brandGreen),
                  title: Text('Campo', style: textTheme.bodySmall),
                  subtitle: Text(match.fieldName, style: textTheme.titleMedium),
                ),
                if (match.observations != null &&
                    match.observations!.isNotEmpty) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading:
                        const Icon(Icons.notes, color: AppColors.brandGreen),
                    title: Text('Observações', style: textTheme.bodySmall),
                    subtitle:
                        Text(match.observations!, style: textTheme.bodyMedium),
                  ),
                ],
              ],
            ),
          ),
          if (match.status == 'confirmed') ...[
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                borderRadius: AppRadii.card,
                border: Border.all(color: AppColors.lightOutlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Confirmação de Presença',
                          style: textTheme.titleMedium),
                      Text(
                        '${match.goingCount} vão • ${match.notGoingCount} não podem',
                        style: textTheme.labelSmall
                            ?.copyWith(color: AppColors.brandGreen),
                      ),
                    ],
                  ),
                  if (actions.canRsvp) ...[
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _isActing
                                ? null
                                : () => _runAction(
                                      () => ref
                                          .read(repositoryProvider)
                                          .respondMatchAttendance(
                                              widget.matchId, 'going'),
                                    ),
                            style: FilledButton.styleFrom(
                              backgroundColor: match.viewerAttendance == 'going'
                                  ? AppColors.brandGreen
                                  : AppColors.statusConfirmedContainer,
                              foregroundColor: match.viewerAttendance == 'going'
                                  ? Colors.white
                                  : AppColors.onStatusConfirmedContainer,
                              shape: RoundedRectangleBorder(
                                  borderRadius: AppRadii.card),
                            ),
                            icon: const Icon(Icons.check_circle_outline,
                                size: 18),
                            label: const Text('Vou jogar'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _isActing
                                ? null
                                : () => _runAction(
                                      () => ref
                                          .read(repositoryProvider)
                                          .respondMatchAttendance(
                                              widget.matchId, 'not_going'),
                                    ),
                            style: FilledButton.styleFrom(
                              backgroundColor:
                                  match.viewerAttendance == 'not_going'
                                      ? AppColors.statusCancelled
                                      : AppColors.lightSurfaceContainer,
                              foregroundColor:
                                  match.viewerAttendance == 'not_going'
                                      ? Colors.white
                                      : AppColors.lightOnSurface,
                              shape: RoundedRectangleBorder(
                                  borderRadius: AppRadii.card),
                            ),
                            icon: const Icon(Icons.cancel_outlined, size: 18),
                            label: const Text('Não posso'),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (match.attendances.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    ...match.attendances.map((a) {
                      final teamLabel = a.teamId == match.invitingTeam?.id
                          ? (match.invitingTeam?.name ?? 'Anfitrião')
                          : (match.invitedTeam?.name ?? 'Convidado');
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: PlayerAvatar(
                          photoUrl: a.photoUrl,
                          name: a.fullName,
                          size: 36,
                        ),
                        title: Text(a.fullName, style: textTheme.titleSmall),
                        subtitle: Text(
                          a.positionLabel.isNotEmpty
                              ? '${a.positionLabel} • $teamLabel'
                              : teamLabel,
                          style: textTheme.bodySmall,
                        ),
                        trailing: Icon(
                          a.isGoing ? Icons.check_circle : Icons.cancel,
                          size: 20,
                          color: a.isGoing
                              ? AppColors.brandGreen
                              : AppColors.statusCancelled,
                        ),
                        onTap: () => context.push('/players/${a.userId}'),
                      );
                    }),
                  ] else ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Ainda ninguém confirmou presença para este jogo.',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (actions.canToggleOpenSlots) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              decoration: BoxDecoration(
                borderRadius: AppRadii.card,
                border: Border.all(
                  color: match.isOpenForPlayers
                      ? AppColors.brandGreen
                      : AppColors.lightOutlineVariant,
                ),
              ),
              child: SwitchListTile(
                value: match.isOpenForPlayers,
                activeThumbColor: AppColors.brandGreen,
                secondary: const Icon(Icons.group_add_outlined,
                    color: AppColors.brandGreen),
                title: Text('Abrir vagas para outros jogadores',
                    style: textTheme.titleSmall),
                subtitle: Text(
                  match.isOpenForPlayers
                      ? 'Activa: visível em Descobrir > Vagas.'
                      : 'Desactivada: apenas membros das equipas.',
                  style: textTheme.bodySmall,
                ),
                onChanged: _isActing
                    ? null
                    : (val) => _runAction(
                          () => ref
                              .read(repositoryProvider)
                              .updateMatchOpenSlots(
                                widget.matchId,
                                isOpen: val,
                                limit: match.openSlotsLimit,
                              ),
                        ),
              ),
            ),
          ],
          if (match.isOpenForPlayers) ...[
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.statusConfirmedContainer,
                borderRadius: AppRadii.card,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.group_add_outlined,
                          color: AppColors.brandGreen),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          'Partida Aberta (Vagas)',
                          style: textTheme.titleMedium
                              ?.copyWith(color: AppColors.onStatusConfirmedContainer),
                        ),
                      ),
                      Text(
                        match.openSlotsLimit != null
                            ? '${match.openParticipantsCount}/${match.openSlotsLimit} vagas'
                            : '${match.openParticipantsCount} inscritos',
                        style: textTheme.labelMedium
                            ?.copyWith(color: AppColors.brandGreen),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Qualquer jogador pode juntar-se a esta partida mesmo não pertencendo às equipas.',
                    style: textTheme.bodySmall,
                  ),
                  if (match.openParticipants.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    ...match.openParticipants.map(
                      (p) => ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: PlayerAvatar(
                          photoUrl: p.photoUrl,
                          name: p.fullName,
                          size: 36,
                        ),
                        title: Text(p.fullName, style: textTheme.titleSmall),
                        subtitle: p.positionLabel.isNotEmpty
                            ? Text(p.positionLabel, style: textTheme.bodySmall)
                            : null,
                        onTap: () => context.push('/players/${p.userId}'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (match.goals.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            Text('Marcadores de Golos', style: textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.sm),
            ...match.goals.map(
              (g) => ListTile(
                dense: true,
                leading: const Icon(Icons.sports_soccer,
                    color: AppColors.brandGreen, size: 20),
                title: Text(g.playerName ?? 'Jogador #${g.playerUserId}'),
                trailing: Text(
                  '${g.goalsCount} golo${g.goalsCount > 1 ? 's' : ''}',
                  style: textTheme.labelMedium
                      ?.copyWith(color: AppColors.brandGreen),
                ),
              ),
            ),
          ],
          if (match.status == 'realized' &&
              (actions.canRateOpponent || match.teamRatings.isNotEmpty)) ...[
            const SizedBox(height: AppSpacing.lg),
            _TeamRatingSection(
              match: match,
              canRate: actions.canRateOpponent,
              isActing: _isActing,
              onSubmitRating: (rating, comment) => _runAction(
                () => ref.read(repositoryProvider).rateOpponentTeam(
                      widget.matchId,
                      rating: rating,
                      comment: comment,
                    ),
              ),
            ),
          ],
          if (match.result?.status == 'contested') ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.statusCancelledContainer,
                borderRadius: AppRadii.card,
              ),
              child: Text(
                'Resultado contestado: ${match.result?.contestedReason ?? ''}',
                style: textTheme.bodySmall
                    ?.copyWith(color: AppColors.onStatusCancelledContainer),
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: _buildActionDock(actions),
    );
  }

  Widget? _buildActionDock(MatchAllowedActions actions) {
    final repo = ref.read(repositoryProvider);

    if (actions.canAccept || actions.canReject) {
      return _DockContainer(
        child: Row(
          children: [
            Expanded(
              child: PeladeirosButton(
                label: 'Recusar',
                variant: PeladeirosButtonVariant.destructive,
                isLoading: _isActing,
                onPressed: () =>
                    _runAction(() => repo.rejectMatch(widget.matchId)),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              flex: 2,
              child: PeladeirosButton(
                label: 'Aceitar Convite',
                isLoading: _isActing,
                onPressed: () =>
                    _runAction(() => repo.acceptMatch(widget.matchId)),
              ),
            ),
          ],
        ),
      );
    }

    if (actions.canConfirmResult || actions.canContestResult) {
      return _DockContainer(
        child: Row(
          children: [
            Expanded(
              child: PeladeirosButton(
                label: 'Contestar',
                variant: PeladeirosButtonVariant.destructive,
                isLoading: _isActing,
                onPressed: _openContestModal,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              flex: 2,
              child: PeladeirosButton(
                label: 'Confirmar Resultado',
                isLoading: _isActing,
                onPressed: () =>
                    _runAction(() => repo.confirmMatchResult(widget.matchId)),
              ),
            ),
          ],
        ),
      );
    }

    if (actions.canSubmitResult) {
      return _DockContainer(
        child: Row(
          children: [
            if (actions.canCancel) ...[
              Expanded(
                child: PeladeirosButton(
                  label: 'Cancelar',
                  variant: PeladeirosButtonVariant.destructive,
                  isLoading: _isActing,
                  onPressed: _confirmCancel,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
            Expanded(
              flex: 2,
              child: PeladeirosButton(
                label: 'Registar Resultado',
                isLoading: _isActing,
                onPressed: _openSubmitResultSheet,
              ),
            ),
          ],
        ),
      );
    }

    if (actions.canCancel) {
      return _DockContainer(
        child: PeladeirosButton(
          label: 'Cancelar Partida',
          variant: PeladeirosButtonVariant.destructive,
          isLoading: _isActing,
          onPressed: _confirmCancel,
        ),
      );
    }

    if (actions.canJoinOpenMatch) {
      return _DockContainer(
        child: PeladeirosButton(
          label: 'Participar na Partida',
          icon: Icons.sports_soccer,
          isLoading: _isActing,
          onPressed: () =>
              _runAction(() => repo.joinOpenMatch(widget.matchId)),
        ),
      );
    }

    if (actions.canLeaveOpenMatch) {
      return _DockContainer(
        child: PeladeirosButton(
          label: 'Sair da Partida',
          variant: PeladeirosButtonVariant.destructive,
          isLoading: _isActing,
          onPressed: () =>
              _runAction(() => repo.leaveOpenMatch(widget.matchId)),
        ),
      );
    }

    return null;
  }
}

class _DockContainer extends StatelessWidget {
  const _DockContainer({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: const BoxDecoration(
        color: AppColors.lightSurface,
        border: Border(top: BorderSide(color: AppColors.lightOutlineVariant)),
      ),
      child: SafeArea(top: false, child: child),
    );
  }
}

class _TeamRatingSection extends StatefulWidget {
  const _TeamRatingSection({
    required this.match,
    required this.canRate,
    required this.isActing,
    required this.onSubmitRating,
  });

  final MatchModel match;
  final bool canRate;
  final bool isActing;
  final Future<void> Function(int rating, String? comment) onSubmitRating;

  @override
  State<_TeamRatingSection> createState() => _TeamRatingSectionState();
}

class _TeamRatingSectionState extends State<_TeamRatingSection> {
  late int _selectedRating;
  late TextEditingController _commentCtrl;

  @override
  void initState() {
    super.initState();
    _selectedRating = widget.match.viewerRating?.rating ?? 5;
    _commentCtrl =
        TextEditingController(text: widget.match.viewerRating?.comment ?? '');
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasRated = widget.match.viewerRating != null;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: AppRadii.card,
        border: Border.all(color: AppColors.lightOutlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.star_rounded, color: AppColors.statusDraw),
              const SizedBox(width: AppSpacing.xs),
              Text('Avaliação Pós-Confronto', style: textTheme.titleMedium),
            ],
          ),
          if (widget.canRate) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              hasRated
                  ? 'Já avaliaste a equipa adversária. Podes actualizar a tua avaliação abaixo:'
                  : 'Avalia o fair-play, pontualidade e organização da equipa adversária:',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                final star = index + 1;
                return IconButton(
                  onPressed: widget.isActing
                      ? null
                      : () => setState(() => _selectedRating = star),
                  icon: Icon(
                    star <= _selectedRating
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    size: 32,
                    color: AppColors.statusDraw,
                  ),
                );
              }),
            ),
            const SizedBox(height: AppSpacing.xs),
            TextField(
              controller: _commentCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                hintText: 'Comentário opcional (ex.: jogo limpo e pontual)',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            PeladeirosButton(
              label: hasRated ? 'Actualizar Avaliação' : 'Enviar Avaliação',
              isLoading: widget.isActing,
              onPressed: () =>
                  widget.onSubmitRating(_selectedRating, _commentCtrl.text),
            ),
          ],
          if (widget.match.teamRatings.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            const Divider(),
            const SizedBox(height: AppSpacing.xs),
            ...widget.match.teamRatings.map(
              (r) => ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.star_rounded,
                    color: AppColors.statusDraw, size: 22),
                title: Text(
                  '${r.raterName ?? 'Jogador'} → ${r.ratedTeamName ?? 'Equipa'} (${r.rating}/5)',
                  style: textTheme.labelMedium,
                ),
                subtitle: r.comment != null && r.comment!.isNotEmpty
                    ? Text(r.comment!, style: textTheme.bodySmall)
                    : null,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
