import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_bar.dart';
import '../../../core/widgets/app_session_image.dart';
import '../../../core/widgets/app_state_view.dart';
import '../../../data/models/photo_category.dart';
import '../controllers/dashboard_controller.dart';
import '../widgets/dashboard_empty_state.dart';
import '../widgets/dashboard_greeting_header.dart';
import '../widgets/dashboard_latest_session_card.dart';
import '../widgets/dashboard_quick_actions.dart';
import '../widgets/dashboard_stats_grid.dart';

/// Main Home Dashboard displaying tracking metrics, latest session, and quick actions.
class DashboardView extends GetView<DashboardController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      appBar: HairTrackAppBar(
        title: AppConstants.appName,
        subtitle: 'Personal Progress Overview',
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: controller.openSettings,
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.summary.value == null) {
            return const AppStateView.loading(
              title: 'Loading Dashboard',
              message: 'Gathering your hair tracking progress...',
            );
          }

          if (controller.errorMessage.value != null &&
              controller.summary.value == null) {
            return AppStateView.error(
              message: controller.errorMessage.value!,
              onAction: controller.loadDashboard,
            );
          }

          final latest = controller.latestSession;
          final sessionsCount = controller.totalSessions;
          final photosCount = controller.totalPhotos;

          final metrics = [
            DashboardMetricItem(
              label: 'Tracking Duration',
              value: controller.trackingDurationLabel,
              caption: '${controller.elapsedDays} days active',
              icon: Icons.timeline_rounded,
            ),
            DashboardMetricItem(
              label: 'Photo Sessions',
              value: '$sessionsCount',
              caption: photosCount == 0
                  ? 'No photos saved yet'
                  : '$photosCount progress photos',
              icon: Icons.photo_library_outlined,
              accentColor: palette.info,
              accentBackground: palette.infoContainer,
            ),
            DashboardMetricItem(
              label: 'Treatment Started',
              value: controller.treatmentStartDateLabel,
              caption: 'Baseline start date',
              icon: Icons.event_available_outlined,
              accentColor: palette.success,
              accentBackground: palette.successContainer,
            ),
            DashboardMetricItem(
              label: 'Next Reminder',
              value: controller.nextReminderRelativeLabel,
              caption: controller.nextReminderDateLabel,
              icon: Icons.notifications_active_outlined,
              accentColor: palette.warning,
              accentBackground: palette.warningContainer,
            ),
          ];

          return RefreshIndicator(
            color: palette.primary,
            onRefresh: controller.loadDashboard,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: AppSpacing.screenPadding,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 820),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DashboardGreetingHeader(
                        greeting: controller.greetingTitle,
                        subtitle: latest != null
                            ? 'Latest check-in: Week ${latest.weekNumber} · '
                                  '${DateFormatter.formatMedium(latest.date)}'
                            : 'Start your weekly photo routine today.',
                        statusLabel: latest != null
                            ? 'Week ${latest.weekNumber}'
                            : 'Ready',
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      DashboardStatsGrid(metrics: metrics),
                      const SizedBox(height: AppSpacing.md),
                      DashboardQuickActions(
                        onAddPhotos: controller.openAddWeeklyPhotos,
                        onComparePhotos: controller.openComparePhotos,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (controller.hasSessions && latest != null)
                        DashboardLatestSessionCard(
                          session: latest,
                          onViewAllPhotos: controller.openPhotoTimeline,
                          onPhotoTap: (category, imagePath) =>
                              _showPhotoPreviewDialog(
                                context,
                                category: category,
                                imagePath: imagePath,
                                weekNumber: latest.weekNumber,
                                date: latest.date,
                              ),
                        )
                      else
                        DashboardEmptyState(
                          onAddFirstSession: controller.openAddWeeklyPhotos,
                        ),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  void _showPhotoPreviewDialog(
    BuildContext context, {
    required PhotoCategory category,
    required String imagePath,
    required int weekNumber,
    required DateTime date,
  }) {
    final palette = context.palette;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: palette.surface,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.xlAll),
        insetPadding: const EdgeInsets.all(AppSpacing.md),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(category.icon, color: palette.primary, size: 20),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${category.label} · Week $weekNumber',
                            style: AppTypography.titleMedium.copyWith(
                              color: palette.textPrimary,
                            ),
                          ),
                          Text(
                            DateFormatter.formatMedium(date),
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
                      onPressed: () => Navigator.of(dialogContext).pop(),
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
                        imagePath: imagePath,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
