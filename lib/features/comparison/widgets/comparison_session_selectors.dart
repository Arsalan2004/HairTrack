import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_card.dart';
import '../../../data/models/photo_session_model.dart';

/// Older ("Before") and newer ("After") session selectors with elapsed-time badge.
class ComparisonSessionSelectors extends StatelessWidget {
  const ComparisonSessionSelectors({
    super.key,
    required this.beforeSession,
    required this.afterSession,
    required this.beforeOptions,
    required this.afterOptions,
    required this.onBeforeChanged,
    required this.onAfterChanged,
  });

  final PhotoSessionModel beforeSession;
  final PhotoSessionModel afterSession;
  final List<PhotoSessionModel> beforeOptions;
  final List<PhotoSessionModel> afterOptions;
  final ValueChanged<String?> onBeforeChanged;
  final ValueChanged<String?> onAfterChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final daysApart = afterSession.date.difference(beforeSession.date).inDays;
    final spanLabel = daysApart >= 7
        ? '${daysApart ~/ 7} ${daysApart ~/ 7 == 1 ? 'week' : 'weeks'} apart'
        : '$daysApart ${daysApart == 1 ? 'day' : 'days'} apart';

    return AppCard(
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Compare Sessions',
                  style: AppTypography.titleSmall,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: palette.primaryContainer,
                  borderRadius: AppRadius.pillAll,
                ),
                child: Text(
                  spanLabel,
                  style: AppTypography.labelSmall.copyWith(
                    color: palette.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          LayoutBuilder(
            builder: (context, constraints) {
              final stackVertically = constraints.maxWidth < 430;
              final beforeField = _SessionDropdownField(
                label: 'Before (Older)',
                value: beforeSession.id,
                options: beforeOptions,
                onChanged: onBeforeChanged,
              );
              final afterField = _SessionDropdownField(
                label: 'After (Newer)',
                value: afterSession.id,
                options: afterOptions,
                onChanged: onAfterChanged,
              );

              if (stackVertically) {
                return Column(
                  children: [
                    beforeField,
                    const SizedBox(height: AppSpacing.sm),
                    afterField,
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: beforeField),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: afterField),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SessionDropdownField extends StatelessWidget {
  const _SessionDropdownField({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<PhotoSessionModel> options;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.labelMedium.copyWith(
            color: palette.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: value,
          isExpanded: true,
          dropdownColor: palette.surface,
          onChanged: onChanged,
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs + 2,
            ),
          ),
          items: options.map((session) {
            return DropdownMenuItem<String>(
              value: session.id,
              child: Text(
                'Wk ${session.weekNumber} · ${DateFormatter.formatMedium(session.date)}',
                style: AppTypography.bodyMedium.copyWith(
                  color: palette.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
