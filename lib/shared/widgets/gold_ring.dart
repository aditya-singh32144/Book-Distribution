import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// Signature thin gold ring motif echoing the circular app logo.
class GoldRingFrame extends StatelessWidget {
  const GoldRingFrame({
    super.key,
    required this.child,
    this.size = 64,
    this.ringWidth = 2.0,
    this.ringColor = AppColors.gold,
  });

  final Widget child;
  final double size;
  final double ringWidth;
  final Color ringColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(ringWidth + 2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.parchmentCard,
        border: Border.all(
          color: ringColor,
          width: ringWidth,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.warmShadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipOval(child: child),
    );
  }
}

/// Top-3 leaderboard or profile avatar wrapped in a thin gold ring.
class GoldRingAvatar extends StatelessWidget {
  const GoldRingAvatar({
    super.key,
    required this.initials,
    this.imageProvider,
    this.size = 56,
    this.showGoldRing = true,
  });

  final String initials;
  final ImageProvider? imageProvider;
  final double size;
  final bool showGoldRing;

  @override
  Widget build(BuildContext context) {
    final content = imageProvider != null
        ? Image(image: imageProvider!, fit: BoxFit.cover)
        : Container(
            color: AppColors.blush,
            alignment: Alignment.center,
            child: Text(
              initials,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.saffronBrown,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          );

    if (!showGoldRing) {
      return SizedBox(
        width: size,
        height: size,
        child: ClipOval(child: content),
      );
    }

    return GoldRingFrame(
      size: size,
      ringWidth: 2.0,
      child: content,
    );
  }
}

/// Thin gold progress ring used for daily/marathon targets.
class GoldRingProgress extends StatelessWidget {
  const GoldRingProgress({
    super.key,
    required this.progress,
    required this.center,
    this.size = 84,
    this.strokeWidth = 3.0,
  });

  /// Value from 0.0 to 1.0.
  final double progress;
  final Widget center;
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _GoldProgressPainter(
          progress: progress.clamp(0.0, 1.0),
          strokeWidth: strokeWidth,
        ),
        child: Center(child: center),
      ),
    );
  }
}

class _GoldProgressPainter extends CustomPainter {
  const _GoldProgressPainter({
    required this.progress,
    required this.strokeWidth,
  });

  final double progress;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = AppColors.brassBorder.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final progressPaint = Paint()
      ..color = AppColors.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _GoldProgressPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.strokeWidth != strokeWidth;
}

