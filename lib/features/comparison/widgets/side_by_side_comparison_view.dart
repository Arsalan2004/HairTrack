import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_photo_viewer_dialog.dart';
import '../../../core/widgets/app_session_image.dart';
import '../../../data/models/photo_category.dart';
import '../../../data/models/photo_session_model.dart';

/// Displays two sessions of the same photo category side by side without stretching.
class SideBySideComparisonView extends StatelessWidget {
  const SideBySideComparisonView({
    super.key,
    required this.category,
    required this.beforeSession,
    required this.afterSession,
  });

  final PhotoCategory category;
  final PhotoSessionModel beforeSession;
  final PhotoSessionModel afterSession;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final beforePath = beforeSession.photos[category]!;
    final afterPath = afterSession.photos[category]!;

    return AppCard(
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Side-by-Side · ${category.label}',
            style: AppTypography.titleMedium,
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Original image proportions preserved. Tap either photo to inspect.',
            style: AppTypography.bodySmall.copyWith(
              color: palette.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _ComparisonPane(
                  badge: 'Before',
                  badgeBackground: palette.surfaceVariant,
                  badgeTextColor: palette.textPrimary,
                  session: beforeSession,
                  imagePath: beforePath,
                  onTap: () => _openViewer(
                    context,
                    initialIndex: 0,
                    beforePath: beforePath,
                    afterPath: afterPath,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _ComparisonPane(
                  badge: 'After',
                  badgeBackground: palette.primaryContainer,
                  badgeTextColor: palette.onPrimaryContainer,
                  session: afterSession,
                  imagePath: afterPath,
                  onTap: () => _openViewer(
                    context,
                    initialIndex: 1,
                    beforePath: beforePath,
                    afterPath: afterPath,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _openViewer(
    BuildContext context, {
    required int initialIndex,
    required String beforePath,
    required String afterPath,
  }) {
    showAppPhotoViewerDialog(
      context,
      items: [
        ViewerPhotoItem(category: category, imagePath: beforePath),
        ViewerPhotoItem(category: category, imagePath: afterPath),
      ],
      initialIndex: initialIndex,
      subtitle: initialIndex == 0
          ? 'Before · Week ${beforeSession.weekNumber} (${DateFormatter.formatMedium(beforeSession.date)})'
          : 'After · Week ${afterSession.weekNumber} (${DateFormatter.formatMedium(afterSession.date)})',
    );
  }
}

class _ComparisonPane extends StatelessWidget {
  const _ComparisonPane({
    required this.badge,
    required this.badgeBackground,
    required this.badgeTextColor,
    required this.session,
    required this.imagePath,
    required this.onTap,
  });

  final String badge;
  final Color badgeBackground;
  final Color badgeTextColor;
  final PhotoSessionModel session;
  final String imagePath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
                color: badgeBackground,
                borderRadius: AppRadius.pillAll,
              ),
              child: Text(
                badge,
                style: AppTypography.labelSmall.copyWith(
                  color: badgeTextColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              'Week ${session.weekNumber}',
              style: AppTypography.labelMedium.copyWith(
                color: palette.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          DateFormatter.formatMedium(session.date),
          style: AppTypography.bodySmall.copyWith(
            color: palette.textSecondary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: AppSpacing.xs),
        Material(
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
              child: AspectRatio(
                aspectRatio: 4 / 5,
                child: AppSessionImage(
                  imagePath: imagePath,
                  fit: BoxFit.contain,
                  borderRadius: BorderRadius.circular(AppRadius.md - 1),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
