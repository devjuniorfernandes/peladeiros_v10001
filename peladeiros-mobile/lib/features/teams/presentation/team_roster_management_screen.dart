import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/models/domain_models.dart';
import '../../../shared/widgets/async_state_view.dart';
import '../../../shared/widgets/peladeiros_button.dart';
import '../../../shared/widgets/segmented_pill_tabs.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/widgets/team_shield.dart';

class TeamRosterManagementScreen extends ConsumerStatefulWidget {
  const TeamRosterManagementScreen({
    super.key,
    required this.teamId,
    this.initialTab = 0,
  });

  final int teamId;
  final int initialTab;

  @override
  ConsumerState<TeamRosterManagementScreen> createState() =>
      _TeamRosterManagementScreenState();
}

class _TeamRosterManagementScreenState
    extends ConsumerState<TeamRosterManagementScreen> {
  late int _tabIndex;
  bool _isLoading = true;
  String? _error;
  List<Map<String, dynamic>> _members = const [];
  List<MembershipRequestModel> _requests = const [];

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
      final repo = ref.read(repositoryProvider);
      final members = await repo.getTeamPlayers(widget.teamId);
      final requests = await repo.getTeamMembershipRequests(widget.teamId);
      if (!mounted) return;
      setState(() {
        _members = members;
        _requests = requests;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _editJersey(int userId, int? currentJersey) async {
    final ctrl = TextEditingController(text: currentJersey?.toString() ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Número da Camisola'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: '1 a 99'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
            style:
                FilledButton.styleFrom(backgroundColor: AppColors.brandGreen),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (ok == true) {
      final numValue = int.tryParse(ctrl.text.trim());
      if (numValue != null && numValue >= 1 && numValue <= 99) {
        await ref.read(repositoryProvider).updateTeamPlayer(
              widget.teamId,
              userId,
              jerseyNumber: numValue,
            );
        await _load();
      }
    }
  }

  Future<void> _removeMember(int userId, String name) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remover jogador?'),
        content: Text('Pretendes remover $name do plantel activo?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: AppColors.statusCancelled),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
    if (ok == true) {
      try {
        await ref
            .read(repositoryProvider)
            .removeTeamPlayer(widget.teamId, userId);
        await _load();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(e.toString())));
        }
      }
    }
  }

  Future<void> _respondRequest(int requestId, bool accept) async {
    try {
      final repo = ref.read(repositoryProvider);
      if (accept) {
        await repo.acceptMembershipRequest(requestId);
      } else {
        await repo.rejectMembershipRequest(requestId);
      }
      await _load();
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
    final incomingRequests =
        _requests.where((r) => r.direction == 'player_to_team').toList();
    final sentInvites =
        _requests.where((r) => r.direction == 'team_to_player').toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Gestão do Plantel')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        child: Column(
          children: [
            SegmentedPillTabs(
              labels: const ['Plantel', 'Pedidos', 'Convites'],
              selectedIndex: _tabIndex,
              onSelected: (i) => setState(() => _tabIndex = i),
            ),
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.brandGreen))
                  : _error != null
                      ? ErrorStateView(message: _error!, onRetry: _load)
                      : _tabIndex == 0
                          ? ListView.separated(
                              itemCount: _members.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: AppSpacing.sm),
                              itemBuilder: (_, idx) {
                                final entry = _members[idx];
                                final profile = entry['player_profile']
                                    as Map<String, dynamic>?;
                                final name =
                                    profile?['full_name']?.toString() ??
                                        'Jogador';
                                final userId =
                                    (entry['user_id'] as num).toInt();
                                final role =
                                    entry['role']?.toString() ?? 'member';
                                final jersey =
                                    (entry['jersey_number'] as num?)?.toInt();

                                return ListTile(
                                  tileColor: AppColors.lightSurfaceContainerLow,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: AppRadii.card),
                                  leading: PlayerAvatar(
                                    photoUrl: profile?['photo_url']?.toString(),
                                    name: name,
                                  ),
                                  title:
                                      Text(name, style: textTheme.titleMedium),
                                  subtitle: Text(
                                    role == 'manager' ? 'Gestor' : 'Membro',
                                    style: textTheme.bodySmall,
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        tooltip: 'Alterar camisola',
                                        onPressed: () =>
                                            _editJersey(userId, jersey),
                                        icon: Container(
                                          width: 32,
                                          height: 32,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: AppColors
                                                .statusConfirmedContainer,
                                            borderRadius: BorderRadius.circular(
                                                AppRadii.sm),
                                          ),
                                          child: Text(
                                            jersey != null ? '$jersey' : '#',
                                            style:
                                                textTheme.labelMedium?.copyWith(
                                              color: AppColors
                                                  .onStatusConfirmedContainer,
                                            ),
                                          ),
                                        ),
                                      ),
                                      if (role != 'manager')
                                        IconButton(
                                          tooltip: 'Remover jogador',
                                          onPressed: () =>
                                              _removeMember(userId, name),
                                          icon: const Icon(
                                            Icons.person_remove_outlined,
                                            color: AppColors.statusCancelled,
                                          ),
                                        ),
                                    ],
                                  ),
                                );
                              },
                            )
                          : _tabIndex == 1
                              ? incomingRequests.isEmpty
                                  ? const EmptyStateView(
                                      icon: Icons.inbox_outlined,
                                      title: 'Sem pedidos recebidos',
                                      subtitle:
                                          'Quando jogadores pedirem para entrar na equipa, aparecerão aqui.',
                                    )
                                  : ListView.separated(
                                      itemCount: incomingRequests.length,
                                      separatorBuilder: (_, __) =>
                                          const SizedBox(height: AppSpacing.md),
                                      itemBuilder: (_, idx) {
                                        final req = incomingRequests[idx];
                                        final player = req.player;
                                        return Container(
                                          padding: const EdgeInsets.all(
                                              AppSpacing.lg),
                                          decoration: BoxDecoration(
                                            color: AppColors.lightSurface,
                                            borderRadius: AppRadii.card,
                                            border: Border.all(
                                                color: AppColors
                                                    .lightOutlineVariant),
                                          ),
                                          child: Column(
                                            children: [
                                              Row(
                                                children: [
                                                  PlayerAvatar(
                                                    photoUrl: player?.photoUrl,
                                                    name: player?.fullName ??
                                                        'Jogador',
                                                  ),
                                                  const SizedBox(
                                                      width: AppSpacing.md),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                            player?.fullName ??
                                                                'Jogador',
                                                            style: textTheme
                                                                .titleMedium),
                                                        Text(
                                                            player?.positionLabel ??
                                                                '',
                                                            style: textTheme
                                                                .bodySmall),
                                                      ],
                                                    ),
                                                  ),
                                                  StatusBadge.fromRequestStatus(
                                                      req.status),
                                                ],
                                              ),
                                              if (req.status == 'pending') ...[
                                                const SizedBox(
                                                    height: AppSpacing.md),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: PeladeirosButton(
                                                        label: 'Recusar',
                                                        variant:
                                                            PeladeirosButtonVariant
                                                                .secondary,
                                                        onPressed: () =>
                                                            _respondRequest(
                                                                req.id, false),
                                                      ),
                                                    ),
                                                    const SizedBox(
                                                        width: AppSpacing.sm),
                                                    Expanded(
                                                      child: PeladeirosButton(
                                                        label: 'Aceitar',
                                                        onPressed: () =>
                                                            _respondRequest(
                                                                req.id, true),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ],
                                          ),
                                        );
                                      },
                                    )
                              : sentInvites.isEmpty
                                  ? const EmptyStateView(
                                      icon: Icons.send_outlined,
                                      title: 'Sem convites enviados',
                                      subtitle:
                                          'Podes convidar jogadores a partir do perfil público deles em Descobrir.',
                                    )
                                  : ListView.separated(
                                      itemCount: sentInvites.length,
                                      separatorBuilder: (_, __) =>
                                          const SizedBox(height: AppSpacing.sm),
                                      itemBuilder: (_, idx) {
                                        final inv = sentInvites[idx];
                                        return ListTile(
                                          shape: RoundedRectangleBorder(
                                            borderRadius: AppRadii.card,
                                            side: const BorderSide(
                                                color: AppColors
                                                    .lightOutlineVariant),
                                          ),
                                          leading: PlayerAvatar(
                                            photoUrl: inv.player?.photoUrl,
                                            name: inv.player?.fullName ??
                                                'Jogador',
                                          ),
                                          title: Text(
                                              inv.player?.fullName ?? 'Jogador',
                                              style: textTheme.titleMedium),
                                          subtitle: Text(
                                              inv.player?.positionLabel ?? '',
                                              style: textTheme.bodySmall),
                                          trailing:
                                              StatusBadge.fromRequestStatus(
                                                  inv.status),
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
