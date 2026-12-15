import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_session_image.dart';
import '../../../data/models/photo_category.dart';
import '../../../data/models/photo_session_model.dart';

/// Displays the most recent photo session metadata and progress thumbnails.
class DashboardLatestSessionCard extends StatelessWidget {
  const DashboardLatestSessionCard({
    super.key,
    required this.session,
    required this.onViewAllPhotos,
    required this.onPhotoTap,
  });

  final PhotoSessionModel session;
  final VoidCallback onViewAllPhotos;
  final void Function(PhotoCategory category, String imagePath) onPhotoTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return AppCard(
      padding: AppSpacing.cardPaddingLarge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Expanded(
                child: Text(
                  'Latest Photo Session',
                  style: AppTypography.titleLarge,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              TextButton(
                onPressed: onViewAllPhotos,
                style: TextButton.styleFrom(
                  minimumSize: Size.zero,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: AppSpacing.xxs,
                  ),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('View Timeline'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: palette.primaryContainer,
                  borderRadius: AppRadius.pillAll,
                ),
                child: Text(
                  'Week ${session.weekNumber}',
                  style: AppTypography.labelSmall.copyWith(
                    color: palette.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${DateFormatter.formatMedium(session.date)} · '
                '${session.photoCount} of ${PhotoCategory.values.length} angles',
                style: AppTypography.bodySmall.copyWith(
                  color: palette.textSecondary,
                ),
              ),
            ],
          ),
          if (session.notes.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: palette.scaffoldBackground,
                borderRadius: AppRadius.mdAll,
              ),
              child: Text(
                session.notes,
                style: AppTypography.bodyMedium.copyWith(
                  color: palette.textPrimary,
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          const Text(
            'Latest Progress Photographs',
            style: AppTypography.titleSmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 560 ? 4 : 2;
              const spacing = AppSpacing.sm;
              final tileWidth =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: PhotoCategory.values.map((category) {
                  final imagePath = session.photos[category];
                  return SizedBox(
                    width: tileWidth,
                    child: _SessionPhotoTile(
                      category: category,
                      imagePath: imagePath,
                      onTap: imagePath == null
                          ? null
                          : () => onPhotoTap(category, imagePath),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SessionPhotoTile extends StatelessWidget {
  const _SessionPhotoTile({
    required this.category,
    required this.imagePath,
    this.onTap,
  });

  final PhotoCategory category;
  final String? imagePath;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final path = imagePath;
    final hasImage = path != null;

    return Material(
      color: palette.surfaceMuted,
      borderRadius: AppRadius.mdAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.mdAll,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: AppRadius.mdAll,
            border: Border.all(color: palette.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 4 / 5,
                child: hasImage
                    ? AppSessionImage(
                        imagePath: path,
                        fit: BoxFit.cover,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(AppRadius.md - 1),
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            category.icon,
                            size: 24,
                            color: palette.textTertiary,
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            'Not captured',
                            style: AppTypography.labelSmall.copyWith(
                              color: palette.textTertiary,
                            ),
                          ),
                        ],
                      ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: AppSpacing.xs,
                ),
                child: Row(
                  children: [
                    Icon(
                      category.icon,
                      size: 14,
                      color: hasImage ? palette.primary : palette.textTertiary,
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    Expanded(
                      child: Text(
                        category.label,
                        style: AppTypography.labelMedium.copyWith(
                          color: hasImage
                              ? palette.textPrimary
                              : palette.textTertiary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (hasImage)
                      Icon(
                        Icons.open_in_full_rounded,
                        size: 13,
                        color: palette.textTertiary,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
