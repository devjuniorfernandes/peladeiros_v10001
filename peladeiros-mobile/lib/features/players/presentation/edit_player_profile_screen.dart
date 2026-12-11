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

class EditPlayerProfileScreen extends ConsumerStatefulWidget {
  const EditPlayerProfileScreen({super.key});

  @override
  ConsumerState<EditPlayerProfileScreen> createState() =>
      _EditPlayerProfileScreenState();
}

class _EditPlayerProfileScreenState
    extends ConsumerState<EditPlayerProfileScreen> {
  final _nameController = TextEditingController();
  final _bioController = TextEditingController();
  List<LocationItem> _provinces = const [];
  List<LocationItem> _municipalities = const [];
  LocationItem? _province;
  LocationItem? _municipality;
  String _position = 'midfielder';
  String? _currentPhotoUrl;
  String? _localPhotoPath;
  bool _isSaving = false;

  static const _positions = [
    ('goalkeeper', 'Guarda-redes'),
    ('defender', 'Defesa'),
    ('midfielder', 'Médio'),
    ('forward', 'Avançado'),
  ];

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    final profile = ref.read(authSessionProvider).playerProfile;
    if (profile != null) {
      _nameController.text = profile.fullName;
      _bioController.text = profile.bio ?? '';
      _position = profile.position;
      _province = profile.province;
      _municipality = profile.municipality;
      _currentPhotoUrl = profile.photoUrl;
    }

    try {
      final repo = ref.read(repositoryProvider);
      final provinces = await repo.getProvinces();
      if (!mounted) return;
      setState(() => _provinces = provinces);
      final provId =
          _province?.id ?? (provinces.isNotEmpty ? provinces.first.id : null);
      if (provId != null) {
        final muns = await repo.getMunicipalities(provId);
        if (mounted) setState(() => _municipalities = muns);
      }
    } catch (_) {}
  }

  Future<void> _pickPhoto() async {
    final croppedPath = await ref
        .read(imageUploadServiceProvider)
        .showSourcePickerAndCrop(
            context: context, cropType: PeladeirosCropType.square);
    if (croppedPath != null && mounted) {
      setState(() => _localPhotoPath = croppedPath);
    }
  }

  Future<void> _save() async {
    if (_nameController.text.trim().length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Introduz o teu nome completo.')),
      );
      return;
    }
    if (_province == null || _municipality == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Selecciona a tua Província e Localidade.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final repo = ref.read(repositoryProvider);
      await repo.updatePlayerProfile({
        'full_name': _nameController.text.trim(),
        if (_province != null) 'province_id': _province!.id,
        if (_municipality != null) 'municipality_id': _municipality!.id,
        'position': _position,
        'bio': _bioController.text.trim(),
      });

      if (_localPhotoPath != null) {
        await repo.uploadPlayerPhoto(_localPhotoPath!);
      }

      await ref.read(authSessionProvider.notifier).refreshMe();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perfil actualizado com sucesso!')),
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
    _bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Editar Perfil')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          children: [
            Center(
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _pickPhoto,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadii.xl),
                      child: _localPhotoPath != null
                          ? Image.file(
                              File(_localPhotoPath!),
                              width: 96,
                              height: 96,
                              fit: BoxFit.cover,
                            )
                          : PlayerAvatar(
                              photoUrl: _currentPhotoUrl,
                              name: _nameController.text,
                              size: 96,
                            ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _pickPhoto,
                    icon: const Icon(Icons.photo_camera_outlined,
                        color: AppColors.brandGreen),
                    label: const Text('Alterar e recortar foto'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Nome completo', style: textTheme.labelMedium),
            const SizedBox(height: AppSpacing.xs),
            TextField(controller: _nameController),
            const SizedBox(height: AppSpacing.lg),
            Text('Província *', style: textTheme.labelMedium),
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
            Text('Localidade *', style: textTheme.labelMedium),
            const SizedBox(height: AppSpacing.xs),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: AppRadii.input,
                side: const BorderSide(color: AppColors.lightOutlineVariant),
              ),
              title: Text(_municipality?.name ?? 'Seleccionar localidade'),
              trailing: const Icon(Icons.expand_more),
              onTap: () async {
                final picked =
                    await showPeladeirosBottomSheetPicker<LocationItem>(
                  context: context,
                  title: 'Seleccionar Localidade',
                  items: _municipalities,
                  labelBuilder: (i) => i.name,
                  selectedItem: _municipality,
                );
                if (picked != null) setState(() => _municipality = picked);
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Posição principal', style: textTheme.labelMedium),
            const SizedBox(height: AppSpacing.sm),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppSpacing.sm,
              crossAxisSpacing: AppSpacing.sm,
              childAspectRatio: 3.1,
              children: _positions.map((pos) {
                final selected = _position == pos.$1;
                return InkWell(
                  onTap: () => setState(() => _position = pos.$1),
                  borderRadius: AppRadii.input,
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.statusConfirmedContainer
                          : AppColors.lightSurfaceContainer,
                      borderRadius: AppRadii.input,
                      border: Border.all(
                        color: selected
                            ? AppColors.brandGreen
                            : Colors.transparent,
                      ),
                    ),
                    child: Text(
                      pos.$2,
                      style: textTheme.labelMedium?.copyWith(
                        color: selected
                            ? AppColors.onStatusConfirmedContainer
                            : AppColors.lightOnSurface,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Biografia curta', style: textTheme.labelMedium),
            const SizedBox(height: AppSpacing.xs),
            TextField(controller: _bioController, maxLines: 3),
            const SizedBox(height: AppSpacing.xl),
            PeladeirosButton(
                label: 'Guardar Alterações',
                isLoading: _isSaving,
                onPressed: _save),
          ],
        ),
      ),
    );
  }
}
