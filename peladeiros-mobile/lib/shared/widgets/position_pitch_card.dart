import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

class PositionPitchCard extends StatelessWidget {
  const PositionPitchCard({
    super.key,
    required this.positionCode,
    required this.positionLabel,
  });

  final String positionCode;
  final String positionLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.statusConfirmedContainer,
        borderRadius: AppRadii.card,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Posição', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: AppSpacing.xs),
              Text(
                positionLabel,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: AppColors.onStatusConfirmedContainer),
              ),
            ],
          ),
          SizedBox(
            width: 140,
            height: 84,
            child: CustomPaint(painter: _PitchPainter(positionCode)),
          ),
        ],
      ),
    );
  }
}

class _PitchPainter extends CustomPainter {
  const _PitchPainter(this.positionCode);

  final String positionCode;

  @override
  void paint(Canvas canvas, Size size) {
    final pitchPaint = Paint()..color = const Color(0xFFC7EFCF);
    final linePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(2, 4, size.width - 4, size.height - 8),
      const Radius.circular(8),
    );
    canvas.drawRRect(rect, pitchPaint);
    canvas.drawRRect(rect, linePaint);

    // Halfway line & center circle
    canvas.drawLine(Offset(size.width / 2, 4), Offset(size.width / 2, size.height - 4), linePaint);
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), 14, linePaint);

    // Penalty boxes
    canvas.drawRect(Rect.fromLTWH(2, size.height * 0.28, 18, size.height * 0.44), linePaint);
    canvas.drawRect(Rect.fromLTWH(size.width - 20, size.height * 0.28, 18, size.height * 0.44), linePaint);

    // Player marker position
    final xFactor = switch (positionCode) {
      'goalkeeper' => 0.14,
      'defender' => 0.32,
      'midfielder' => 0.50,
      'forward' => 0.78,
      _ => 0.50,
    };

    final marker = Offset(size.width * xFactor, size.height / 2);
    canvas.drawCircle(marker, 10, Paint()..color = AppColors.brandGreen);
    canvas.drawCircle(marker, 10, linePaint..strokeWidth = 2.5);
    canvas.drawCircle(marker, 3.5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _PitchPainter oldDelegate) =>
      oldDelegate.positionCode != positionCode;
}
