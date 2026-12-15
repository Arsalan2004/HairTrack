import 'package:flutter/material.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';

/// Quick action bar for adding weekly photographs or comparing sessions.
class DashboardQuickActions extends StatelessWidget {
  const DashboardQuickActions({
    super.key,
    required this.onAddPhotos,
    required this.onComparePhotos,
  });

  final VoidCallback onAddPhotos;
  final VoidCallback onComparePhotos;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Quick Actions', style: AppTypography.titleMedium),
          const SizedBox(height: AppSpacing.xxs),
          const Text(
            'Capture this week’s progress or review changes over time.',
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 360) {
                return Column(
                  children: [
                    AppButton(
                      label: 'Add Weekly Photos',
                      icon: Icons.add_a_photo_outlined,
                      onPressed: onAddPhotos,
                      isFullWidth: true,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppButton(
                      label: 'Compare Photos',
                      icon: Icons.compare_rounded,
                      variant: AppButtonVariant.tonal,
                      onPressed: onComparePhotos,
                      isFullWidth: true,
                    ),
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: 'Add Weekly Photos',
                      icon: Icons.add_a_photo_outlined,
                      onPressed: onAddPhotos,
                      isFullWidth: true,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppButton(
                      label: 'Compare Photos',
                      icon: Icons.compare_rounded,
                      variant: AppButtonVariant.tonal,
                      onPressed: onComparePhotos,
                      isFullWidth: true,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
