import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_session_image.dart';
import '../../../data/models/photo_category.dart';
import '../../../data/models/photo_session_model.dart';

/// Card representing one weekly session inside the chronological photo timeline.
class PhotoTimelineCard extends StatelessWidget {
  const PhotoTimelineCard({
    super.key,
    required this.session,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
    required this.onPhotoTap,
  });

  final PhotoSessionModel session;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final void Function(PhotoCategory category) onPhotoTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final available = session.availableCategories;

    return AppCard(
      onTap: onOpen,
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: palette.primaryContainer,
                  borderRadius: AppRadius.pillAll,
                ),
                child: Text(
                  'Week ${session.weekNumber}',
                  style: AppTypography.labelMedium.copyWith(
                    color: palette.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  DateFormatter.formatMedium(session.date),
                  style: AppTypography.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Session options',
                icon: Icon(
                  Icons.more_horiz_rounded,
                  color: palette.textSecondary,
                ),
                onSelected: (value) {
                  switch (value) {
                    case 'open':
                      onOpen();
                    case 'edit':
                      onEdit();
                    case 'delete':
                      onDelete();
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'open',
                    child: Text('View details'),
                  ),
                  const PopupMenuItem(
                    value: 'edit',
                    child: Text('Edit session'),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      'Delete session',
                      style: TextStyle(color: palette.error),
                    ),
                  ),
                ],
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
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: session.isComplete
                      ? palette.successContainer
                      : palette.warningContainer,
                  borderRadius: AppRadius.pillAll,
                ),
                child: Text(
                  '${session.photoCount}/${PhotoCategory.values.length} photos',
                  style: AppTypography.labelSmall.copyWith(
                    color: session.isComplete
                        ? palette.success
                        : palette.warning,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              ...available.map(
                (category) => Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: palette.surfaceMuted,
                    borderRadius: AppRadius.pillAll,
                  ),
                  child: Text(
                    category.label,
                    style: AppTypography.labelSmall.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (available.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 108,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: available.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.xs),
                itemBuilder: (context, index) {
                  final category = available[index];
                  final path = session.photos[category]!;
                  return GestureDetector(
                    onTap: () => onPhotoTap(category),
                    child: SizedBox(
                      width: 82,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: AppSessionImage(
                              imagePath: path,
                              fit: BoxFit.cover,
                              borderRadius: AppRadius.smAll,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            category.label,
                            style: AppTypography.labelSmall.copyWith(
                              color: palette.textSecondary,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
          if (session.notes.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              session.notes,
              style: AppTypography.bodyMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}
