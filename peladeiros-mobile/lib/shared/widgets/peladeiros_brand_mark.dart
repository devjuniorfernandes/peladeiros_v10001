import 'package:material_ui/material_ui.dart';

class PeladeirosBrandMark extends StatelessWidget {
  const PeladeirosBrandMark({
    super.key,
    this.size = 36,
    this.useAppIcon = true,
  });

  final double size;
  final bool useAppIcon;

  @override
  Widget build(BuildContext context) {
    final assetPath =
        useAppIcon ? 'assets/icons/icon_app.png' : 'assets/icons/icon.png';

    if (useAppIcon) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.25),
        child: Image.asset(
          assetPath,
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    }

    return Image.asset(
      assetPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}
