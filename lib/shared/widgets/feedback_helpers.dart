import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// Shows gentle feedback with a soft tulsi-green checkmark and optional Undo.
void showSuccessFeedback(
  BuildContext context,
  String message, {
  String? undoLabel,
  VoidCallback? onUndo,
  Duration duration = const Duration(seconds: 3),
}) {
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      duration: duration,
      content: Row(
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: AppColors.tulsiGreen,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
        ],
      ),
      action: (undoLabel != null && onUndo != null)
          ? SnackBarAction(
              label: undoLabel,
              textColor: AppColors.gold,
              onPressed: onUndo,
            )
          : null,
    ),
  );
}

