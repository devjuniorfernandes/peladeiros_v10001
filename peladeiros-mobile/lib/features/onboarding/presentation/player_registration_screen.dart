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

class PlayerRegistrationScreen extends ConsumerStatefulWidget {
  const PlayerRegistrationScreen({super.key});

  @override
  ConsumerState<PlayerRegistrationScreen> createState() =>
      _PlayerRegistrationScreenState();
}

class _PlayerRegistrationScreenState
    extends ConsumerState<PlayerRegistrationScreen> {
  final _nameController = TextEditingController();
  final _bioController = TextEditingController();
  List<LocationItem> _provinces = const [];
  List<LocationItem> _municipalities = const [];
  LocationItem? _province;
  LocationItem? _municipality;
  String _position = 'midfielder';
  String? _localPhotoPath;
  bool _isSubmitting = false;

  static const _positions = [
    ('goalkeeper', 'Guarda-redes'),
    ('defender', 'Defesa'),
    ('midfielder', 'Médio'),
    ('forward', 'Avançado'),
  ];

  @override
  void initState() {
    super.initState();
    _loadProvinces();
  }

  Future<void> _loadProvinces() async {
    try {
      final list = await ref.read(repositoryProvider).getProvinces();
      if (!mounted || list.isEmpty) return;
      final defaultProv =
          list.firstWhere((p) => p.code == 'LUA', orElse: () => list.first);
      setState(() {
        _provinces = list;
        _province = defaultProv;
      });
      await _loadMunicipalities(defaultProv.id);
    } catch (_) {}
  }

  Future<void> _loadMunicipalities(int provinceId) async {
    try {
      final list =
          await ref.read(repositoryProvider).getMunicipalities(provinceId);
      if (!mounted) return;
      setState(() {
        _municipalities = list;
        _municipality = list.isNotEmpty ? list.first : null;
      });
    } catch (_) {}
  }

  Future<void> _pickPhoto() async {
    final cropped = await ref
        .read(imageUploadServiceProvider)
        .showSourcePickerAndCrop(
            context: context, cropType: PeladeirosCropType.square);
    if (cropped != null && mounted) {
      setState(() => _localPhotoPath = cropped);
    }
  }

  Future<void> _submit() async {
    if (_nameController.text.trim().length < 2 ||
        _province == null ||
        _municipality == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Preenche o nome completo, província e município.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final repo = ref.read(repositoryProvider);
      await repo.createPlayerProfile({
        'full_name': _nameController.text.trim(),
        'province_id': _province!.id,
        'municipality_id': _municipality!.id,
        'position': _position,
        if (_bioController.text.trim().isNotEmpty)
          'bio': _bioController.text.trim(),
      });
      if (_localPhotoPath != null) {
        await repo.uploadPlayerPhoto(_localPhotoPath!);
      }
      await ref.read(authSessionProvider.notifier).refreshMe();
      if (!mounted) return;
      context.go('/onboarding/success?type=player');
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
    _nameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Registo de Jogador'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.lg),
            child: Center(
              child: Text('2/2',
                  style: textTheme.labelSmall
                      ?.copyWith(color: AppColors.brandGreen)),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          children: [
            Center(
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _pickPhoto,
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
                      child: _localPhotoPath != null
                          ? Image.file(File(_localPhotoPath!),
                              fit: BoxFit.cover)
                          : const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_a_photo,
                                    color: AppColors.brandGreen, size: 28),
                                SizedBox(height: 4),
                                Text('Foto',
                                    style: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.brandGreen)),
                              ],
                            ),
                    ),
                  ),
                  TextButton(
                    onPressed: _pickPhoto,
                    child: const Text('Carregar e recortar foto'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text('Nome completo', style: textTheme.labelMedium),
            const SizedBox(height: AppSpacing.xs),
            TextField(
              controller: _nameController,
              decoration:
                  const InputDecoration(hintText: 'Ex.: Júnior Fernandes'),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Província', style: textTheme.labelMedium),
            const SizedBox(height: AppSpacing.xs),
            _PickerTile(
              label: _province?.name ?? 'Seleccionar província',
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
                  await _loadMunicipalities(picked.id);
                }
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Município', style: textTheme.labelMedium),
            const SizedBox(height: AppSpacing.xs),
            _PickerTile(
              label: _municipality?.name ?? 'Seleccionar município',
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
            Text('Biografia curta (opcional)', style: textTheme.labelMedium),
            const SizedBox(height: AppSpacing.xs),
            TextField(
              controller: _bioController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Apaixonado por futebol e por peladas...',
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            PeladeirosButton(
                label: 'Criar Perfil',
                isLoading: _isSubmitting,
                onPressed: _submit),
          ],
        ),
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.input,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        decoration: BoxDecoration(
          borderRadius: AppRadii.input,
          border: Border.all(color: AppColors.lightOutlineVariant),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: AppColors.lightOnSurface)),
            const Icon(Icons.expand_more,
                color: AppColors.lightOnSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
