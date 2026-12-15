import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_card.dart';

/// Data model for a single dashboard overview metric card.
class DashboardMetricItem {
  const DashboardMetricItem({
    required this.label,
    required this.value,
    required this.caption,
    required this.icon,
    this.accentColor,
    this.accentBackground,
  });

  final String label;
  final String value;
  final String caption;
  final IconData icon;
  final Color? accentColor;
  final Color? accentBackground;
}

/// Responsive summary grid showing tracking duration, sessions, start date, and reminder.
class DashboardStatsGrid extends StatelessWidget {
  const DashboardStatsGrid({
    super.key,
    required this.metrics,
  });

  final List<DashboardMetricItem> metrics;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 680 ? 4 : 2;
        const spacing = AppSpacing.sm;
        final totalSpacing = spacing * (crossAxisCount - 1);
        final itemWidth = (constraints.maxWidth - totalSpacing) / crossAxisCount;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: metrics
              .map(
                (item) => SizedBox(
                  width: itemWidth,
                  child: _DashboardMetricCard(item: item),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _DashboardMetricCard extends StatelessWidget {
  const _DashboardMetricCard({required this.item});

  final DashboardMetricItem item;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return AppCard(
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: item.accentBackground ?? palette.primaryContainer,
                  borderRadius: AppRadius.smAll,
                ),
                child: Icon(
                  item.icon,
                  size: 18,
                  color: item.accentColor ?? palette.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  item.label,
                  style: AppTypography.labelMedium.copyWith(
                    color: palette.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            item.value,
            style: AppTypography.titleLarge,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            item.caption,
            style: AppTypography.bodySmall.copyWith(
              color: palette.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
