import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/models/domain_models.dart';
import '../../../shared/widgets/async_state_view.dart';
import '../../../shared/widgets/match_card.dart';

class MatchesScreen extends ConsumerStatefulWidget {
  const MatchesScreen({super.key});

  @override
  ConsumerState<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends ConsumerState<MatchesScreen> {
  String _filter = 'all';
  String? _statusFilter;
  final _scrollController = ScrollController();

  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = false;
  int _currentPage = 1;
  String? _error;
  List<MatchModel> _matches = const [];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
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
      final res = await ref.read(repositoryProvider).getMatchesPaged(
            filter: _filter,
            status: _statusFilter,
            page: targetPage,
          );
      if (!mounted) return;
      setState(() {
        _matches = reset ? res.items : [..._matches, ...res.items];
        _currentPage = res.currentPage;
        _hasMore = res.hasMore;
      });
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

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTeamAdmin = ref.watch(authSessionProvider).managedTeamsCount > 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Confrontos'),
        actions: [
          if (isTeamAdmin)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.md),
              child: IconButton(
                tooltip: 'Marcar nova partida',
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.statusConfirmedContainer,
                  foregroundColor: AppColors.brandGreen,
                ),
                onPressed: () => context.push('/matches/new'),
                icon: const Icon(Icons.add),
              ),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        child: Column(
          children: [
            Row(
              children: [
                for (final item in const [
                  ('all', 'Todos'),
                  ('received', 'Recebidos'),
                  ('sent', 'Enviados'),
                ])
                  Expanded(
                    child: Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                      child: SizedBox(
                        height: AppSpacing.minTouchTarget,
                        child: FilledButton(
                          onPressed: () {
                            setState(() => _filter = item.$1);
                            _load(reset: true);
                          },
                          style: FilledButton.styleFrom(
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            backgroundColor: _filter == item.$1
                                ? AppColors.brandGreen
                                : AppColors.lightSurfaceContainer,
                            foregroundColor: _filter == item.$1
                                ? AppColors.onBrandGreen
                                : AppColors.lightOnSurface,
                            shape: const StadiumBorder(),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              item.$2,
                              maxLines: 1,
                              softWrap: false,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final st in const [
                    (null, 'Todos os estados'),
                    ('proposed', 'Proposto'),
                    ('confirmed', 'Confirmado'),
                    ('realized', 'Realizado'),
                    ('cancelled', 'Cancelado'),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: ChoiceChip(
                        label: Text(
                          st.$2,
                          maxLines: 1,
                          softWrap: false,
                        ),
                        selected: _statusFilter == st.$1,
                        selectedColor: AppColors.statusConfirmedContainer,
                        checkmarkColor: AppColors.brandGreen,
                        side: BorderSide(
                          color: _statusFilter == st.$1
                              ? AppColors.brandGreen
                              : AppColors.lightOutlineVariant,
                        ),
                        labelStyle: TextStyle(
                          fontWeight: _statusFilter == st.$1
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: _statusFilter == st.$1
                              ? AppColors.onStatusConfirmedContainer
                              : Theme.of(context).colorScheme.onSurface,
                        ),
                        onSelected: (_) {
                          setState(() => _statusFilter = st.$1);
                          _load(reset: true);
                        },
                      ),
                    ),
                ],
              ),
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
                      : _matches.isEmpty
                          ? EmptyStateView(
                              icon: Icons.sports_soccer_outlined,
                              title: 'Ainda sem confrontos registados',
                              subtitle: isTeamAdmin
                                  ? 'Aqui aparecem os jogos marcados e recebidos pelas tuas equipas.'
                                  : 'Aqui aparecem apenas os jogos marcados ou recebidos pelas equipas onde jogas.',
                              actionLabel: isTeamAdmin ? 'Marcar Partida' : null,
                              onAction: isTeamAdmin
                                  ? () => context.push('/matches/new')
                                  : null,
                            )
                          : RefreshIndicator(
                              color: AppColors.brandGreen,
                              onRefresh: () => _load(reset: true),
                              child: ListView.separated(
                                controller: _scrollController,
                                itemCount:
                                    _matches.length + (_isLoadingMore ? 1 : 0),
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: AppSpacing.md),
                                itemBuilder: (_, idx) {
                                  if (idx >= _matches.length) {
                                    return const Padding(
                                      padding: EdgeInsets.all(AppSpacing.md),
                                      child: Center(
                                        child: CircularProgressIndicator(
                                            color: AppColors.brandGreen),
                                      ),
                                    );
                                  }
                                  final m = _matches[idx];
                                  return MatchCard(
                                    match: m,
                                    onTap: () =>
                                        context.push('/matches/${m.id}'),
                                  );
                                },
                              ),
                            ),
            ),
          ],
        ),
      ),
    );
  }
}
