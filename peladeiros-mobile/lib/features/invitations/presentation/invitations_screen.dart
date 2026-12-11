import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/models/domain_models.dart';
import '../../../shared/widgets/async_state_view.dart';
import '../../../shared/widgets/peladeiros_button.dart';
import '../../../shared/widgets/segmented_pill_tabs.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/widgets/team_shield.dart';
import '../../teams/presentation/my_teams_screen.dart';

class InvitationsScreen extends ConsumerStatefulWidget {
  const InvitationsScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  ConsumerState<InvitationsScreen> createState() => _InvitationsScreenState();
}

class _InvitationsScreenState extends ConsumerState<InvitationsScreen> {
  late int _tabIndex;
  bool _isLoading = true;
  String? _error;
  List<MembershipRequestModel> _items = const [];

  @override
  void initState() {
    super.initState();
    _tabIndex = widget.initialTab;
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final direction = _tabIndex == 0 ? 'team_to_player' : 'player_to_team';
      final list = await ref
          .read(repositoryProvider)
          .getMyMembershipRequests(direction: direction);
      if (mounted) setState(() => _items = list);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _respond(int requestId, bool accept) async {
    try {
      final repo = ref.read(repositoryProvider);
      if (accept) {
        await repo.acceptMembershipRequest(requestId);
      } else {
        await repo.rejectMembershipRequest(requestId);
      }
      await ref.read(authSessionProvider.notifier).refreshMe();
      ref.invalidate(myTeamsProvider);
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(accept ? 'Convite aceite! Agora fazes parte da equipa.' : 'Convite recusado.'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _cancelRequest(int requestId) async {
    try {
      await ref.read(repositoryProvider).cancelMembershipRequest(requestId);
      await ref.read(authSessionProvider.notifier).refreshMe();
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Solicitação cancelada.')),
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

    return Scaffold(
      appBar: AppBar(title: const Text('Convites e Solicitações')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        child: Column(
          children: [
            SegmentedPillTabs(
              labels: const ['Convites', 'Minhas Solicitações'],
              selectedIndex: _tabIndex,
              onSelected: (i) {
                setState(() => _tabIndex = i);
                _load();
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.brandGreen))
                  : _error != null
                      ? ErrorStateView(message: _error!, onRetry: _load)
                      : _items.isEmpty
                          ? EmptyStateView(
                              icon: Icons.mail_outline,
                              title: _tabIndex == 0
                                  ? 'Sem convites pendentes'
                                  : 'Sem solicitações enviadas',
                              subtitle: _tabIndex == 0
                                  ? 'Quando uma equipa te convidar, o convite aparecerá aqui.'
                                  : 'Podes solicitar adesão a partir do perfil de qualquer equipa.',
                            )
                          : ListView.separated(
                              itemCount: _items.length,
                              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                              itemBuilder: (_, idx) {
                                final item = _items[idx];
                                final team = item.team;
                                return Container(
                                  padding: const EdgeInsets.all(AppSpacing.lg),
                                  decoration: BoxDecoration(
                                    color: AppColors.lightSurface,
                                    borderRadius: AppRadii.card,
                                    border: Border.all(color: AppColors.lightOutlineVariant),
                                  ),
                                  child: Column(
                                    children: [
                                      InkWell(
                                        onTap: team != null
                                            ? () => context.push('/teams/${team.id}')
                                            : null,
                                        child: Row(
                                          children: [
                                            TeamShield(emblemUrl: team?.emblemUrl, size: 46),
                                            const SizedBox(width: AppSpacing.md),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(team?.name ?? 'Equipa', style: textTheme.titleMedium),
                                                  Text(team?.locationLabel ?? 'Angola', style: textTheme.bodySmall),
                                                ],
                                              ),
                                            ),
                                            if (_tabIndex == 1 || item.status != 'pending')
                                              StatusBadge.fromRequestStatus(item.status),
                                          ],
                                        ),
                                      ),
                                      if (_tabIndex == 0 && item.status == 'pending') ...[
                                        const SizedBox(height: AppSpacing.md),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: PeladeirosButton(
                                                label: 'Recusar',
                                                variant: PeladeirosButtonVariant.secondary,
                                                onPressed: () => _respond(item.id, false),
                                              ),
                                            ),
                                            const SizedBox(width: AppSpacing.sm),
                                            Expanded(
                                              child: PeladeirosButton(
                                                label: 'Aceitar',
                                                onPressed: () => _respond(item.id, true),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                      if (_tabIndex == 1 && item.status == 'pending') ...[
                                        const SizedBox(height: AppSpacing.md),
                                        PeladeirosButton(
                                          label: 'Cancelar Solicitação',
                                          variant: PeladeirosButtonVariant.destructive,
                                          onPressed: () => _cancelRequest(item.id),
                                        ),
                                      ],
                                    ],
                                  ),
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }
}
