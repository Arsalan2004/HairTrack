import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../models/report_models.dart';

/// Card allowing the user to configure report title, date range, and sections.
class ReportConfigurationCard extends StatelessWidget {
  const ReportConfigurationCard({
    super.key,
    required this.titleController,
    required this.preset,
    required this.startDate,
    required this.endDate,
    required this.includePhotos,
    required this.includeComparisons,
    required this.includeTreatments,
    required this.includeMedications,
    required this.includeDoctorVisits,
    required this.onPresetSelected,
    required this.onPickStartDate,
    required this.onPickEndDate,
    required this.onTogglePhotos,
    required this.onToggleComparisons,
    required this.onToggleTreatments,
    required this.onToggleMedications,
    required this.onToggleDoctorVisits,
  });

  final TextEditingController titleController;
  final ReportRangePreset preset;
  final DateTime startDate;
  final DateTime endDate;
  final bool includePhotos;
  final bool includeComparisons;
  final bool includeTreatments;
  final bool includeMedications;
  final bool includeDoctorVisits;
  final ValueChanged<ReportRangePreset> onPresetSelected;
  final VoidCallback onPickStartDate;
  final VoidCallback onPickEndDate;
  final ValueChanged<bool> onTogglePhotos;
  final ValueChanged<bool> onToggleComparisons;
  final ValueChanged<bool> onToggleTreatments;
  final ValueChanged<bool> onToggleMedications;
  final ValueChanged<bool> onToggleDoctorVisits;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final startCtrl = TextEditingController(
      text: DateFormatter.formatMedium(startDate),
    );
    final endCtrl = TextEditingController(
      text: DateFormatter.formatMedium(endDate),
    );

    return AppCard(
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Configure Report', style: AppTypography.titleLarge),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Select date window and sections for your doctor appointment report.',
            style: AppTypography.bodySmall.copyWith(
              color: palette.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: titleController,
            label: 'Report Title',
            hintText: 'HairTrack Progress Report',
          ),
          const SizedBox(height: AppSpacing.md),
          const Text('Date Range', style: AppTypography.labelMedium),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: ReportRangePreset.values
                .where((item) => item != ReportRangePreset.custom)
                .map((item) {
                  final isSelected = preset == item;
                  return ChoiceChip(
                    selected: isSelected,
                    showCheckmark: false,
                    label: Text(item.label),
                    onSelected: (_) => onPresetSelected(item),
                    backgroundColor: palette.surfaceMuted,
                    selectedColor: palette.primaryContainer,
                    side: BorderSide(
                      color: isSelected ? palette.primary : palette.border,
                    ),
                    labelStyle: AppTypography.labelMedium.copyWith(
                      color: isSelected
                          ? palette.onPrimaryContainer
                          : palette.textPrimary,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  );
                })
                .toList(),
          ),
          const SizedBox(height: AppSpacing.sm),
          LayoutBuilder(
            builder: (context, constraints) {
              final stack = constraints.maxWidth < 400;
              final fromField = AppTextField(
                controller: startCtrl,
                label: 'From',
                readOnly: true,
                prefixIcon: const Icon(Icons.calendar_today_outlined, size: 16),
                onTap: onPickStartDate,
              );
              final toField = AppTextField(
                controller: endCtrl,
                label: 'To',
                readOnly: true,
                prefixIcon: const Icon(Icons.event_outlined, size: 16),
                onTap: onPickEndDate,
              );

              if (stack) {
                return Column(
                  children: [
                    fromField,
                    const SizedBox(height: AppSpacing.sm),
                    toField,
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: fromField),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: toField),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          const Text('Include Sections', style: AppTypography.labelMedium),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              _SectionToggleChip(
                label: 'Photos & Notes',
                selected: includePhotos,
                onChanged: onTogglePhotos,
              ),
              _SectionToggleChip(
                label: 'Comparisons',
                selected: includeComparisons,
                onChanged: onToggleComparisons,
              ),
              _SectionToggleChip(
                label: 'Treatments',
                selected: includeTreatments,
                onChanged: onToggleTreatments,
              ),
              _SectionToggleChip(
                label: 'Medications',
                selected: includeMedications,
                onChanged: onToggleMedications,
              ),
              _SectionToggleChip(
                label: 'Doctor Visits',
                selected: includeDoctorVisits,
                onChanged: onToggleDoctorVisits,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionToggleChip extends StatelessWidget {
  const _SectionToggleChip({
    required this.label,
    required this.selected,
    required this.onChanged,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return FilterChip(
      selected: selected,
      label: Text(label),
      onSelected: onChanged,
      selectedColor: palette.primaryContainer,
      backgroundColor: palette.surfaceMuted,
      checkmarkColor: palette.primary,
      side: BorderSide(color: selected ? palette.primary : palette.border),
      labelStyle: AppTypography.labelMedium.copyWith(
        color: selected ? palette.onPrimaryContainer : palette.textSecondary,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      ),
    );
  }
}
