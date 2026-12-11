import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/models/domain_models.dart';
import '../../../shared/widgets/async_state_view.dart';
import '../../../shared/widgets/peladeiros_button.dart';
import '../../../shared/widgets/team_shield.dart';

class CreateMatchScreen extends ConsumerStatefulWidget {
  const CreateMatchScreen({
    super.key,
    this.preselectedHostTeamId,
    this.preselectedGuestTeamId,
  });

  final int? preselectedHostTeamId;
  final int? preselectedGuestTeamId;

  @override
  ConsumerState<CreateMatchScreen> createState() => _CreateMatchScreenState();
}

class _CreateMatchScreenState extends ConsumerState<CreateMatchScreen> {
  final _notesController = TextEditingController();
  final _openSlotsController = TextEditingController();
  List<TeamModel> _myManagedTeams = const [];
  List<TeamModel> _availableOpponents = const [];
  List<FieldModel> _fields = const [];

  TeamModel? _hostTeam;
  TeamModel? _guestTeam;
  FieldModel? _selectedField;
  DateTime _date = DateTime.now().add(const Duration(days: 3));
  TimeOfDay _time = const TimeOfDay(hour: 20, minute: 0);
  final Set<String> _altDays = {'wed', 'fri', 'sat'};
  bool _isOpenForPlayers = false;
  bool _isLoadingInitial = true;
  bool _isSubmitting = false;

  static const _weekDays = [
    ('mon', 'Seg'),
    ('tue', 'Ter'),
    ('wed', 'Qua'),
    ('thu', 'Qui'),
    ('fri', 'Sex'),
    ('sat', 'Sáb'),
    ('sun', 'Dom'),
  ];

  @override
  void initState() {
    super.initState();
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    try {
      final repo = ref.read(repositoryProvider);
      final myTeams = await repo.getMyTeams();
      final opponents = await repo.discoverTeams();
      final fields = await repo.getFields();

      TeamModel? preselectedGuest;
      if (widget.preselectedGuestTeamId != null) {
        preselectedGuest = await repo.getTeam(widget.preselectedGuestTeamId!);
      }

      if (!mounted) return;
      final eligibleManaged = widget.preselectedGuestTeamId != null
          ? myTeams.managed
              .where((t) => t.id != widget.preselectedGuestTeamId)
              .toList()
          : myTeams.managed;
      final selectedHost = eligibleManaged.isEmpty
          ? null
          : eligibleManaged.firstWhere(
              (t) => t.id == widget.preselectedHostTeamId,
              orElse: () => eligibleManaged.first,
            );
      final filteredOpponents = opponents
          .where((t) => selectedHost == null || t.id != selectedHost.id)
          .toList();
      setState(() {
        _myManagedTeams = eligibleManaged;
        _hostTeam = selectedHost;
        _availableOpponents = filteredOpponents;
        _guestTeam = preselectedGuest ??
            (filteredOpponents.isNotEmpty ? filteredOpponents.first : null);
        _fields = fields;
        _selectedField = fields.isNotEmpty ? fields.first : null;
      });
    } catch (_) {
    } finally {
      if (mounted) setState(() => _isLoadingInitial = false);
    }
  }

  Future<void> _submit() async {
    if (_hostTeam == null || _guestTeam == null || _selectedField == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Selecciona a tua equipa, a equipa adversária e o campo.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final dateStr =
          '${_date.year}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}';
      final timeStr =
          '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}';

      final parsedLimit = int.tryParse(_openSlotsController.text.trim());
      final created = await ref.read(repositoryProvider).createMatch({
        'inviting_team_id': _hostTeam!.id,
        'invited_team_id': _guestTeam!.id,
        'match_date': dateStr,
        'match_time': timeStr,
        'field_id': _selectedField!.id,
        'alternative_days': _altDays.toList(),
        'is_open_for_players': _isOpenForPlayers,
        if (_isOpenForPlayers && parsedLimit != null && parsedLimit > 0)
          'open_slots_limit': parsedLimit,
        if (_notesController.text.trim().isNotEmpty)
          'observations': _notesController.text.trim(),
      });

      if (!mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Text('Convite Enviado!'),
          content: Text(
            'A partida com o ${_guestTeam!.name} foi registada com o estado Proposto.',
          ),
          actions: [
            FilledButton(
              style:
                  FilledButton.styleFrom(backgroundColor: AppColors.brandGreen),
              onPressed: () {
                Navigator.of(ctx).pop();
                context.go('/matches/${created.id}');
              },
              child: const Text('Ver Detalhes do Confronto'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    _openSlotsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final dateFormatted =
        '${_date.day.toString().padLeft(2, '0')}/${_date.month.toString().padLeft(2, '0')}/${_date.year}';
    final timeFormatted =
        '${_time.hour.toString().padLeft(2, '0')}h${_time.minute.toString().padLeft(2, '0')}';

    if (_isLoadingInitial) {
      return Scaffold(
        appBar: AppBar(title: const Text('Marcar Partida')),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.brandGreen),
        ),
      );
    }

    if (_myManagedTeams.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Marcar Partida')),
        body: EmptyStateView(
          icon: Icons.admin_panel_settings_outlined,
          title: 'Apenas administradores podem marcar jogos',
          subtitle:
              'Precisas de ser administrador de uma equipa para marcar partidas. Cria a tua própria equipa para começar.',
          actionLabel: 'Criar Minha Equipa',
          onAction: () => context.push('/onboarding/register-team'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Marcar Partida')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          children: [
            // Matchup Header
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: AppRadii.card,
                    onTap: _myManagedTeams.isNotEmpty
                        ? () async {
                            final picked =
                                await showPeladeirosBottomSheetPicker<
                                    TeamModel>(
                              context: context,
                              title: 'Escolher Sua Equipa',
                              items: _myManagedTeams,
                              labelBuilder: (t) => t.name,
                              selectedItem: _hostTeam,
                            );
                            if (picked != null) {
                              setState(() {
                                _hostTeam = picked;
                                if (_guestTeam?.id == picked.id &&
                                    widget.preselectedGuestTeamId == null) {
                                  _guestTeam = _availableOpponents
                                      .where((t) => t.id != picked.id)
                                      .firstOrNull;
                                }
                              });
                            }
                          }
                        : null,
                    child: Column(
                      children: [
                        TeamShield(emblemUrl: _hostTeam?.emblemUrl, size: 56),
                        const SizedBox(height: AppSpacing.xs),
                        Text(_hostTeam?.name ?? 'Sua Equipa',
                            style: textTheme.titleMedium,
                            textAlign: TextAlign.center),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Sua Equipa',
                                style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.onStatusConfirmedContainer)),
                            if (_myManagedTeams.length > 1)
                              const Icon(Icons.expand_more,
                                  size: 14, color: AppColors.brandGreen),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: AppColors.statusConfirmedContainer,
                    borderRadius: BorderRadius.circular(AppRadii.sm),
                  ),
                  child: Text('VS',
                      style: textTheme.labelLarge
                          ?.copyWith(color: AppColors.brandGreen)),
                ),
                Expanded(
                  child: InkWell(
                    borderRadius: AppRadii.card,
                    onTap: widget.preselectedGuestTeamId == null
                        ? () async {
                            final opponents = _availableOpponents
                                .where((t) =>
                                    _hostTeam == null || t.id != _hostTeam!.id)
                                .toList();
                            final picked =
                                await showPeladeirosBottomSheetPicker<
                                    TeamModel>(
                              context: context,
                              title: 'Seleccionar Equipa Convidada',
                              items: opponents,
                              labelBuilder: (t) => t.name,
                              selectedItem: _guestTeam,
                            );
                            if (picked != null) {
                              setState(() => _guestTeam = picked);
                            }
                          }
                        : null,
                    child: Column(
                      children: [
                        TeamShield(
                          emblemUrl: _guestTeam?.emblemUrl,
                          size: 56,
                          accentColor: AppColors.statusProposed,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(_guestTeam?.name ?? 'Escolher Adversário',
                            style: textTheme.titleMedium,
                            textAlign: TextAlign.center),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.preselectedGuestTeamId != null
                                  ? 'Equipa Convidada'
                                  : 'Escolher Convidada',
                              style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.lightOnSurfaceVariant),
                            ),
                            if (widget.preselectedGuestTeamId != null)
                              const Padding(
                                padding: EdgeInsets.only(left: 2),
                                child: Icon(Icons.lock_outline,
                                    size: 12,
                                    color: AppColors.lightOnSurfaceVariant),
                              )
                            else
                              const Icon(Icons.expand_more,
                                  size: 14,
                                  color: AppColors.lightOnSurfaceVariant),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: AppRadii.card,
                side: const BorderSide(color: AppColors.lightOutlineVariant),
              ),
              leading:
                  const Icon(Icons.calendar_month, color: AppColors.brandGreen),
              title: Text('Data do Jogo', style: textTheme.titleMedium),
              subtitle: Text(dateFormatted),
              trailing: const Icon(Icons.expand_more),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 180)),
                  initialDate: _date,
                );
                if (picked != null) setState(() => _date = picked);
              },
            ),
            const SizedBox(height: AppSpacing.md),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: AppRadii.card,
                side: const BorderSide(color: AppColors.lightOutlineVariant),
              ),
              leading: const Icon(Icons.schedule, color: AppColors.brandGreen),
              title: Text('Hora', style: textTheme.titleMedium),
              subtitle: Text(timeFormatted),
              trailing: const Icon(Icons.expand_more),
              onTap: () async {
                final picked =
                    await showTimePicker(context: context, initialTime: _time);
                if (picked != null) setState(() => _time = picked);
              },
            ),
            const SizedBox(height: AppSpacing.md),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: AppRadii.card,
                side: const BorderSide(color: AppColors.lightOutlineVariant),
              ),
              leading: const Icon(Icons.stadium, color: AppColors.brandGreen),
              title: Text('Campo', style: textTheme.titleMedium),
              subtitle: Text(_selectedField != null
                  ? '${_selectedField!.name} • ${_selectedField!.originLabel}'
                  : 'Seleccionar Campo'),
              trailing: const Icon(Icons.expand_more),
              onTap: () async {
                final picked =
                    await showPeladeirosBottomSheetPicker<FieldModel>(
                  context: context,
                  title: 'Seleccionar Campo',
                  items: _fields,
                  labelBuilder: (f) => '${f.name} (${f.originLabel})',
                  selectedItem: _selectedField,
                );
                if (picked != null) setState(() => _selectedField = picked);
              },
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () async {
                  final ctrl = TextEditingController();
                  final messenger = ScaffoldMessenger.of(context);
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Registar Novo Campo'),
                      content: TextField(
                        controller: ctrl,
                        decoration: const InputDecoration(
                            hintText: 'Ex.: Campo do Benfica'),
                      ),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Cancelar')),
                        FilledButton(
                          style: FilledButton.styleFrom(
                              backgroundColor: AppColors.brandGreen),
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Adicionar'),
                        ),
                      ],
                    ),
                  );
                  if (!mounted) return;
                  if (ok == true &&
                      ctrl.text.trim().length >= 2 &&
                      _hostTeam?.province != null &&
                      _hostTeam?.municipality != null) {
                    try {
                      final createdField =
                          await ref.read(repositoryProvider).createField({
                        'name': ctrl.text.trim(),
                        'province_id': _hostTeam!.province!.id,
                        'municipality_id': _hostTeam!.municipality!.id,
                        'team_id': _hostTeam!.id,
                      });
                      if (mounted) {
                        setState(() {
                          _fields = [..._fields, createdField];
                          _selectedField = createdField;
                        });
                      }
                    } catch (e) {
                      if (!mounted) return;
                      messenger
                          .showSnackBar(SnackBar(content: Text(e.toString())));
                    }
                  }
                },
                icon: const Icon(Icons.add_location_alt_outlined, size: 18),
                label: const Text('Adicionar outro campo'),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                borderRadius: AppRadii.card,
                border: Border.all(color: AppColors.lightOutlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Dias Alternativos (opcional)',
                      style: textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: _weekDays.map((day) {
                      final active = _altDays.contains(day.$1);
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                if (active) {
                                  _altDays.remove(day.$1);
                                } else {
                                  _altDays.add(day.$1);
                                }
                              });
                            },
                            borderRadius: BorderRadius.circular(AppRadii.sm),
                            child: Container(
                              height: 44,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: active
                                    ? AppColors.brandGreen
                                    : AppColors.lightSurfaceContainer,
                                borderRadius:
                                    BorderRadius.circular(AppRadii.sm),
                              ),
                              child: Text(
                                day.$2,
                                style: textTheme.labelSmall?.copyWith(
                                  color: active
                                      ? Colors.white
                                      : AppColors.lightOnSurface,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              decoration: BoxDecoration(
                borderRadius: AppRadii.card,
                border: Border.all(
                  color: _isOpenForPlayers
                      ? AppColors.brandGreen
                      : AppColors.lightOutlineVariant,
                ),
                color: _isOpenForPlayers
                    ? AppColors.statusConfirmedContainer.withValues(alpha: 0.45)
                    : null,
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    value: _isOpenForPlayers,
                    activeThumbColor: AppColors.brandGreen,
                    secondary: const Icon(Icons.group_add_outlined,
                        color: AppColors.brandGreen),
                    title: Text('Abrir vagas para outros jogadores',
                        style: textTheme.titleMedium),
                    subtitle: Text(
                      'Permite que qualquer jogador se junte a esta partida (aparece em Descobrir > Vagas).',
                      style: textTheme.bodySmall,
                    ),
                    onChanged: (val) => setState(() => _isOpenForPlayers = val),
                  ),
                  if (_isOpenForPlayers)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
                      child: TextField(
                        controller: _openSlotsController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Limite de vagas externas (opcional)',
                          hintText: 'Ex.: 4 (deixa vazio para sem limite)',
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Observações (opcional)',
                hintText: 'Ex.: Jogo amigável, levar coletes, etc.',
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            PeladeirosButton(
              label: 'Enviar Convite',
              icon: Icons.send,
              isLoading: _isSubmitting,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
