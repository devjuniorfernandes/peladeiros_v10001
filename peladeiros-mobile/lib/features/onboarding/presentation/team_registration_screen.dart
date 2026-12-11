import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/app_providers.dart';
import '../../../core/services/image_upload_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/models/domain_models.dart';
import '../../../shared/widgets/async_state_view.dart';
import '../../../shared/widgets/peladeiros_button.dart';

class TeamRegistrationScreen extends ConsumerStatefulWidget {
  const TeamRegistrationScreen({super.key});

  @override
  ConsumerState<TeamRegistrationScreen> createState() =>
      _TeamRegistrationScreenState();
}

class _TeamRegistrationScreenState
    extends ConsumerState<TeamRegistrationScreen> {
  final _adminNameController = TextEditingController();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _favoriteFieldController = TextEditingController();
  List<LocationItem> _provinces = const [];
  List<LocationItem> _municipalities = const [];
  LocationItem? _province;
  LocationItem? _municipality;
  final Set<String> _availableDays = {'sat', 'sun'};
  String? _localEmblemPath;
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
    _loadLocations();
  }

  Future<void> _loadLocations() async {
    try {
      final list = await ref.read(repositoryProvider).getProvinces();
      if (!mounted || list.isEmpty) return;
      final defaultProv =
          list.firstWhere((p) => p.code == 'LUA', orElse: () => list.first);
      setState(() {
        _provinces = list;
        _province = defaultProv;
      });
      final muns =
          await ref.read(repositoryProvider).getMunicipalities(defaultProv.id);
      if (!mounted) return;
      setState(() {
        _municipalities = muns;
        _municipality = muns.isNotEmpty ? muns.first : null;
      });
    } catch (_) {}
  }

  Future<void> _pickEmblem() async {
    final cropped = await ref
        .read(imageUploadServiceProvider)
        .showSourcePickerAndCrop(
            context: context, cropType: PeladeirosCropType.square);
    if (cropped != null && mounted) {
      setState(() => _localEmblemPath = cropped);
    }
  }

  Future<void> _submit() async {
    final session = ref.read(authSessionProvider);
    final needsAdminName = session.playerProfile == null &&
        (session.name == null || session.name!.trim().isEmpty);

    if (needsAdminName && _adminNameController.text.trim().length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Introduz o teu nome como administrador da equipa.')),
      );
      return;
    }

    if (_nameController.text.trim().length < 2 ||
        _descController.text.trim().length < 5 ||
        _province == null ||
        _municipality == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text('Preenche o nome, localização e descrição da equipa.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final repo = ref.read(repositoryProvider);
      final team = await repo.createTeam({
        'name': _nameController.text.trim(),
        'province_id': _province!.id,
        'municipality_id': _municipality!.id,
        'description': _descController.text.trim(),
        if (_favoriteFieldController.text.trim().isNotEmpty)
          'favorite_field_custom': _favoriteFieldController.text.trim(),
        if (_availableDays.isNotEmpty) 'available_days': _availableDays.toList(),
        if (needsAdminName) 'admin_name': _adminNameController.text.trim(),
      });
      if (_localEmblemPath != null) {
        await repo.uploadTeamEmblem(team.id, _localEmblemPath!);
      }
      await ref.read(authSessionProvider.notifier).refreshMe();
      if (!mounted) return;
      context.go('/onboarding/success?type=team&teamId=${team.id}');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  void dispose() {
    _adminNameController.dispose();
    _nameController.dispose();
    _descController.dispose();
    _favoriteFieldController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final session = ref.watch(authSessionProvider);
    final needsAdminName = session.playerProfile == null &&
        (session.name == null || session.name!.trim().isEmpty);

    return Scaffold(
      appBar: AppBar(title: const Text('Registo de Equipa')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          children: [
            Center(
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _pickEmblem,
                    child: Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: AppColors.lightSurfaceContainer,
                        borderRadius: BorderRadius.circular(AppRadii.xl),
                        border:
                            Border.all(color: AppColors.brandGreen, width: 2),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: _localEmblemPath != null
                          ? Image.file(File(_localEmblemPath!),
                              fit: BoxFit.cover)
                          : const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.shield_outlined,
                                    color: AppColors.brandGreen, size: 28),
                                SizedBox(height: 4),
                                Text('Emblema',
                                    style: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.brandGreen)),
                              ],
                            ),
                    ),
                  ),
                  TextButton(
                    onPressed: _pickEmblem,
                    child: const Text('Carregar emblema da equipa'),
                  ),
                ],
              ),
            ),
            if (needsAdminName) ...[
              Text('Nome do Administrador', style: textTheme.labelMedium),
              const SizedBox(height: AppSpacing.xs),
              TextField(
                controller: _adminNameController,
                textCapitalization: TextCapitalization.words,
                decoration:
                    const InputDecoration(hintText: 'Ex.: Carlos Manuel'),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
            Text('Nome da equipa', style: textTheme.labelMedium),
            const SizedBox(height: AppSpacing.xs),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(hintText: 'Ex.: Peladeiros FC'),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Província', style: textTheme.labelMedium),
            const SizedBox(height: AppSpacing.xs),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: AppRadii.input,
                side: const BorderSide(color: AppColors.lightOutlineVariant),
              ),
              title: Text(_province?.name ?? 'Seleccionar província'),
              trailing: const Icon(Icons.expand_more),
              onTap: () async {
                final picked =
                    await showPeladeirosBottomSheetPicker<LocationItem>(
                  context: context,
                  title: 'Seleccionar Província',
                  items: _provinces,
                  labelBuilder: (i) => i.name,
                  selectedItem: _province,
                );
                if (picked != null) {
                  setState(() => _province = picked);
                  final muns = await ref
                      .read(repositoryProvider)
                      .getMunicipalities(picked.id);
                  if (mounted) {
                    setState(() {
                      _municipalities = muns;
                      _municipality = muns.isNotEmpty ? muns.first : null;
                    });
                  }
                }
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Município', style: textTheme.labelMedium),
            const SizedBox(height: AppSpacing.xs),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: AppRadii.input,
                side: const BorderSide(color: AppColors.lightOutlineVariant),
              ),
              title: Text(_municipality?.name ?? 'Seleccionar município'),
              trailing: const Icon(Icons.expand_more),
              onTap: () async {
                final picked =
                    await showPeladeirosBottomSheetPicker<LocationItem>(
                  context: context,
                  title: 'Seleccionar Município',
                  items: _municipalities,
                  labelBuilder: (i) => i.name,
                  selectedItem: _municipality,
                );
                if (picked != null) setState(() => _municipality = picked);
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Descrição da equipa', style: textTheme.labelMedium),
            const SizedBox(height: AppSpacing.xs),
            TextField(
              controller: _descController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText:
                    'Equipa de futebol amador. Unidos pela paixão ao futebol e à boa pelada.',
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Campo favorito (opcional)', style: textTheme.labelMedium),
            const SizedBox(height: AppSpacing.xs),
            TextField(
              controller: _favoriteFieldController,
              decoration: const InputDecoration(
                hintText: 'Ex.: Campo do Kilamba',
                prefixIcon: Icon(Icons.stadium_outlined),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Dias disponíveis para jogar', style: textTheme.labelMedium),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: _weekDays.map((d) {
                final selected = _availableDays.contains(d.$1);
                return FilterChip(
                  label: Text(d.$2),
                  selected: selected,
                  selectedColor: AppColors.statusConfirmedContainer,
                  onSelected: (v) {
                    setState(() {
                      if (v) {
                        _availableDays.add(d.$1);
                      } else {
                        _availableDays.remove(d.$1);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.statusConfirmedContainer,
                borderRadius: AppRadii.card,
              ),
              child: Row(
                children: [
                  const Icon(Icons.admin_panel_settings,
                      color: AppColors.brandGreen),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Serás o Administrador desta equipa (Criada por Jogador). Equipas oficiais recebem o selo após verificação da plataforma.',
                      style: textTheme.bodySmall?.copyWith(
                          color: AppColors.onStatusConfirmedContainer),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            PeladeirosButton(
                label: 'Criar Equipa',
                isLoading: _isSubmitting,
                onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
