import 'package:material_ui/material_ui.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import '../theme/app_colors.dart';

enum PeladeirosCropType { square, cover }

class ImageUploadService {
  ImageUploadService({ImagePicker? picker, ImageCropper? cropper})
      : _picker = picker ?? ImagePicker(),
        _cropper = cropper ?? ImageCropper();

  final ImagePicker _picker;
  final ImageCropper _cropper;

  Future<String?> pickAndCropImage({
    required BuildContext context,
    required ImageSource source,
    PeladeirosCropType cropType = PeladeirosCropType.square,
  }) async {
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: cropType == PeladeirosCropType.cover ? 1600 : 1024,
      maxHeight: cropType == PeladeirosCropType.cover ? 900 : 1024,
      imageQuality: 85,
    );
    if (picked == null) return null;

    final ratio = cropType == PeladeirosCropType.cover
        ? const CropAspectRatio(ratioX: 16, ratioY: 9)
        : const CropAspectRatio(ratioX: 1, ratioY: 1);

    final cropped = await _cropper.cropImage(
      sourcePath: picked.path,
      aspectRatio: ratio,
      compressQuality: 85,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: cropType == PeladeirosCropType.cover
              ? 'Recortar Capa'
              : 'Recortar Imagem',
          toolbarColor: AppColors.brandGreen,
          statusBarLight: false,
          navBarLight: false,
          toolbarWidgetColor: Colors.white,
          activeControlsWidgetColor: AppColors.brandGreen,
          lockAspectRatio: true,
        ),
        IOSUiSettings(
          title: cropType == PeladeirosCropType.cover
              ? 'Recortar Capa'
              : 'Recortar Imagem',
          aspectRatioLockEnabled: true,
        ),
      ],
    );

    return cropped?.path;
  }

  Future<String?> showSourcePickerAndCrop({
    required BuildContext context,
    PeladeirosCropType cropType = PeladeirosCropType.square,
  }) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined,
                  color: AppColors.brandGreen),
              title: const Text('Escolher da Galeria'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined,
                  color: AppColors.brandGreen),
              title: const Text('Tirar Fotografia'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
          ],
        ),
      ),
    );

    if (source == null || !context.mounted) return null;
    return pickAndCropImage(
        context: context, source: source, cropType: cropType);
  }
}
