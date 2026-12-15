import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../../data/models/photo_category.dart';
import 'app_session_image.dart';

/// Photo entry passed into [showAppPhotoViewerDialog].
class ViewerPhotoItem {
  const ViewerPhotoItem({
    required this.category,
    required this.imagePath,
  });

  final PhotoCategory category;
  final String imagePath;
}

/// Displays a full-proportion photo viewer dialog with optional angle switching.
Future<void> showAppPhotoViewerDialog(
  BuildContext context, {
  required List<ViewerPhotoItem> items,
  required int initialIndex,
  required String subtitle,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => _PhotoViewerDialog(
      items: items,
      initialIndex: initialIndex.clamp(0, items.length - 1),
      subtitle: subtitle,
    ),
  );
}

class _PhotoViewerDialog extends StatefulWidget {
  const _PhotoViewerDialog({
    required this.items,
    required this.initialIndex,
    required this.subtitle,
  });

  final List<ViewerPhotoItem> items;
  final int initialIndex;
  final String subtitle;

  @override
  State<_PhotoViewerDialog> createState() => _PhotoViewerDialogState();
}

class _PhotoViewerDialogState extends State<_PhotoViewerDialog> {
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final current = widget.items[_index];
    final hasMultiple = widget.items.length > 1;

    return Dialog(
      backgroundColor: palette.surface,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.xlAll),
      insetPadding: const EdgeInsets.all(AppSpacing.md),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(current.category.icon, color: palette.primary, size: 20),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          current.category.label,
                          style: AppTypography.titleMedium.copyWith(
                            color: palette.textPrimary,
                          ),
                        ),
                        Text(
                          widget.subtitle,
                          style: AppTypography.bodySmall.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close preview',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Flexible(
                child: AspectRatio(
                  aspectRatio: 4 / 5,
                  child: Container(
                    decoration: BoxDecoration(
                      color: palette.surfaceMuted,
                      borderRadius: AppRadius.mdAll,
                    ),
                    child: AppSessionImage(
                      imagePath: current.imagePath,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              if (hasMultiple) ...[
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      tooltip: 'Previous photo',
                      onPressed: _index > 0
                          ? () => setState(() => _index--)
                          : null,
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    Text(
                      '${_index + 1} of ${widget.items.length}',
                      style: AppTypography.labelMedium.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Next photo',
                      onPressed: _index < widget.items.length - 1
                          ? () => setState(() => _index++)
                          : null,
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
