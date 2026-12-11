import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/models/domain_models.dart';
import '../../../shared/widgets/async_state_view.dart';
import '../../../shared/widgets/match_card.dart';
import '../../../shared/widgets/segmented_pill_tabs.dart';
import '../../../shared/widgets/team_shield.dart';

class DiscoveryScreen extends ConsumerStatefulWidget {
  const DiscoveryScreen({super.key});

  @override
  ConsumerState<DiscoveryScreen> createState() => _DiscoveryScreenState();
}

class _DiscoveryScreenState extends ConsumerState<DiscoveryScreen> {
  int _tabIndex = 0; // 0: Equipas, 1: Jogadores, 2: Vagas (Jogos Abertos)
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _searchDebounce;

  List<LocationItem> _provinces = const [];
  List<LocationItem> _allMunicipalities = const [];
  List<LocationItem> _municipalities = const [];
  LocationItem? _selectedProvince;
  LocationItem? _selectedMunicipality;

  static const _allProvincesOption =
      LocationItem(id: 0, name: 'Todas as províncias');
  static const _allMunicipalitiesOption =
      LocationItem(id: 0, name: 'Todas as localidades');
  String? _selectedPosition;
  String? _selectedDay;
  bool? _officialFilter; // null: Todas, true: Oficiais, false: Criadas por Jogadores

  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = false;
  int _currentPage = 1;
  String? _error;

  List<TeamModel> _teams = const [];
  List<PlayerProfileModel> _players = const [];
  List<MatchModel> _openMatches = const [];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    final zone = ref.read(activeZoneProvider);
    final profile = ref.read(authSessionProvider).playerProfile;
    _selectedProvince = zone.province ?? profile?.province;
    _selectedMunicipality = zone.municipality ?? profile?.municipality;
    _loadProvinces();
    _load(reset: true);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_isLoadingMore &&
        !_isLoading &&
        _hasMore) {
      _load(reset: false);
    }
  }

  Future<void> _loadProvinces() async {
    try {
      final repo = ref.read(repositoryProvider);
      final provinces = await repo.getProvinces();
      final allMuns = await repo.getAllMunicipalities();
      final currentMuns = _selectedProvince != null
          ? await repo.getMunicipalities(_selectedProvince!.id)
          : allMuns;
      if (mounted) {
        setState(() {
          _provinces = provinces;
          _allMunicipalities = allMuns;
          _municipalities = currentMuns;
        });
      }
    } catch (_) {}
  }

  Future<void> _syncZoneToFilter(ActiveZoneState next) async {
    if (!next.isConfigured) return;
    setState(() {
      _selectedProvince = next.province;
      _selectedMunicipality = next.municipality;
    });
    try {
      final muns =
          await ref.read(repositoryProvider).getMunicipalities(next.province!.id);
      if (mounted) setState(() => _municipalities = muns);
    } catch (_) {}
    if (mounted) _load(reset: true);
  }

  Future<void> _load({required bool reset}) async {
    final targetPage = reset ? 1 : _currentPage + 1;
    setState(() {
      if (reset) {
        _isLoading = true;
        _error = null;
      } else {
        _isLoadingMore = true;
      }
    });

    try {
      final repo = ref.read(repositoryProvider);
      final q = _searchController.text.trim();

      if (_tabIndex == 0) {
        final res = await repo.discoverTeamsPaged(
          query: q,
          provinceId: _selectedProvince?.id,
          municipalityId: _selectedMunicipality?.id,
          day: _selectedDay,
          official: _officialFilter,
          page: targetPage,
        );
        if (!mounted) return;
        setState(() {
          _teams = reset ? res.items : [..._teams, ...res.items];
          _currentPage = res.currentPage;
          _hasMore = res.hasMore;
        });
      } else if (_tabIndex == 1) {
        final res = await repo.discoverPlayersPaged(
          query: q,
          provinceId: _selectedProvince?.id,
          municipalityId: _selectedMunicipality?.id,
          position: _selectedPosition,
          page: targetPage,
        );
        if (!mounted) return;
        setState(() {
          _players = reset ? res.items : [..._players, ...res.items];
          _currentPage = res.currentPage;
          _hasMore = res.hasMore;
        });
      } else {
        final zone = ref.read(activeZoneProvider);
        final profile = ref.read(authSessionProvider).playerProfile;
        final defaultProvince = zone.province ?? profile?.province;
        final defaultMunicipality = zone.municipality ?? profile?.municipality;

        if (defaultProvince == null || defaultMunicipality == null) {
          if (!mounted) return;
          setState(() {
            _openMatches = const [];
            _currentPage = 1;
            _hasMore = false;
          });
          return;
        }

        final res = await repo.discoverOpportunitiesPaged(
          query: q,
          provinceId: _selectedProvince?.id,
          municipalityId: _selectedMunicipality?.id,
          page: targetPage,
        );
        if (!mounted) return;
        setState(() {
          _openMatches = reset ? res.items : [..._openMatches, ...res.items];
          _currentPage = res.currentPage;
          _hasMore = res.hasMore;
        });
      }
    } catch (e) {
      if (mounted && reset) setState(() => _error = e.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isLoadingMore = false;
        });
      }
    }
  }

  int get _activeFiltersCount {
    int c = 0;
    if (_selectedProvince != null) c++;
    if (_selectedMunicipality != null) c++;
    if (_tabIndex == 0 && _officialFilter != null) c++;
    if (_tabIndex == 0 && _selectedDay != null) c++;
    if (_tabIndex == 1 && _selectedPosition != null) c++;
    return c;
  }

  Future<void> _openFilterSheet() async {
    LocationItem? tempProvince = _selectedProvince;
    LocationItem? tempMunicipality = _selectedMunicipality;
    List<LocationItem> tempMunicipalities = _selectedProvince != null
        ? List.of(_municipalities)
        : List.of(_allMunicipalities);
    String? tempPosition = _selectedPosition;
    String? tempDay = _selectedDay;
    bool? tempOfficial = _officialFilter;

    final applied = await showModalBottomSheet<bool>(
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
            final provinceItems = [_allProvincesOption, ..._provinces];
            final municipalityItems = [
              _allMunicipalitiesOption,
              ...tempMunicipalities,
            ];
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Filtros de Pesquisa',
                              style: tTheme.headlineMedium),
                          TextButton(
                            onPressed: () {
                              setModalState(() {
                                tempProvince = null;
                                tempMunicipality = null;
                                tempMunicipalities =
                                    List.of(_allMunicipalities);
                                tempPosition = null;
                                tempDay = null;
                                tempOfficial = null;
                              });
                            },
                            child: const Text('Limpar tudo'),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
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
                        title: Text(tempProvince?.name ?? 'Todas as províncias'),
                        trailing: const Icon(Icons.expand_more),
                        onTap: () async {
                          final picked = await showPeladeirosBottomSheetPicker<
                              LocationItem>(
                            context: ctx,
                            title: 'Escolher Província',
                            items: provinceItems,
                            labelBuilder: (p) => p.name,
                            selectedItem: tempProvince ?? _allProvincesOption,
                          );
                          if (picked != null) {
                            if (picked.id == 0) {
                              setModalState(() {
                                tempProvince = null;
                                tempMunicipality = null;
                                tempMunicipalities =
                                    List.of(_allMunicipalities);
                              });
                            } else {
                              final muns = await ref
                                  .read(repositoryProvider)
                                  .getMunicipalities(picked.id);
                              setModalState(() {
                                tempProvince = picked;
                                tempMunicipality = null;
                                tempMunicipalities = muns;
                              });
                            }
                          }
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text('Localidade', style: tTheme.labelMedium),
                      const SizedBox(height: AppSpacing.xs),
                      ListTile(
                        enabled: tempProvince != null,
                        shape: RoundedRectangleBorder(
                          borderRadius: AppRadii.input,
                          side: const BorderSide(
                              color: AppColors.lightOutlineVariant),
                        ),
                        leading: Icon(
                          Icons.place_outlined,
                          color: tempProvince != null
                              ? AppColors.brandGreen
                              : AppColors.lightOnSurfaceVariant,
                        ),
                        title: Text(
                          tempProvince == null
                              ? 'Todas as localidades'
                              : (tempMunicipality?.name ??
                                  'Todas as localidades'),
                        ),
                        subtitle: tempProvince == null
                            ? const Text('Selecciona primeiro uma província')
                            : null,
                        trailing: const Icon(Icons.expand_more),
                        onTap: tempProvince == null
                            ? null
                            : () async {
                                final picked =
                                    await showPeladeirosBottomSheetPicker<
                                        LocationItem>(
                                  context: ctx,
                                  title: 'Escolher Localidade',
                                  items: municipalityItems,
                                  labelBuilder: (m) => m.name,
                                  selectedItem: tempMunicipality ??
                                      _allMunicipalitiesOption,
                                );
                                if (picked != null) {
                                  setModalState(() {
                                    tempMunicipality =
                                        picked.id == 0 ? null : picked;
                                  });
                                }
                              },
                      ),
                      if (_tabIndex == 0) ...[
                        const SizedBox(height: AppSpacing.md),
                        Text('Tipo de Equipa', style: tTheme.labelMedium),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.xs,
                          children: [
                            ChoiceChip(
                              label: const Text('Todas'),
                              selected: tempOfficial == null,
                              selectedColor: AppColors.statusConfirmedContainer,
                              onSelected: (_) =>
                                  setModalState(() => tempOfficial = null),
                            ),
                            ChoiceChip(
                              label: const Text('Oficiais'),
                              selected: tempOfficial == true,
                              selectedColor: AppColors.statusConfirmedContainer,
                              onSelected: (_) =>
                                  setModalState(() => tempOfficial = true),
                            ),
                            ChoiceChip(
                              label: const Text('Criadas por Jogadores'),
                              selected: tempOfficial == false,
                              selectedColor: AppColors.statusConfirmedContainer,
                              onSelected: (_) =>
                                  setModalState(() => tempOfficial = false),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text('Dia Disponível', style: tTheme.labelMedium),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.xs,
                          children: [
                            for (final day in const [
                              ('mon', 'Seg'),
                              ('tue', 'Ter'),
                              ('wed', 'Qua'),
                              ('thu', 'Qui'),
                              ('fri', 'Sex'),
                              ('sat', 'Sáb'),
                              ('sun', 'Dom'),
                            ])
                              ChoiceChip(
                                label: Text(day.$2),
                                selected: tempDay == day.$1,
                                selectedColor:
                                    AppColors.statusConfirmedContainer,
                                onSelected: (sel) => setModalState(
                                    () => tempDay = sel ? day.$1 : null),
                              ),
                          ],
                        ),
                      ],
                      if (_tabIndex == 1) ...[
                        const SizedBox(height: AppSpacing.md),
                        Text('Posição do Jogador', style: tTheme.labelMedium),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.xs,
                          children: [
                            for (final pos in const [
                              ('goalkeeper', 'Guarda-redes'),
                              ('defender', 'Defesa'),
                              ('midfielder', 'Médio'),
                              ('forward', 'Avançado'),
                            ])
                              ChoiceChip(
                                label: Text(pos.$2),
                                selected: tempPosition == pos.$1,
                                selectedColor:
                                    AppColors.statusConfirmedContainer,
                                onSelected: (sel) => setModalState(
                                    () => tempPosition = sel ? pos.$1 : null),
                              ),
                          ],
                        ),
                      ],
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
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Aplicar Filtros'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (applied == true && mounted) {
      setState(() {
        _selectedProvince = tempProvince;
        _selectedMunicipality = tempMunicipality;
        _municipalities = tempMunicipalities;
        _selectedPosition = tempPosition;
        _selectedDay = tempDay;
        _officialFilter = tempOfficial;
      });
      _load(reset: true);
    }
  }

  void _clearFilters() {
    setState(() {
      _selectedProvince = null;
      _selectedMunicipality = null;
      _municipalities = List.of(_allMunicipalities);
      _selectedPosition = null;
      _selectedDay = null;
      _officialFilter = null;
      _searchController.clear();
    });
    _load(reset: true);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String _) {
    _searchDebounce?.cancel();
    setState(() {});
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) _load(reset: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    ref.listen<ActiveZoneState>(activeZoneProvider, (_, next) {
      _syncZoneToFilter(next);
    });
    final hasActiveFilters = _selectedProvince != null ||
        _selectedMunicipality != null ||
        _selectedPosition != null ||
        _selectedDay != null ||
        _officialFilter != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Descobrir'),
        actions: [
          if (hasActiveFilters)
            TextButton(onPressed: _clearFilters, child: const Text('Limpar')),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        child: Column(
          children: [
            SegmentedPillTabs(
              labels: const ['Equipas', 'Jogadores', 'Vagas'],
              selectedIndex: _tabIndex,
              onSelected: (i) {
                setState(() => _tabIndex = i);
                _load(reset: true);
              },
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              tooltip: 'Limpar pesquisa',
                              onPressed: () {
                                _searchDebounce?.cancel();
                                _searchController.clear();
                                setState(() {});
                                _load(reset: true);
                              },
                              icon: const Icon(Icons.close, size: 18),
                            )
                          : null,
                      hintText: switch (_tabIndex) {
                        1 => 'Pesquisar jogador pelo nome...',
                        2 => 'Pesquisar jogo aberto ou campo...',
                        _ => 'Pesquisar equipa pelo nome...',
                      },
                      filled: true,
                      fillColor: AppColors.lightSurfaceContainer,
                    ),
                    onChanged: _onSearchChanged,
                    onSubmitted: (_) {
                      _searchDebounce?.cancel();
                      _load(reset: true);
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Badge(
                  isLabelVisible: _activeFiltersCount > 0,
                  label: Text('$_activeFiltersCount'),
                  backgroundColor: AppColors.brandGreen,
                  child: IconButton.filledTonal(
                    tooltip: 'Abrir filtros',
                    style: IconButton.styleFrom(
                      backgroundColor: _activeFiltersCount > 0
                          ? AppColors.statusConfirmedContainer
                          : AppColors.lightSurfaceContainer,
                      foregroundColor: _activeFiltersCount > 0
                          ? AppColors.brandGreen
                          : AppColors.lightOnSurface,
                      minimumSize: const Size(48, 48),
                      shape:
                          RoundedRectangleBorder(borderRadius: AppRadii.input),
                    ),
                    onPressed: _openFilterSheet,
                    icon: const Icon(Icons.tune),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.brandGreen))
                  : _error != null
                      ? ErrorStateView(
                          message: _error!, onRetry: () => _load(reset: true))
                      : _buildTabBody(textTheme),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBody(TextTheme textTheme) {
    if (_tabIndex == 1) {
      if (_players.isEmpty) {
        return const EmptyStateView(
          icon: Icons.person_search_outlined,
          title: 'Nenhum jogador encontrado',
          subtitle: 'Tenta ajustar a província, localidade ou posição.',
        );
      }
      return RefreshIndicator(
        color: AppColors.brandGreen,
        onRefresh: () => _load(reset: true),
        child: ListView.separated(
          controller: _scrollController,
          itemCount: _players.length + (_isLoadingMore ? 1 : 0),
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (_, idx) {
            if (idx >= _players.length) {
              return const Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.brandGreen),
                ),
              );
            }
            final p = _players[idx];
            return ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: AppRadii.card,
                side: const BorderSide(color: AppColors.lightOutlineVariant),
              ),
              leading: PlayerAvatar(photoUrl: p.photoUrl, name: p.fullName),
              title: Text(p.fullName, style: textTheme.titleMedium),
              subtitle: Text(
                '${p.positionLabel} • ${p.locationLabel}',
                style: textTheme.bodySmall,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/players/${p.userId}'),
            );
          },
        ),
      );
    }

    if (_tabIndex == 2) {
      final zone = ref.watch(activeZoneProvider);
      final profile = ref.watch(authSessionProvider).playerProfile;
      final defaultProvince = zone.province ?? profile?.province;
      final defaultMunicipality = zone.municipality ?? profile?.municipality;

      if (defaultProvince == null || defaultMunicipality == null) {
        return EmptyStateView(
          icon: Icons.location_on_outlined,
          title: 'Define a tua zona para ver Vagas',
          subtitle:
              'É obrigatório definir a tua Província e Localidade para veres jogos abertos na tua zona.',
          actionLabel: 'Definir Minha Zona',
          onAction: () async {
            final route = profile == null
                ? '/onboarding/register-player'
                : '/profile/edit';
            await context.push(route);
            await ref.read(authSessionProvider.notifier).refreshMe();
            _load(reset: true);
          },
        );
      }

      final activeZoneLabel = _selectedProvince == null && _selectedMunicipality == null
          ? 'Todas as províncias'
          : _selectedProvince != null && _selectedMunicipality != null
              ? '${_selectedMunicipality!.name}, ${_selectedProvince!.name}'
              : _selectedProvince != null
                  ? '${_selectedProvince!.name} (todas as localidades)'
                  : _selectedMunicipality!.name;

      if (_openMatches.isEmpty) {
        return EmptyStateView(
          icon: Icons.sports_soccer_outlined,
          title: 'Sem jogos abertos em $activeZoneLabel',
          subtitle:
              'Quando um administrador abrir vagas na tua zona, o jogo aparecerá aqui. Podes também usar o botão de filtro para ver noutras zonas.',
          actionLabel: 'Alterar Zona no Filtro',
          onAction: _openFilterSheet,
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              children: [
                const Icon(Icons.location_on,
                    size: 15, color: AppColors.brandGreen),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'Vagas em: $activeZoneLabel',
                    style: textTheme.labelSmall
                        ?.copyWith(color: AppColors.brandGreen),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.brandGreen,
              onRefresh: () => _load(reset: true),
              child: ListView.separated(
                controller: _scrollController,
                itemCount: _openMatches.length + (_isLoadingMore ? 1 : 0),
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (_, idx) {
                  if (idx >= _openMatches.length) {
                    return const Padding(
                      padding: EdgeInsets.all(AppSpacing.md),
                      child: Center(
                        child: CircularProgressIndicator(
                            color: AppColors.brandGreen),
                      ),
                    );
                  }
                  final m = _openMatches[idx];
                  final slotsLabel = m.openSlotsLimit != null
                      ? '${m.openParticipantsCount}/${m.openSlotsLimit} vagas ocupadas'
                      : '${m.openParticipantsCount} jogadores extras';

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      MatchCard(
                        match: m,
                        onTap: () async {
                          await context.push('/matches/${m.id}');
                          _load(reset: true);
                        },
                      ),
                      Padding(
                        padding:
                            const EdgeInsets.only(top: 6, left: 4, right: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.group_add_outlined,
                                    size: 16, color: AppColors.brandGreen),
                                const SizedBox(width: 6),
                                Text(
                                  'Vaga Aberta • $slotsLabel',
                                  style: textTheme.labelSmall
                                      ?.copyWith(color: AppColors.brandGreen),
                                ),
                              ],
                            ),
                            if (m.isViewerJoined)
                              Text('Inscrito',
                                  style: textTheme.labelMedium
                                      ?.copyWith(color: AppColors.brandGreen))
                            else if (m.allowedActions.canJoinOpenMatch)
                              TextButton(
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 2),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                onPressed: () async {
                                  try {
                                    await ref
                                        .read(repositoryProvider)
                                        .joinOpenMatch(m.id);
                                    if (!mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text(
                                              'Juntaste-te à partida com sucesso!')),
                                    );
                                    _load(reset: true);
                                  } catch (e) {
                                    if (!mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(e.toString())),
                                    );
                                  }
                                },
                                child: const Text('Participar'),
                              ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      );
    }

    if (_teams.isEmpty) {
      return const EmptyStateView(
        icon: Icons.groups_outlined,
        title: 'Nenhuma equipa encontrada',
        subtitle: 'Tenta ajustar a província, localidade ou tipo de equipa.',
      );
    }

    return RefreshIndicator(
      color: AppColors.brandGreen,
      onRefresh: () => _load(reset: true),
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: _teams.length + (_isLoadingMore ? 1 : 0),
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (_, idx) {
          if (idx >= _teams.length) {
            return const Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.brandGreen),
              ),
            );
          }
          final t = _teams[idx];
          return ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: AppRadii.card,
              side: BorderSide(
                color: t.isOfficial
                    ? AppColors.brandGreen.withValues(alpha: 0.4)
                    : AppColors.lightOutlineVariant,
              ),
            ),
            leading: TeamShield(emblemUrl: t.emblemUrl, size: 44),
            title: Row(
              children: [
                Flexible(
                  child: Text(t.name,
                      style: textTheme.titleMedium,
                      overflow: TextOverflow.ellipsis),
                ),
                const SizedBox(width: AppSpacing.xs),
                TeamOriginBadge(isOfficial: t.isOfficial, compact: true),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${t.locationLabel} • ${t.playersCount} jogadores',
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
          );
        },
      ),
    );
  }
}
