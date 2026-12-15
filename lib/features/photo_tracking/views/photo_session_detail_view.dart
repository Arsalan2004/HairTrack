import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_bar.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_confirm_dialog.dart';
import '../../../core/widgets/app_photo_viewer_dialog.dart';
import '../../../core/widgets/app_session_image.dart';
import '../../../core/widgets/app_state_view.dart';
import '../../../data/models/photo_category.dart';
import '../../../data/models/photo_session_model.dart';
import '../controllers/photo_session_detail_controller.dart';

/// Polished detail view for a single weekly photo session with adjacent navigation.
class PhotoSessionDetailView extends GetView<PhotoSessionDetailController> {
  const PhotoSessionDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final session = controller.currentSession.value;
      if (session == null) {
        return const Scaffold(
          appBar: HairTrackAppBar(title: 'Session Details'),
          body: AppStateView(
            icon: Icons.photo_library_outlined,
            title: 'Session unavailable',
            message: 'This photo session could not be found.',
          ),
        );
      }

      return Scaffold(
        appBar: HairTrackAppBar(
          title: 'Week ${session.weekNumber} Session',
          subtitle: DateFormatter.formatMedium(session.date),
          actions: [
            IconButton(
              tooltip: 'Edit session',
              icon: const Icon(Icons.edit_outlined),
              onPressed: controller.editCurrentSession,
            ),
            IconButton(
              tooltip: 'Delete session',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () => _confirmDelete(context, session),
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: AppSpacing.screenPadding,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (controller.sessions.length > 1)
                      _buildSessionSwitcherBar(),
                    if (controller.sessions.length > 1)
                      const SizedBox(height: AppSpacing.md),
                    _buildSummaryCard(context, session),
                    const SizedBox(height: AppSpacing.md),
                    _buildPhotosGridCard(context, session),
                    const SizedBox(height: AppSpacing.md),
                    _buildNotesCard(context, session),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildSessionSwitcherBar() {
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        children: [
          TextButton.icon(
            onPressed: controller.canGoNewer
                ? controller.goToNewerSession
                : null,
            icon: const Icon(Icons.chevron_left_rounded, size: 18),
            label: const Text('Newer'),
          ),
          Expanded(
            child: Text(
              controller.sessionPositionLabel,
              style: AppTypography.labelMedium,
              textAlign: TextAlign.center,
            ),
          ),
          TextButton.icon(
            onPressed: controller.canGoOlder
                ? controller.goToOlderSession
                : null,
            icon: const Icon(Icons.chevron_right_rounded, size: 18),
            iconAlignment: IconAlignment.end,
            label: const Text('Older'),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, PhotoSessionModel session) {
    final palette = context.palette;

    return AppCard(
      padding: AppSpacing.cardPadding,
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.xs,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormatter.formatMedium(session.date),
                style: AppTypography.titleLarge,
              ),
              const SizedBox(height: 2),
              Text(
                '${session.photoCount} of ${PhotoCategory.values.length} angles captured',
                style: AppTypography.bodySmall.copyWith(
                  color: palette.textSecondary,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: session.isComplete
                  ? palette.successContainer
                  : palette.warningContainer,
              borderRadius: AppRadius.pillAll,
            ),
            child: Text(
              session.isComplete ? 'Complete Session' : 'Partial Session',
              style: AppTypography.labelMedium.copyWith(
                color: session.isComplete ? palette.success : palette.warning,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotosGridCard(BuildContext context, PhotoSessionModel session) {
    return AppCard(
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Session Photographs', style: AppTypography.titleMedium),
          const SizedBox(height: AppSpacing.xxs),
          const Text(
            'Tap any photograph to inspect full size and swipe angles.',
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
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
                  final path = session.photos[category];
                  return SizedBox(
                    width: tileWidth,
                    child: _DetailPhotoTile(
                      category: category,
                      imagePath: path,
                      onTap: path == null
                          ? null
                          : () => _openViewer(context, session, category),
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

  Widget _buildNotesCard(BuildContext context, PhotoSessionModel session) {
    final palette = context.palette;
    final hasNotes = session.notes.trim().isNotEmpty;
    return AppCard(
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Personal Observations', style: AppTypography.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            hasNotes ? session.notes : 'No notes recorded for this session.',
            style: hasNotes
                ? AppTypography.bodyLarge
                : AppTypography.bodyMedium.copyWith(
                    color: palette.textTertiary,
                    fontStyle: FontStyle.italic,
                  ),
          ),
        ],
      ),
    );
  }

  void _openViewer(
    BuildContext context,
    PhotoSessionModel session,
    PhotoCategory tappedCategory,
  ) {
    final available = session.availableCategories;
    final items = available
        .map(
          (cat) =>
              ViewerPhotoItem(category: cat, imagePath: session.photos[cat]!),
        )
        .toList();
    final initialIndex = available.indexOf(tappedCategory);

    showAppPhotoViewerDialog(
      context,
      items: items,
      initialIndex: initialIndex < 0 ? 0 : initialIndex,
      subtitle:
          'Week ${session.weekNumber} · ${DateFormatter.formatMedium(session.date)}',
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    PhotoSessionModel session,
  ) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Delete Week ${session.weekNumber} session?',
      message:
          'This removes the ${DateFormatter.formatMedium(session.date)} session '
          'from your local timeline.',
    );
    if (confirmed) {
      await controller.deleteCurrentSession();
    }
  }
}

class _DetailPhotoTile extends StatelessWidget {
  const _DetailPhotoTile({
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
                      ),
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
