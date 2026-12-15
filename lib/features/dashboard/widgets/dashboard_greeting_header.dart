import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';

/// Top welcome banner displaying time-aware greeting and active journey context.
class DashboardGreetingHeader extends StatelessWidget {
  const DashboardGreetingHeader({
    super.key,
    required this.greeting,
    required this.subtitle,
    required this.statusLabel,
  });

  final String greeting;
  final String subtitle;
  final String statusLabel;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(greeting, style: AppTypography.headlineMedium),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                subtitle,
                style: AppTypography.bodyMedium.copyWith(
                  color: palette.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs - 2,
          ),
          decoration: BoxDecoration(
            color: palette.primaryContainer,
            borderRadius: AppRadius.pillAll,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.verified_outlined,
                size: 15,
                color: palette.primary,
              ),
              const SizedBox(width: AppSpacing.xxs),
              Text(
                statusLabel,
                style: AppTypography.labelMedium.copyWith(
                  color: palette.onPrimaryContainer,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
