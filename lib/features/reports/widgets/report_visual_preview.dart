import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_session_image.dart';
import '../models/report_models.dart';

/// Live on-screen preview displaying all configured HairTrack report sections.
class ReportVisualPreview extends StatelessWidget {
  const ReportVisualPreview({super.key, required this.bundle});

  final ReportDataBundle bundle;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final config = bundle.config;

    return AppCard(
      padding: AppSpacing.cardPaddingLarge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: AppSpacing.cardPadding,
            decoration: BoxDecoration(
              color: palette.primaryContainer,
              borderRadius: AppRadius.mdAll,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  config.title,
                  style: AppTypography.headlineSmall.copyWith(
                    color: palette.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${bundle.profile.name} · '
                  '${DateFormatter.formatMedium(config.startDate)} – '
                  '${DateFormatter.formatMedium(config.endDate)}',
                  style: AppTypography.bodySmall.copyWith(
                    color: palette.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.xs,
                  children: [
                    _HeaderMetric(
                      label: 'Tracking Duration',
                      value:
                          '${bundle.trackingDurationLabel} (${bundle.elapsedDays} days)',
                    ),
                    _HeaderMetric(
                      label: 'Total Photo Sessions',
                      value: '${bundle.sessions.length}',
                    ),
                    _HeaderMetric(
                      label: 'Photos Included',
                      value: '${bundle.totalPhotos}',
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (config.includeTreatments) ...[
            const SizedBox(height: AppSpacing.lg),
            _SectionHeading('Treatment History (${bundle.treatments.length})'),
            if (bundle.treatments.isEmpty)
              const _EmptyNotice('No treatments in the selected date range.')
            else
              ...bundle.treatments.map(
                (t) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: palette.scaffoldBackground,
                      borderRadius: AppRadius.mdAll,
                      border: Border.all(color: palette.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                t.name,
                                style: AppTypography.titleSmall,
                              ),
                            ),
                            Text(
                              t.isActiveAt() ? 'Active' : 'Completed',
                              style: AppTypography.labelSmall.copyWith(
                                color: palette.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${t.dosage} · ${t.frequency} · Started ${DateFormatter.formatMedium(t.startDate)}',
                          style: AppTypography.bodySmall.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
          if (config.includePhotos) ...[
            const SizedBox(height: AppSpacing.lg),
            _SectionHeading(
              'Photographs Grouped by Date (${bundle.sessions.length} Sessions)',
            ),
            if (bundle.sessions.isEmpty)
              const _EmptyNotice(
                'No photo sessions in the selected date range.',
              )
            else
              ...bundle.sessions.map((session) {
                final categories = session.availableCategories;
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      borderRadius: AppRadius.mdAll,
                      border: Border.all(color: palette.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Week ${session.weekNumber} · ${DateFormatter.formatMedium(session.date)}',
                          style: AppTypography.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: categories
                              .map(
                                (cat) => Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: palette.surfaceMuted,
                                    borderRadius: AppRadius.pillAll,
                                  ),
                                  child: Text(
                                    cat.label,
                                    style: AppTypography.labelSmall.copyWith(
                                      color: palette.textSecondary,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                        if (session.notes.trim().isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            session.notes,
                            style: AppTypography.bodySmall.copyWith(
                              color: palette.textPrimary,
                            ),
                          ),
                        ],
                        if (categories.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.xs),
                          SizedBox(
                            height: 82,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: categories.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: AppSpacing.xs),
                              itemBuilder: (context, idx) {
                                final cat = categories[idx];
                                return SizedBox(
                                  width: 64,
                                  child: AppSessionImage(
                                    imagePath: session.photos[cat]!,
                                    fit: BoxFit.cover,
                                    borderRadius: AppRadius.smAll,
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),
          ],
          if (config.includeComparisons) ...[
            const SizedBox(height: AppSpacing.lg),
            _SectionHeading(
              'Before-and-After Comparisons (${bundle.comparisons.length})',
            ),
            if (bundle.comparisons.isEmpty)
              const _EmptyNotice(
                'Need at least 2 sessions in the same category within this range.',
              )
            else
              ...bundle.comparisons.map((pair) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      borderRadius: AppRadius.mdAll,
                      border: Border.all(color: palette.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${pair.category.label} · '
                          'Wk ${pair.beforeSession.weekNumber} vs Wk ${pair.afterSession.weekNumber}',
                          style: AppTypography.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Row(
                          children: [
                            Expanded(
                              child: _MiniCompareTile(
                                caption:
                                    'Before (${DateFormatter.formatMedium(pair.beforeSession.date)})',
                                path: pair.beforeSession.photos[pair.category]!,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: _MiniCompareTile(
                                caption:
                                    'After (${DateFormatter.formatMedium(pair.afterSession.date)})',
                                path: pair.afterSession.photos[pair.category]!,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
          if (config.includeMedications) ...[
            const SizedBox(height: AppSpacing.lg),
            _SectionHeading(
              'Medication History (${bundle.takenMedicationsCount} taken · '
              '${bundle.missedMedicationsCount} missed)',
            ),
            if (bundle.medicationLogs.isEmpty)
              const _EmptyNotice(
                'No medication logs in the selected date range.',
              )
            else
              ...bundle.medicationLogs.map(
                (log) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        log.isTaken
                            ? Icons.check_circle_outline_rounded
                            : Icons.highlight_off_rounded,
                        size: 16,
                        color: log.isTaken ? palette.success : palette.error,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          '${DateFormatter.formatMedium(log.date)} · '
                          '${log.medicationName} (${log.status.label})',
                          style: AppTypography.bodySmall.copyWith(
                            color: palette.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
          if (config.includeDoctorVisits) ...[
            const SizedBox(height: AppSpacing.lg),
            _SectionHeading(
              'Doctor Visit History (${bundle.doctorVisits.length})',
            ),
            if (bundle.doctorVisits.isEmpty)
              const _EmptyNotice('No doctor visits in the selected date range.')
            else
              ...bundle.doctorVisits.map(
                (visit) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: palette.scaffoldBackground,
                      borderRadius: AppRadius.mdAll,
                      border: Border.all(color: palette.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${visit.doctorName} · ${DateFormatter.formatMedium(visit.appointmentDate)}',
                          style: AppTypography.titleSmall,
                        ),
                        if (visit.observations.trim().isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            visit.observations,
                            style: AppTypography.bodySmall.copyWith(
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _HeaderMetric extends StatelessWidget {
  const _HeaderMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.labelSmall.copyWith(
            color: palette.onPrimaryContainer.withAlpha(200),
          ),
        ),
        Text(
          value,
          style: AppTypography.titleSmall.copyWith(
            color: palette.onPrimaryContainer,
          ),
        ),
      ],
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Text(
        title,
        style: AppTypography.titleMedium.copyWith(
          color: context.palette.primary,
        ),
      ),
    );
  }
}

class _EmptyNotice extends StatelessWidget {
  const _EmptyNotice(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: AppTypography.bodySmall.copyWith(
        color: context.palette.textSecondary,
        fontStyle: FontStyle.italic,
      ),
    );
  }
}

class _MiniCompareTile extends StatelessWidget {
  const _MiniCompareTile({required this.caption, required this.path});

  final String caption;
  final String path;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          caption,
          style: AppTypography.labelSmall.copyWith(
            color: palette.textSecondary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        AspectRatio(
          aspectRatio: 4 / 5,
          child: Container(
            decoration: BoxDecoration(
              color: palette.surfaceMuted,
              borderRadius: AppRadius.smAll,
              border: Border.all(color: palette.border),
            ),
            child: AppSessionImage(
              imagePath: path,
              fit: BoxFit.contain,
              borderRadius: AppRadius.smAll,
            ),
          ),
        ),
      ],
    );
  }
}
