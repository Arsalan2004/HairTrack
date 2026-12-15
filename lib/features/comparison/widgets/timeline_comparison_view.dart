import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_session_image.dart';
import '../../../data/models/photo_category.dart';
import '../../../data/models/photo_session_model.dart';

/// Chronological scrubber allowing frame-by-frame progress browsing for a category.
class TimelineComparisonView extends StatelessWidget {
  const TimelineComparisonView({
    super.key,
    required this.category,
    required this.sessions,
    required this.activeIndex,
    required this.onSelectIndex,
    required this.onStep,
  });

  final PhotoCategory category;
  final List<PhotoSessionModel> sessions;
  final int activeIndex;
  final ValueChanged<int> onSelectIndex;
  final ValueChanged<int> onStep;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final safeIndex = activeIndex.clamp(0, sessions.length - 1);
    final activeSession = sessions[safeIndex];
    final imagePath = activeSession.photos[category]!;

    return AppCard(
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Timeline Browse · ${category.label}',
                  style: AppTypography.titleMedium,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: palette.primaryContainer,
                  borderRadius: AppRadius.pillAll,
                ),
                child: Text(
                  '${safeIndex + 1} of ${sessions.length}',
                  style: AppTypography.labelSmall.copyWith(
                    color: palette.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Week ${activeSession.weekNumber} · '
            '${DateFormatter.formatMedium(activeSession.date)}',
            style: AppTypography.bodySmall.copyWith(
              color: palette.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                decoration: BoxDecoration(
                  color: palette.surfaceMuted,
                  borderRadius: AppRadius.lgAll,
                  border: Border.all(color: palette.border),
                ),
                child: AspectRatio(
                  aspectRatio: 4 / 5,
                  child: AppSessionImage(
                    imagePath: imagePath,
                    fit: BoxFit.contain,
                    borderRadius: BorderRadius.circular(AppRadius.lg - 1),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              IconButton(
                tooltip: 'Older session',
                onPressed: safeIndex > 0 ? () => onStep(-1) : null,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: sessions.length > 1
                    ? Slider(
                        value: safeIndex.toDouble(),
                        min: 0,
                        max: (sessions.length - 1).toDouble(),
                        divisions: sessions.length - 1,
                        activeColor: palette.primary,
                        label: 'Week ${activeSession.weekNumber}',
                        onChanged: (value) => onSelectIndex(value.round()),
                      )
                    : const Center(
                        child: Text(
                          '1 session available',
                          style: AppTypography.bodySmall,
                        ),
                      ),
              ),
              IconButton(
                tooltip: 'Newer session',
                onPressed: safeIndex < sessions.length - 1
                    ? () => onStep(1)
                    : null,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: List.generate(sessions.length, (index) {
              final session = sessions[index];
              final isSelected = index == safeIndex;
              return ChoiceChip(
                selected: isSelected,
                showCheckmark: false,
                label: Text('Wk ${session.weekNumber}'),
                onSelected: (_) => onSelectIndex(index),
                selectedColor: palette.primaryContainer,
                backgroundColor: palette.surfaceMuted,
                labelStyle: AppTypography.labelMedium.copyWith(
                  color: isSelected
                      ? palette.onPrimaryContainer
                      : palette.textSecondary,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              );
            }),
          ),
          if (activeSession.notes.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: palette.scaffoldBackground,
                borderRadius: AppRadius.mdAll,
              ),
              child: Text(
                activeSession.notes,
                style: AppTypography.bodyMedium.copyWith(
                  color: palette.textPrimary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
