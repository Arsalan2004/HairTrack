import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_bar.dart';
import '../../../core/widgets/app_confirm_dialog.dart';
import '../../../core/widgets/app_photo_viewer_dialog.dart';
import '../../../core/widgets/app_state_view.dart';
import '../../../data/models/photo_category.dart';
import '../../../data/models/photo_session_model.dart';
import '../controllers/photo_timeline_controller.dart';
import '../widgets/photo_timeline_card.dart';

/// Chronological Photo Timeline displaying all weekly tracking sessions.
class PhotoTimelineView extends GetView<PhotoTimelineController> {
  const PhotoTimelineView({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      appBar: HairTrackAppBar(
        title: 'Photos',
        subtitle: 'Chronological Photo Timeline',
        actions: [
          IconButton(
            tooltip: 'New Photo Session',
            icon: const Icon(Icons.add_a_photo_outlined),
            onPressed: controller.openNewSession,
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: controller.openSettings,
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      floatingActionButton: Obx(
        () => controller.sessions.isEmpty
            ? const SizedBox.shrink()
            : FloatingActionButton.extended(
                heroTag: 'photos_fab',
                onPressed: controller.openNewSession,
                backgroundColor: palette.primary,
                foregroundColor: palette.onPrimary,
                icon: const Icon(Icons.add_a_photo_outlined),
                label: const Text('New Session'),
              ),
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.sessions.isEmpty) {
            return const AppStateView.loading(
              title: 'Loading Timeline',
              message: 'Fetching your weekly photo sessions...',
            );
          }

          if (controller.errorMessage.value != null &&
              controller.sessions.isEmpty) {
            return AppStateView.error(
              message: controller.errorMessage.value!,
              onAction: controller.loadSessions,
            );
          }

          if (controller.sessions.isEmpty) {
            return AppStateView(
              icon: Icons.photo_library_outlined,
              title: 'No photo sessions yet',
              message:
                  'Record your first weekly set of Crown, Front, Left, or Right photos to start your visual timeline.',
              actionLabel: 'Create First Session',
              onAction: controller.openNewSession,
            );
          }

          return RefreshIndicator(
            color: palette.primary,
            onRefresh: controller.loadSessions,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                96,
              ),
              itemCount: controller.sessions.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
                        child: Text(
                          '${controller.sessions.length} '
                          '${controller.sessions.length == 1 ? 'session' : 'sessions'} · '
                          '${controller.totalPhotos} total photos',
                          style: AppTypography.labelMedium,
                        ),
                      ),
                    ),
                  );
                }

                final session = controller.sessions[index - 1];
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: PhotoTimelineCard(
                      session: session,
                      onOpen: () => controller.openSessionDetail(session),
                      onEdit: () => controller.editSession(session),
                      onDelete: () => _confirmDelete(context, session),
                      onPhotoTap: (category) =>
                          _openPhotoViewer(context, session, category),
                    ),
                  ),
                );
              },
            ),
          );
        }),
      ),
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
          'and its ${session.photoCount} photo(s) from your local timeline.',
    );
    if (confirmed) {
      await controller.deleteSession(session.id);
    }
  }

  void _openPhotoViewer(
    BuildContext context,
    PhotoSessionModel session,
    PhotoCategory tappedCategory,
  ) {
    final available = session.availableCategories;
    final items = available
        .map(
          (cat) => ViewerPhotoItem(
            category: cat,
            imagePath: session.photos[cat]!,
          ),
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
}
