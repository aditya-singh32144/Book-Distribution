import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import 'ornaments.dart';

enum DividerOrnament { none, lotus, tulsi }

/// Thin hand-drawn style divider with an optional lotus or tulsi-leaf ornament.
class HandDrawnDivider extends StatelessWidget {
  const HandDrawnDivider({
    super.key,
    this.ornament = DividerOrnament.lotus,
    this.verticalPadding = 12,
  });

  final DividerOrnament ornament;
  final double verticalPadding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: verticalPadding),
      child: Row(
        children: [
          const Expanded(
            child: CustomPaint(
              size: Size(double.infinity, 4),
              painter: _HandDrawnLinePainter(),
            ),
          ),
          if (ornament != DividerOrnament.none) ...[
            const SizedBox(width: 10),
            if (ornament == DividerOrnament.lotus)
              const LotusOrnament(size: 20, color: AppColors.brassBorder)
            else
              const TulsiLeafOrnament(size: 20, color: AppColors.tulsiGreen),
            const SizedBox(width: 10),
            const Expanded(
              child: CustomPaint(
                size: Size(double.infinity, 4),
                painter: _HandDrawnLinePainter(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HandDrawnLinePainter extends CustomPainter {
  const _HandDrawnLinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.brassBorder.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;

    final midY = size.height / 2;
    final path = Path()
      ..moveTo(0, midY)
      ..quadraticBezierTo(size.width * 0.25, midY - 0.8, size.width * 0.5, midY)
      ..quadraticBezierTo(size.width * 0.75, midY + 0.8, size.width, midY);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _HandDrawnLinePainter oldDelegate) => false;
}

