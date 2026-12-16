import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import 'ornaments.dart';

/// Section header with a small line-art lotus ornament.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const LotusOrnament(size: 22, color: AppColors.saffronBrown),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: textTheme.titleLarge),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: textTheme.bodySmall,
                ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}
