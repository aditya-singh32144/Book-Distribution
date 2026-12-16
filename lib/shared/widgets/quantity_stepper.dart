import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

/// Phone-friendly large +/- stepper with 48px+ touch targets.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 9999,
    this.allowNegative = false,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;
  final bool allowNegative;

  @override
  Widget build(BuildContext context) {
    final effectiveMin = allowNegative ? -9999 : min;
    final canDecrement = value > effectiveMin;
    final canIncrement = value < max;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StepperButton(
          icon: Icons.remove_rounded,
          semanticLabel: 'Decrease',
          onPressed: canDecrement ? () => onChanged(value - 1) : null,
        ),
        Container(
          constraints: const BoxConstraints(minWidth: 52),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.center,
          child: Text(
            '$value',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        _StepperButton(
          icon: Icons.add_rounded,
          semanticLabel: 'Increase',
          onPressed: canIncrement ? () => onChanged(value + 1) : null,
        ),
      ],
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      child: Material(
      color: enabled
          ? AppColors.parchmentCard
          : AppColors.creamBackground.withValues(alpha: 0.6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDesign.buttonRadius),
        side: BorderSide(
          color: enabled
              ? AppColors.brassBorder
              : AppColors.brassBorder.withValues(alpha: 0.4),
          width: AppDesign.borderWidth,
        ),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppDesign.buttonRadius),
        splashColor: AppColors.warmHighlight,
        child: SizedBox(
          width: AppDesign.minTouchTarget,
          height: AppDesign.minTouchTarget,
          child: Icon(
            icon,
            color: enabled ? AppColors.saffronBrown : AppColors.secondaryText,
          ),
        ),
      ),
    ),
    );
  }
}

