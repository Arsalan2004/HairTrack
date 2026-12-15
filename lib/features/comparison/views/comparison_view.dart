import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/app_bar.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_state_view.dart';
import '../controllers/comparison_controller.dart';
import '../widgets/comparison_category_selector.dart';
import '../widgets/comparison_mode_bar.dart';
import '../widgets/comparison_session_selectors.dart';
import '../widgets/side_by_side_comparison_view.dart';
import '../widgets/slider_comparison_view.dart';
import '../widgets/timeline_comparison_view.dart';

/// Before-and-After Comparison screen supporting Side-by-Side, Slider, and Timeline modes.
class ComparisonView extends GetView<ComparisonController> {
  const ComparisonView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: HairTrackAppBar(
        title: 'Compare',
        subtitle: 'Before & After Review',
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
          if (controller.isLoading.value && controller.allSessions.isEmpty) {
            return const AppStateView.loading(
              title: 'Loading Comparisons',
              message: 'Preparing your sessions by category...',
            );
          }

          if (controller.errorMessage.value != null &&
              controller.allSessions.isEmpty) {
            return AppStateView.error(
              message: controller.errorMessage.value!,
              onAction: controller.loadSessions,
            );
          }

          if (controller.allSessions.isEmpty) {
            return AppStateView(
              icon: Icons.compare_rounded,
              title: 'Nothing to compare yet',
              message:
                  'Add at least two weekly photo sessions with the same angle to compare progress over time.',
              actionLabel: 'Add Photo Session',
              onAction: controller.openNewSession,
            );
          }

          return RefreshIndicator(
            color: context.palette.primary,
            onRefresh: controller.loadSessions,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: AppSpacing.screenPadding,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 820),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ComparisonModeBar(
                        selectedMode: controller.mode.value,
                        onModeChanged: controller.setMode,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      ComparisonCategorySelector(
                        selectedCategory: controller.selectedCategory.value,
                        countForCategory: (category) =>
                            controller.sessionsForCategory(category).length,
                        onSelect: controller.selectCategory,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _buildModeContent(),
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

  Widget _buildModeContent() {
    final activeMode = controller.mode.value;
    final category = controller.selectedCategory.value;

    if (activeMode == ComparisonMode.timeline) {
      if (!controller.hasTimelineItems) {
        return AppCard(
          child: AppStateView(
            icon: category.icon,
            title: 'No ${category.label} photos yet',
            message:
                'Add a photo session with the ${category.label} angle to browse its timeline.',
            actionLabel: 'Add Photo Session',
            onAction: controller.openNewSession,
          ),
        );
      }

      return TimelineComparisonView(
        category: category,
        sessions: controller.eligibleSessions,
        activeIndex: controller.timelineIndex.value,
        onSelectIndex: controller.setTimelineIndex,
        onStep: controller.stepTimeline,
      );
    }

    if (!controller.canComparePair ||
        controller.beforeSession == null ||
        controller.afterSession == null) {
      final alt = controller.alternativeComparableCategory;
      return AppCard(
        child: AppStateView(
          icon: Icons.compare_rounded,
          title: 'Need 2 ${category.label} photos',
          message:
              'Comparisons require at least two sessions containing the same ${category.label} angle.',
          actionLabel: alt != null
              ? 'Switch to ${alt.label}'
              : 'Add Photo Session',
          onAction: alt != null
              ? () => controller.selectCategory(alt)
              : controller.openNewSession,
        ),
      );
    }

    final before = controller.beforeSession!;
    final after = controller.afterSession!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ComparisonSessionSelectors(
          beforeSession: before,
          afterSession: after,
          beforeOptions: controller.beforeOptions,
          afterOptions: controller.afterOptions,
          onBeforeChanged: controller.selectBeforeSession,
          onAfterChanged: controller.selectAfterSession,
        ),
        const SizedBox(height: AppSpacing.md),
        if (activeMode == ComparisonMode.sideBySide)
          SideBySideComparisonView(
            category: category,
            beforeSession: before,
            afterSession: after,
          )
        else
          SliderComparisonView(
            category: category,
            beforeSession: before,
            afterSession: after,
            fraction: controller.sliderFraction.value,
            onFractionChanged: controller.updateSliderFraction,
          ),
      ],
    );
  }
}
