import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// Small line-art lotus ornament for headers, dividers, and empty states.
class LotusOrnament extends StatelessWidget {
  const LotusOrnament({
    super.key,
    this.size = 24,
    this.color = AppColors.saffronBrown,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _LotusPainter(color),
    );
  }
}

class _LotusPainter extends CustomPainter {
  const _LotusPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    // Center petal
    final centerPetal = Path()
      ..moveTo(cx, h * 0.78)
      ..quadraticBezierTo(cx - w * 0.16, h * 0.45, cx, h * 0.16)
      ..quadraticBezierTo(cx + w * 0.16, h * 0.45, cx, h * 0.78);
    canvas.drawPath(centerPetal, paint);

    // Left inner petal
    final leftPetal = Path()
      ..moveTo(cx, h * 0.78)
      ..quadraticBezierTo(w * 0.16, h * 0.56, w * 0.22, h * 0.28)
      ..quadraticBezierTo(w * 0.40, h * 0.42, cx, h * 0.78);
    canvas.drawPath(leftPetal, paint);

    // Right inner petal
    final rightPetal = Path()
      ..moveTo(cx, h * 0.78)
      ..quadraticBezierTo(w * 0.84, h * 0.56, w * 0.78, h * 0.28)
      ..quadraticBezierTo(w * 0.60, h * 0.42, cx, h * 0.78);
    canvas.drawPath(rightPetal, paint);

    // Outer base petals
    final leftOuter = Path()
      ..moveTo(cx, h * 0.78)
      ..quadraticBezierTo(w * 0.08, h * 0.72, w * 0.12, h * 0.50)
      ..quadraticBezierTo(w * 0.28, h * 0.58, cx, h * 0.78);
    canvas.drawPath(leftOuter, paint);

    final rightOuter = Path()
      ..moveTo(cx, h * 0.78)
      ..quadraticBezierTo(w * 0.92, h * 0.72, w * 0.88, h * 0.50)
      ..quadraticBezierTo(w * 0.72, h * 0.58, cx, h * 0.78);
    canvas.drawPath(rightOuter, paint);

    // Base stem arc
    final baseLine = Path()
      ..moveTo(w * 0.24, h * 0.86)
      ..quadraticBezierTo(cx, h * 0.80, w * 0.76, h * 0.86);
    canvas.drawPath(baseLine, paint);
  }

  @override
  bool shouldRepaint(covariant _LotusPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Small line-art tulsi-leaf ornament for headers and empty states.
class TulsiLeafOrnament extends StatelessWidget {
  const TulsiLeafOrnament({
    super.key,
    this.size = 22,
    this.color = AppColors.tulsiGreen,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _TulsiLeafPainter(color),
    );
  }
}

class _TulsiLeafPainter extends CustomPainter {
  const _TulsiLeafPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    // Leaf outline
    final leaf = Path()
      ..moveTo(cx, h * 0.82)
      ..quadraticBezierTo(w * 0.18, h * 0.56, cx, h * 0.14)
      ..quadraticBezierTo(w * 0.82, h * 0.56, cx, h * 0.82);
    canvas.drawPath(leaf, paint);

    // Central vein and stem
    canvas.drawLine(Offset(cx, h * 0.90), Offset(cx, h * 0.22), paint);
    // Side veins
    canvas.drawLine(Offset(cx, h * 0.60), Offset(w * 0.34, h * 0.48), paint);
    canvas.drawLine(Offset(cx, h * 0.60), Offset(w * 0.66, h * 0.48), paint);
    canvas.drawLine(Offset(cx, h * 0.44), Offset(w * 0.38, h * 0.34), paint);
    canvas.drawLine(Offset(cx, h * 0.44), Offset(w * 0.62, h * 0.34), paint);
  }

  @override
  bool shouldRepaint(covariant _TulsiLeafPainter oldDelegate) =>
      oldDelegate.color != color;
}

