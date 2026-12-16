import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/shared.dart';

/// Lifetime book milestone thresholds (100, 500, 1000).
abstract final class MilestoneHelper {
  static const List<int> thresholds = [100, 500, 1000];

  static List<int> earnedMilestones(int lifetimeBooks) {
    return thresholds.where((t) => lifetimeBooks >= t).toList();
  }
}

/// Small line-art lotus badges shown on a devotee's profile (no interrupting pop-ups).
class MilestoneLotusBadges extends StatelessWidget {
  const MilestoneLotusBadges({
    super.key,
    required this.lifetimeBooks,
  });

  final int lifetimeBooks;

  @override
  Widget build(BuildContext context) {
    final earned = MilestoneHelper.earnedMilestones(lifetimeBooks);
    if (earned.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: earned.map((milestone) {
        final color = milestone >= 1000
            ? AppColors.gold
            : milestone >= 500
                ? AppColors.roseAccent
                : AppColors.saffronBrown;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.parchmentCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color, width: 1.2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              LotusOrnament(size: 16, color: color),
              const SizedBox(width: 6),
              Text(
                '$milestone',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

