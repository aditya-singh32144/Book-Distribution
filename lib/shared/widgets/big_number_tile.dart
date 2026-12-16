import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import 'seva_card.dart';

/// Displays a large book/point count with a readable label.
class BigNumberTile extends StatelessWidget {
  const BigNumberTile({
    super.key,
    required this.count,
    required this.label,
    this.accentColor = AppColors.saffronBrown,
    this.onTap,
  });

  final String count;
  final String label;
  final Color accentColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SevaCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            count,
            style: textTheme.displaySmall?.copyWith(
              color: accentColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}

