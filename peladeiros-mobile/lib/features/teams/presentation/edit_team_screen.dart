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
import '../../../shared/widgets/team_shield.dart';

class EditTeamScreen extends ConsumerStatefulWidget {
  const EditTeamScreen({super.key, required this.teamId});

  final int teamId;

  @override
  ConsumerState<EditTeamScreen> createState() => _EditTeamScreenState();
}

class _EditTeamScreenState extends ConsumerState<EditTeamScreen> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _customFieldController = TextEditingController();

  List<LocationItem> _provinces = const [];
  List<LocationItem> _municipalities = const [];
  List<FieldModel> _fields = const [];

  LocationItem? _province;
  LocationItem? _municipality;
  FieldModel? _favoriteField;
  final Set<String> _availableDays = {};
  bool _isAcceptingPlayers = true;

  String? _currentEmblemUrl;
  String? _currentCoverUrl;
  String? _localEmblemPath;
  String? _localCoverPath;
  bool _isLoading = true;
  bool _isSaving = false;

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
    _load();
  }

  Future<void> _load() async {
    try {
      final repo = ref.read(repositoryProvider);
      final team = await repo.getTeam(widget.teamId);
      final provinces = await repo.getProvinces();
      final fields = await repo.getFields(provinceId: team.province?.id);
      final muns = team.province != null
          ? await repo.getMunicipalities(team.province!.id)
          : <LocationItem>[];

      if (!mounted) return;
      setState(() {
        _nameController.text = team.name;
        _descController.text = team.description;
        _customFieldController.text = team.favoriteField ?? '';
        _province = team.province;
        _municipality = team.municipality;
        _provinces = provinces;
        _municipalities = muns;
        _fields = fields;
        _availableDays
          ..clear()
          ..addAll(team.availableDays);
        _currentEmblemUrl = team.emblemUrl;
        _currentCoverUrl = team.coverUrl;
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pickEmblem() async {
    final path = await ref
        .read(imageUploadServiceProvider)
        .showSourcePickerAndCrop(
            context: context, cropType: PeladeirosCropType.square);
    if (path != null && mounted) setState(() => _localEmblemPath = path);
  }

  Future<void> _pickCover() async {
    final path = await ref
        .read(imageUploadServiceProvider)
        .showSourcePickerAndCrop(
            context: context, cropType: PeladeirosCropType.cover);
    if (path != null && mounted) setState(() => _localCoverPath = path);
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    try {
      final repo = ref.read(repositoryProvider);
      await repo.updateTeam(widget.teamId, {
        'name': _nameController.text.trim(),
        'description': _descController.text.trim(),
        if (_province != null) 'province_id': _province!.id,
        if (_municipality != null) 'municipality_id': _municipality!.id,
        if (_favoriteField != null) 'favorite_field_id': _favoriteField!.id,
        if (_favoriteField == null &&
            _customFieldController.text.trim().isNotEmpty)
          'favorite_field_custom': _customFieldController.text.trim(),
        'available_days': _availableDays.toList(),
        'is_accepting_players': _isAcceptingPlayers,
      });

      if (_localEmblemPath != null) {
        await repo.uploadTeamEmblem(widget.teamId, _localEmblemPath!);
      }
      if (_localCoverPath != null) {
        await repo.uploadTeamCover(widget.teamId, _localCoverPath!);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Equipa actualizada com sucesso!')),
      );
      context.pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _customFieldController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Editar Equipa')),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.brandGreen))
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.pageMargin),
              children: [
                // Cover picker
                GestureDetector(
                  onTap: _pickCover,
                  child: Container(
                    height: 120,
                    decoration: BoxDecoration(
                      color: AppColors.statusConfirmedContainer,
                      borderRadius: AppRadii.card,
                      image: _localCoverPath != null
                          ? DecorationImage(
                              image: FileImage(File(_localCoverPath!)),
                              fit: BoxFit.cover,
                            )
                          : (_currentCoverUrl != null
                              ? DecorationImage(
                                  image: NetworkImage(_currentCoverUrl!),
                                  fit: BoxFit.cover,
                                )
                              : null),
                    ),
                    alignment: Alignment.center,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: AppRadii.pill,
                      ),
                      child: const Text(
                        'Alterar Capa (16:9)',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Center(
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: _pickEmblem,
                        child: _localEmblemPath != null
                            ? ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(AppRadii.lg),
                                child: Image.file(
                                  File(_localEmblemPath!),
                                  width: 84,
                                  height: 84,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : TeamShield(
                                emblemUrl: _currentEmblemUrl, size: 84),
                      ),
                      TextButton.icon(
                        onPressed: _pickEmblem,
                        icon: const Icon(Icons.shield_outlined,
                            color: AppColors.brandGreen),
                        label: const Text('Alterar e recortar emblema'),
                      ),
                    ],
                  ),
                ),
                Text('Nome da equipa', style: textTheme.labelMedium),
                const SizedBox(height: AppSpacing.xs),
                TextField(controller: _nameController),
                const SizedBox(height: AppSpacing.md),
                Text('Descrição', style: textTheme.labelMedium),
                const SizedBox(height: AppSpacing.xs),
                TextField(controller: _descController, maxLines: 3),
                const SizedBox(height: AppSpacing.md),
                Text('Província', style: textTheme.labelMedium),
                const SizedBox(height: AppSpacing.xs),
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: AppRadii.input,
                    side:
                        const BorderSide(color: AppColors.lightOutlineVariant),
                  ),
                  title: Text(_province?.name ?? 'Seleccionar'),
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
                const SizedBox(height: AppSpacing.md),
                Text('Município', style: textTheme.labelMedium),
                const SizedBox(height: AppSpacing.xs),
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: AppRadii.input,
                    side:
                        const BorderSide(color: AppColors.lightOutlineVariant),
                  ),
                  title: Text(_municipality?.name ?? 'Seleccionar'),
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
                const SizedBox(height: AppSpacing.md),
                Text('Campo Favorito', style: textTheme.labelMedium),
                const SizedBox(height: AppSpacing.xs),
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: AppRadii.input,
                    side:
                        const BorderSide(color: AppColors.lightOutlineVariant),
                  ),
                  title: Text(
                    _favoriteField?.name ??
                        (_customFieldController.text.isNotEmpty
                            ? _customFieldController.text
                            : 'Seleccionar Campo Favorito'),
                  ),
                  trailing: const Icon(Icons.expand_more),
                  onTap: () async {
                    final picked =
                        await showPeladeirosBottomSheetPicker<FieldModel>(
                      context: context,
                      title: 'Seleccionar Campo',
                      items: _fields,
                      labelBuilder: (f) => f.name,
                      selectedItem: _favoriteField,
                    );
                    if (picked != null) {
                      setState(() {
                        _favoriteField = picked;
                        _customFieldController.text = picked.name;
                      });
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                Text('Dias Disponíveis para Jogar',
                    style: textTheme.labelMedium),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: _weekDays.map((day) {
                    final active = _availableDays.contains(day.$1);
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              if (active) {
                                _availableDays.remove(day.$1);
                              } else {
                                _availableDays.add(day.$1);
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
                              borderRadius: BorderRadius.circular(AppRadii.sm),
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
                const SizedBox(height: AppSpacing.md),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: AppColors.brandGreen,
                  title: const Text('Aceitar novos jogadores'),
                  subtitle:
                      const Text('Exibe a equipa em Descobrir → Oportunidades'),
                  value: _isAcceptingPlayers,
                  onChanged: (v) => setState(() => _isAcceptingPlayers = v),
                ),
                const SizedBox(height: AppSpacing.xl),
                PeladeirosButton(
                    label: 'Guardar Equipa',
                    isLoading: _isSaving,
                    onPressed: _save),
              ],
            ),
    );
  }
}
