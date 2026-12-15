import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';

/// Reusable confirmation dialog for destructive actions such as deletions.
Future<bool> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Delete',
  String cancelLabel = 'Cancel',
  bool isDestructive = true,
}) async {
  final palette = context.palette;

  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: palette.surface,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.xlAll),
      title: Text(
        title,
        style: AppTypography.titleLarge.copyWith(color: palette.textPrimary),
      ),
      content: Text(
        message,
        style: AppTypography.bodyMedium.copyWith(color: palette.textSecondary),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(cancelLabel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: isDestructive ? palette.error : palette.primary,
            foregroundColor: palette.onPrimary,
            shape: RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
          ),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}
