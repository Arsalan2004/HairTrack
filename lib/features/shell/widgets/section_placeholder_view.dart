import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_bar.dart';
import '../../../core/widgets/app_card.dart';

/// Shared placeholder layout for Phase 1 navigation sections.
class SectionPlaceholderView extends StatelessWidget {
  const SectionPlaceholderView({
    super.key,
    required this.title,
    required this.subtitle,
    required this.phaseLabel,
    required this.icon,
    required this.description,
    required this.plannedItems,
    this.showSettingsAction = true,
  });

  final String title;
  final String subtitle;
  final String phaseLabel;
  final IconData icon;
  final String description;
  final List<String> plannedItems;
  final bool showSettingsAction;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      appBar: HairTrackAppBar(
        title: title,
        subtitle: subtitle,
        actions: showSettingsAction
            ? [
                IconButton(
                  tooltip: 'Settings',
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () => Get.toNamed(AppRoutes.settings),
                ),
                const SizedBox(width: AppSpacing.xs),
              ]
            : null,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: AppSpacing.screenPadding,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: AppCard(
                    padding: AppSpacing.cardPaddingLarge,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: palette.primaryContainer,
                                borderRadius: AppRadius.mdAll,
                              ),
                              child: Icon(
                                icon,
                                color: palette.primary,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.sm,
                                      vertical: AppSpacing.xxs,
                                    ),
                                    decoration: BoxDecoration(
                                      color: palette.secondaryContainer,
                                      borderRadius: AppRadius.pillAll,
                                    ),
                                    child: Text(
                                      phaseLabel,
                                      style: AppTypography.labelSmall.copyWith(
                                        color: palette.onSecondaryContainer,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    title,
                                    style: AppTypography.titleLarge,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          description,
                          style: AppTypography.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        const Divider(),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'Planned for this section',
                          style: AppTypography.labelLarge,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        ...plannedItems.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 3),
                                  child: Icon(
                                    Icons.check_circle_outline_rounded,
                                    size: 16,
                                    color: palette.primary,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Expanded(
                                  child: Text(
                                    item,
                                    style: AppTypography.bodyMedium.copyWith(
                                      color: palette.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
