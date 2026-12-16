import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/shared.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.autoNavigate = true,
  });

  /// Allows widget tests to disable the automatic navigation timer if needed.
  final bool autoNavigate;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _logoController;
  late final AnimationController _ringController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _ringSweep;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _logoController = AnimationController(
      vsync: this,
      duration: AppDesign.gentleMotion,
    );
    final logoCurve = CurvedAnimation(
      parent: _logoController,
      curve: AppDesign.gentleCurve,
    );
    _fadeAnimation = logoCurve;
    _scaleAnimation = Tween<double>(begin: 0.92, end: 1.0).animate(logoCurve);

    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _ringSweep = CurvedAnimation(
      parent: _ringController,
      curve: Curves.easeInOutCubic,
    );

    _logoController.forward();
    _ringController.forward();

    if (widget.autoNavigate) {
      _navigationTimer = Timer(const Duration(milliseconds: 1400), () {
        if (mounted) {
          context.go(AppRoutes.login);
        }
      });
    }
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _logoController.dispose();
    _ringController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: PaperBackground(
        child: SafeArea(
          child: Column(
            children: [
              FadeTransition(
                opacity: _fadeAnimation,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: PartnerLogosHeader(logoSize: 52),
                ),
              ),
              Expanded(
                child: Center(
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: ScaleTransition(
                      scale: _scaleAnimation,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 164,
                              height: 164,
                              child: AnimatedBuilder(
                                animation: _ringSweep,
                                builder: (context, child) {
                                  return CustomPaint(
                                    painter: _DrawingGoldRingPainter(
                                      progress: _ringSweep.value,
                                    ),
                                    child: Center(child: child),
                                  );
                                },
                                child: const AppLogo(size: 148),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              l10n.appTitle,
                              textAlign: TextAlign.center,
                              style: textTheme.displaySmall,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.splashTagline,
                              textAlign: TextAlign.center,
                              style: textTheme.bodyLarge?.copyWith(
                                color: AppColors.secondaryText,
                              ),
                            ),
                            const SizedBox(height: 20),
                            const LotusOrnament(
                              size: 26,
                              color: AppColors.brassBorder,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawingGoldRingPainter extends CustomPainter {
  const _DrawingGoldRingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 2.6;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final paint = Paint()
      ..color = AppColors.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _DrawingGoldRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
