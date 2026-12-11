import 'package:cached_network_image/cached_network_image.dart';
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
import '../../../shared/widgets/segmented_pill_tabs.dart';
import '../../../shared/widgets/team_shield.dart';

class TeamProfileScreen extends ConsumerStatefulWidget {
  const TeamProfileScreen({super.key, required this.teamId});

  final int teamId;

  @override
  ConsumerState<TeamProfileScreen> createState() => _TeamProfileScreenState();
}

class _TeamProfileScreenState extends ConsumerState<TeamProfileScreen> {
  int _tabIndex = 0;
  bool _isLoading = true;
  String? _error;
  TeamModel? _team;
  List<Map<String, dynamic>> _players = const [];
  List<FieldModel> _teamFields = const [];
  TeamMatchesResult? _teamMatches;
  bool _requestPending = false;
  String _playerFilter = '';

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
      final repo = ref.read(repositoryProvider);
      final team = await repo.getTeam(widget.teamId);
      final players = await repo.getTeamPlayers(widget.teamId);
      final teamFields = await repo.getFields(teamId: widget.teamId);
      final matches = await repo.getTeamMatches(widget.teamId);
      if (!mounted) return;
      setState(() {
        _team = team;
        _players = players;
        _teamFields = teamFields;
        _teamMatches = matches;
        _requestPending = team.pendingRequestStatus == 'pending';
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openTeamMenu() async {
    final team = _team;
    if (team == null) return;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (team.isManager) ...[
              ListTile(
                leading: const Icon(Icons.edit_outlined,
                    color: AppColors.brandGreen),
                title: const Text('Editar Equipa'),
                onTap: () async {
                  Navigator.pop(ctx);
                  final changed =
                      await context.push<bool>('/teams/${team.id}/edit');
                  if (changed == true) _load();
                },
              ),
              ListTile(
                leading: const Icon(Icons.manage_accounts_outlined,
                    color: AppColors.brandGreen),
                title: const Text('Gerir Plantel e Pedidos de Adesão'),
                onTap: () async {
                  Navigator.pop(ctx);
                  await context.push('/teams/${team.id}/roster');
                  _load();
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline,
                    color: AppColors.statusCancelled),
                title: const Text('Solicitar Eliminação da Equipa',
                    style: TextStyle(color: AppColors.statusCancelled)),
                onTap: () async {
                  Navigator.pop(ctx);
                  await _confirmDeleteTeam(team);
                },
              ),
            ],
            if (team.viewerRole == 'member')
              ListTile(
                leading: const Icon(Icons.exit_to_app,
                    color: AppColors.statusCancelled),
                title: const Text('Sair da Equipa'),
                onTap: () async {
                  Navigator.pop(ctx);
                  await ref.read(repositoryProvider).leaveTeam(team.id);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Saíste da equipa.')),
                    );
                    _load();
                  }
                },
              ),
            if (!team.isManager)
              ListTile(
                leading: const Icon(Icons.flag_outlined,
                    color: AppColors.statusCancelled),
                title: const Text('Denunciar Equipa',
                    style: TextStyle(color: AppColors.statusCancelled)),
                onTap: () {
                  Navigator.pop(ctx);
                  _openReportTeamDialog(team);
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openReportTeamDialog(TeamModel team) async {
    String selectedReason = 'unsportsmanlike';
    final descCtrl = TextEditingController();
    const reasons = [
      ('unsportsmanlike', 'Comportamento antidesportivo'),
      ('fake_team', 'Equipa falsa ou duplicada'),
      ('no_show', 'Falta de comparência em jogos'),
      ('offensive_content', 'Nome, imagem ou conteúdo ofensivo'),
      ('other', 'Outro motivo'),
    ];

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Denunciar ${team.name}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Escolhe o motivo da denúncia:'),
                const SizedBox(height: AppSpacing.sm),
                ...reasons.map(
                  (r) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      selectedReason == r.$1
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: selectedReason == r.$1
                          ? AppColors.brandGreen
                          : AppColors.lightOnSurfaceVariant,
                    ),
                    title: Text(r.$2),
                    onTap: () => setDialogState(() => selectedReason = r.$1),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: descCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Detalhes (opcional)',
                    hintText: 'Explica brevemente o ocorrido...',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: AppColors.statusCancelled),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Enviar Denúncia'),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true || !mounted) return;
    try {
      await ref.read(repositoryProvider).reportTeam(
            team.id,
            reason: selectedReason,
            description: descCtrl.text,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Denúncia enviada! A administração Peladeiros irá analisar.'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _openCreateTeamFieldDialog(TeamModel team) async {
    final nameCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Registar Campo da Equipa'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nome do campo',
                  hintText: 'Ex.: Campo do Bairro Azul',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: addressCtrl,
                decoration: const InputDecoration(
                  labelText: 'Referência / Morada (opcional)',
                  hintText: 'Ex.: Junto à escola 11 de Novembro',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style:
                FilledButton.styleFrom(backgroundColor: AppColors.brandGreen),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Registar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    if (nameCtrl.text.trim().length < 2 ||
        team.province == null ||
        team.municipality == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Introduz o nome do campo.')),
      );
      return;
    }

    try {
      await ref.read(repositoryProvider).createField({
        'name': nameCtrl.text.trim(),
        'province_id': team.province!.id,
        'municipality_id': team.municipality!.id,
        'team_id': team.id,
        if (addressCtrl.text.trim().isNotEmpty)
          'address': addressCtrl.text.trim(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Campo da equipa registado com sucesso!')),
      );
      _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _confirmDeleteTeam(TeamModel team) async {
    final reasonCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Solicitar Eliminação da Equipa'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'O pedido para eliminar o ${team.name} será enviado ao Backoffice e respondido dentro de 48 horas.',
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: reasonCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Motivo (opcional)',
                hintText: 'Explica brevemente o motivo...',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: AppColors.statusCancelled),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Enviar Pedido'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      final msg = await ref.read(repositoryProvider).requestDeletion(
            targetType: 'team',
            teamId: team.id,
            reason: reasonCtrl.text,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _confirmJoinRequest() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Solicitar para Entrar?'),
        content: Text(
          'Será enviada uma solicitação de adesão para o ${_team?.name}. O gestor da equipa irá analisar o teu pedido.',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
            style:
                FilledButton.styleFrom(backgroundColor: AppColors.brandGreen),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Enviar Solicitação'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await ref.read(repositoryProvider).requestToJoinTeam(widget.teamId);
      if (mounted) {
        setState(() => _requestPending = true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Solicitação enviada com sucesso!')),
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

    if (_isLoading) {
      return const Scaffold(
        body: Center(
            child: CircularProgressIndicator(color: AppColors.brandGreen)),
      );
    }

    if (_error != null || _team == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ErrorStateView(
            message: _error ?? 'Equipa não encontrada.', onRetry: _load),
      );
    }

    final team = _team!;
    final session = ref.watch(authSessionProvider);
    final isAdminOfAnyTeam = session.managedTeamsCount > 0;
    final filteredPlayers = _players.where((entry) {
      if (_playerFilter.isEmpty) return true;
      final p = entry['player_profile'] as Map<String, dynamic>?;
      final text =
          '${p?['full_name'] ?? ''} ${p?['position'] ?? ''}'.toLowerCase();
      return text.contains(_playerFilter.toLowerCase());
    }).toList();

    return Scaffold(
      body: RefreshIndicator(
        color: AppColors.brandGreen,
        onRefresh: _load,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverAppBar(
              expandedHeight: 204,
              pinned: true,
              stretch: true,
              backgroundColor: AppColors.brandGreen,
              foregroundColor: Colors.white,
              leading: Padding(
                padding: const EdgeInsets.all(8),
                child: CircleAvatar(
                  backgroundColor: Colors.black.withValues(alpha: 0.34),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.chevron_left, color: Colors.white),
                    onPressed: () => context.pop(),
                  ),
                ),
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: CircleAvatar(
                    backgroundColor: Colors.black.withValues(alpha: 0.34),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      tooltip: 'Mais opções',
                      icon: const Icon(Icons.more_horiz, color: Colors.white),
                      onPressed: _openTeamMenu,
                    ),
                  ),
                ),
              ],
              flexibleSpace: LayoutBuilder(
                builder: (context, constraints) {
                  final topPadding = MediaQuery.paddingOf(context).top;
                  final collapsed =
                      constraints.maxHeight <= kToolbarHeight + topPadding + 28;
                  return FlexibleSpaceBar(
                    centerTitle: false,
                    titlePadding: const EdgeInsetsDirectional.only(
                      start: 56,
                      bottom: 14,
                      end: 56,
                    ),
                    stretchModes: const [
                      StretchMode.zoomBackground,
                      StretchMode.fadeTitle,
                    ],
                    title: AnimatedOpacity(
                      duration: const Duration(milliseconds: 180),
                      opacity: collapsed ? 1.0 : 0.0,
                      child: Text(
                        team.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (team.coverUrl != null && team.coverUrl!.isNotEmpty)
                          CachedNetworkImage(
                            imageUrl: team.coverUrl!,
                            fit: BoxFit.cover,
                            errorWidget: (_, __, ___) =>
                                _TeamHeaderGradientBackground(),
                          )
                        else
                          const _TeamHeaderGradientBackground(),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.30),
                                Colors.black.withValues(alpha: 0.12),
                                Colors.black.withValues(alpha: 0.50),
                              ],
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 18),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.22),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: TeamShield(
                                  emblemUrl: team.emblemUrl, size: 84),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.pageMargin),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Text(team.name,
                      style: textTheme.headlineLarge,
                      textAlign: TextAlign.center),
                  const SizedBox(height: AppSpacing.xs),
                  Center(child: TeamOriginBadge(isOfficial: team.isOfficial)),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        team.ratingsCount > 0
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        size: 16,
                        color: team.ratingsCount > 0
                            ? AppColors.statusDraw
                            : AppColors.lightOnSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        team.ratingsCount > 0 && team.ratingAverage != null
                            ? '${team.ratingAverage!.toStringAsFixed(1)} (${team.ratingsCount} ${team.ratingsCount == 1 ? 'avaliação' : 'avaliações'})'
                            : 'Sem avaliações ainda',
                        style: textTheme.labelSmall?.copyWith(
                          color: team.ratingsCount > 0
                              ? AppColors.lightOnSurface
                              : AppColors.lightOnSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.location_on,
                          size: 16, color: AppColors.lightOnSurfaceVariant),
                      const SizedBox(width: AppSpacing.xs),
                      Text(team.locationLabel, style: textTheme.labelMedium),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(team.description,
                      style: textTheme.bodyMedium, textAlign: TextAlign.center),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            Text('Partidas', style: textTheme.bodySmall),
                            Text('${team.matchesCount}',
                                style: textTheme.headlineLarge),
                          ],
                        ),
                      ),
                      Container(
                          width: 1,
                          height: 36,
                          color: AppColors.lightOutlineVariant),
                      Expanded(
                        child: Column(
                          children: [
                            Text('Jogadores', style: textTheme.bodySmall),
                            Text('${team.playersCount}',
                                style: textTheme.headlineLarge),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  SegmentedPillTabs(
                    labels: const ['Perfil', 'Jogadores', 'Confrontos'],
                    selectedIndex: _tabIndex,
                    onSelected: (i) => setState(() => _tabIndex = i),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (_tabIndex == 0) ...[
                    _InfoTintedCard(
                      icon: Icons.stadium_outlined,
                      title: 'Campo Favorito',
                      subtitle: team.favoriteField ?? 'Por definir',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _InfoTintedCard(
                      icon: Icons.calendar_month_outlined,
                      title: 'Dias Disponíveis para Jogar',
                      subtitle: team.availableDaysLabel,
                    ),
                    if (_teamFields.isNotEmpty || team.isManager) ...[
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          borderRadius: AppRadii.card,
                          border:
                              Border.all(color: AppColors.lightOutlineVariant),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Campos da Equipa',
                                    style: textTheme.titleMedium),
                                if (team.isManager)
                                  TextButton.icon(
                                    onPressed: () =>
                                        _openCreateTeamFieldDialog(team),
                                    icon: const Icon(Icons.add, size: 18),
                                    label: const Text('Registar'),
                                  ),
                              ],
                            ),
                            if (_teamFields.isEmpty)
                              Text(
                                'Ainda não registaste campos próprios desta equipa.',
                                style: textTheme.bodySmall,
                              )
                            else
                              ..._teamFields.map(
                                (f) => ListTile(
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  leading: Icon(
                                    f.isOfficial
                                        ? Icons.verified_outlined
                                        : Icons.stadium_outlined,
                                    color: AppColors.brandGreen,
                                    size: 20,
                                  ),
                                  title:
                                      Text(f.name, style: textTheme.titleSmall),
                                  subtitle: Text(
                                    f.address != null && f.address!.isNotEmpty
                                        ? '${f.originLabel} • ${f.address}'
                                        : f.originLabel,
                                    style: textTheme.bodySmall,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                    if (isAdminOfAnyTeam) ...[
                      const SizedBox(height: AppSpacing.md),
                      PeladeirosButton(
                        label: 'Marcar Partida',
                        icon: Icons.event_available,
                        onPressed: () {
                          final route = team.isManager
                              ? '/matches/new?hostTeamId=${team.id}'
                              : '/matches/new?guestTeamId=${team.id}';
                          context.push(route);
                        },
                      ),
                    ],
                    if (team.isManager) ...[
                      const SizedBox(height: AppSpacing.md),
                      PeladeirosButton(
                        label: 'Gerir Plantel e Pedidos',
                        icon: Icons.manage_accounts_outlined,
                        variant: PeladeirosButtonVariant.secondary,
                        onPressed: () async {
                          await context.push('/teams/${team.id}/roster');
                          _load();
                        },
                      ),
                    ] else if (team.canRequestJoin || _requestPending) ...[
                      const SizedBox(height: AppSpacing.md),
                      PeladeirosButton(
                        label: _requestPending
                            ? 'Solicitação Pendente'
                            : 'Solicitar para Entrar',
                        icon: Icons.group_add,
                        variant: _requestPending
                            ? PeladeirosButtonVariant.secondary
                            : PeladeirosButtonVariant.primary,
                        onPressed: _requestPending ? null : _confirmJoinRequest,
                      ),
                    ],
                  ] else if (_tabIndex == 1) ...[
                    Text('Jogadores (${_players.length})',
                        style: textTheme.headlineSmall),
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Pesquisar jogador ou posição...',
                        filled: true,
                        fillColor: AppColors.lightSurfaceContainer,
                      ),
                      onChanged: (v) => setState(() => _playerFilter = v),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ...filteredPlayers.map((entry) {
                      final profile =
                          entry['player_profile'] as Map<String, dynamic>?;
                      final name =
                          profile?['full_name']?.toString() ?? 'Jogador';
                      final userId = (entry['user_id'] as num).toInt();
                      final jersey = entry['jersey_number'];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: ListTile(
                          tileColor: AppColors.lightSurfaceContainerLow,
                          shape: RoundedRectangleBorder(
                              borderRadius: AppRadii.card),
                          leading: PlayerAvatar(
                            photoUrl: profile?['photo_url']?.toString(),
                            name: name,
                          ),
                          title: Text(name, style: textTheme.titleMedium),
                          subtitle: Text(
                            profile?['position']?.toString() ?? '',
                            style: textTheme.bodySmall,
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (jersey != null)
                                Container(
                                  width: 32,
                                  height: 32,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: AppColors.statusConfirmedContainer,
                                    borderRadius:
                                        BorderRadius.circular(AppRadii.sm),
                                  ),
                                  child: Text(
                                    '$jersey',
                                    style: textTheme.labelMedium?.copyWith(
                                      color:
                                          AppColors.onStatusConfirmedContainer,
                                    ),
                                  ),
                                ),
                              const Icon(Icons.chevron_right),
                            ],
                          ),
                          onTap: () => context.push('/players/$userId'),
                        ),
                      );
                    }),
                  ] else ...[
                    Text('Estatísticas de Confrontos',
                        style: textTheme.headlineSmall),
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.statusConfirmedContainer,
                        borderRadius: AppRadii.card,
                      ),
                      child: Row(
                        children: [
                          _ResultMetric(
                            label: 'Vitórias',
                            value: '${_teamMatches?.wins ?? 0}',
                            color: AppColors.statusConfirmed,
                          ),
                          _ResultMetric(
                            label: 'Empates',
                            value: '${_teamMatches?.draws ?? 0}',
                            color: AppColors.statusDraw,
                          ),
                          _ResultMetric(
                            label: 'Derrotas',
                            value: '${_teamMatches?.losses ?? 0}',
                            color: AppColors.statusCancelled,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Histórico de Confrontos',
                            style: textTheme.headlineSmall),
                        TextButton(
                          onPressed: () => context.go('/matches'),
                          child: const Text('Ver todos'),
                        ),
                      ],
                    ),
                    if (_teamMatches == null || _teamMatches!.matches.isEmpty)
                      const EmptyStateView(
                        icon: Icons.sports_soccer_outlined,
                        title: 'Ainda sem confrontos concluídos',
                        subtitle: 'Os resultados confirmados aparecerão aqui.',
                      )
                    else
                      ..._teamMatches!.matches.take(5).map(
                            (m) => Padding(
                              padding:
                                  const EdgeInsets.only(bottom: AppSpacing.sm),
                              child: MatchCard(
                                match: m,
                                onTap: () => context.push('/matches/${m.id}'),
                              ),
                            ),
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

class _InfoTintedCard extends StatelessWidget {
  const _InfoTintedCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.statusConfirmedContainer,
        borderRadius: AppRadii.card,
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.brandGreen, size: 24),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.titleMedium),
                Text(subtitle, style: textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultMetric extends StatelessWidget {
  const _ResultMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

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
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _TeamHeaderGradientBackground extends StatelessWidget {
  const _TeamHeaderGradientBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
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
            right: -32,
            top: -26,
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
            left: -24,
            bottom: -28,
            child: Container(
              width: 118,
              height: 118,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
