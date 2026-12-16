import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// Cream background (`#FFF3E3`) with a subtle, low-opacity paper-grain texture.
class PaperBackground extends StatelessWidget {
  const PaperBackground({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.creamBackground,
      child: Stack(
        children: [
          const Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _PaperGrainPainter(),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _PaperGrainPainter extends CustomPainter {
  const _PaperGrainPainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final random = math.Random(108);
    final warmSpeck = Paint()
      ..color = AppColors.secondaryText.withValues(alpha: 0.032)
      ..style = PaintingStyle.fill;
    final lightFiber = Paint()
      ..color = AppColors.brassBorder.withValues(alpha: 0.025)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;

    final speckCount = ((size.width * size.height) / 1400).clamp(120, 480).toInt();
    for (var i = 0; i < speckCount; i++) {
      final dx = random.nextDouble() * size.width;
      final dy = random.nextDouble() * size.height;
      final radius = 0.5 + random.nextDouble() * 0.9;
      canvas.drawCircle(Offset(dx, dy), radius, warmSpeck);
    }

    final fiberCount = (speckCount ~/ 6).clamp(20, 80);
    for (var i = 0; i < fiberCount; i++) {
      final dx = random.nextDouble() * size.width;
      final dy = random.nextDouble() * size.height;
      final length = 6 + random.nextDouble() * 14;
      final angle = random.nextDouble() * math.pi;
      canvas.drawLine(
        Offset(dx, dy),
        Offset(dx + math.cos(angle) * length, dy + math.sin(angle) * length),
        lightFiber,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PaperGrainPainter oldDelegate) => false;
}

