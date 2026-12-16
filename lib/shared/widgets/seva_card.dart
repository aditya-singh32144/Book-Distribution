import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

/// Rounded parchment card (`#FFFAF2`) with a 1.2px brass border and soft warm shadow.
class SevaCard extends StatelessWidget {
  const SevaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.margin = EdgeInsets.zero,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(AppDesign.cardRadius);
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: AppColors.parchmentCard,
        borderRadius: borderRadius,
        border: Border.all(
          color: AppColors.brassBorder,
          width: AppDesign.borderWidth,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.warmShadow,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          splashColor: AppColors.warmHighlight,
          highlightColor: AppColors.warmHighlight,
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}

