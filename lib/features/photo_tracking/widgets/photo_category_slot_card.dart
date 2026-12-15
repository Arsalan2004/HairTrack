import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_session_image.dart';
import '../../../data/models/photo_category.dart';

/// Interactive slot card for adding, previewing, replacing, or removing a photo angle.
class PhotoCategorySlotCard extends StatelessWidget {
  const PhotoCategorySlotCard({
    super.key,
    required this.category,
    required this.imagePath,
    required this.isPicking,
    required this.onPick,
    required this.onPreview,
    required this.onRemove,
  });

  final PhotoCategory category;
  final String? imagePath;
  final bool isPicking;
  final VoidCallback onPick;
  final VoidCallback onPreview;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final path = imagePath;
    final hasImage = path != null;

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(
          color: hasImage ? palette.primary.withAlpha(110) : palette.border,
        ),
        boxShadow: isDark ? null : AppShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 4 / 5,
            child: InkWell(
              onTap: isPicking ? null : (hasImage ? onPreview : onPick),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadius.lg - 1),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (hasImage)
                    AppSessionImage(
                      imagePath: path,
                      fit: BoxFit.cover,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(AppRadius.lg - 1),
                      ),
                    )
                  else
                    Container(
                      decoration: BoxDecoration(
                        color: palette.scaffoldBackground,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(AppRadius.lg - 1),
                        ),
                      ),
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: palette.primaryContainer,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              category.icon,
                              color: palette.primary,
                              size: 22,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            category.label,
                            style: AppTypography.titleSmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Tap to add',
                            style: AppTypography.bodySmall.copyWith(
                              color: palette.textSecondary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  if (isPicking)
                    Container(
                      decoration: BoxDecoration(
                        color: palette.surface.withAlpha(200),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(AppRadius.lg - 1),
                        ),
                      ),
                      child: const Center(
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: AppSpacing.xs,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    category.label,
                    style: AppTypography.labelMedium.copyWith(
                      color: palette.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (hasImage) ...[
                  IconButton(
                    tooltip: 'Replace ${category.label} photo',
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      Icons.swap_horiz_rounded,
                      size: 18,
                      color: palette.primary,
                    ),
                    onPressed: isPicking ? null : onPick,
                  ),
                  IconButton(
                    tooltip: 'Remove ${category.label} photo',
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: palette.error,
                    ),
                    onPressed: isPicking ? null : onRemove,
                  ),
                ] else
                  TextButton(
                    onPressed: isPicking ? null : onPick,
                    style: TextButton.styleFrom(
                      minimumSize: Size.zero,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                        vertical: 4,
                      ),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text('Add'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
