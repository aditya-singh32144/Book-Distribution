import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../data/announcement_repository.dart';

class InboxBellButton extends ConsumerWidget {
  const InboxBellButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final unreadCount = ref.watch(unreadAnnouncementsCountProvider);

    return IconButton(
      tooltip: l10n.inboxTitle,
      onPressed: () => context.push(AppRoutes.inbox),
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          const Icon(Icons.notifications_outlined),
          if (unreadCount > 0)
            Positioned(
              right: -1,
              top: -1,
              child: Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: AppColors.roseAccent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.creamBackground,
                    width: 1.2,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

