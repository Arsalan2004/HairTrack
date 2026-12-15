import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_bar.dart';
import '../../doctor_visits/controllers/doctor_visits_controller.dart';
import '../../doctor_visits/views/doctor_visits_section.dart';
import '../../medication/controllers/medication_controller.dart';
import '../../medication/views/medication_history_section.dart';
import '../controllers/treatment_controller.dart';
import 'treatment_list_section.dart';

/// Main Treatment tab hosting Treatment Plans, Medication History, and Doctor Visits.
class TreatmentView extends GetView<TreatmentController> {
  const TreatmentView({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final medicationController = Get.find<MedicationController>();
    final visitsController = Get.find<DoctorVisitsController>();

    return Obx(() {
      final active = controller.activeSection.value;

      final subtitle = switch (active) {
        TreatmentHubSection.treatments => 'Active & Completed Regimens',
        TreatmentHubSection.medications => 'Chronological Medication History',
        TreatmentHubSection.visits => 'Doctor Appointments & Notes',
      };

      final fabIcon = switch (active) {
        TreatmentHubSection.treatments => Icons.add_rounded,
        TreatmentHubSection.medications => Icons.fact_check_outlined,
        TreatmentHubSection.visits => Icons.event_note_outlined,
      };

      final fabLabel = switch (active) {
        TreatmentHubSection.treatments => 'New Treatment',
        TreatmentHubSection.medications => 'Log Medication',
        TreatmentHubSection.visits => 'New Visit',
      };

      return Scaffold(
        appBar: HairTrackAppBar(
          title: 'Treatment',
          subtitle: subtitle,
          actions: [
            IconButton(
              tooltip: 'Settings',
              icon: const Icon(Icons.settings_outlined),
              onPressed: controller.openSettings,
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          heroTag: 'treatment_fab',
          onPressed: switch (active) {
            TreatmentHubSection.treatments => controller.openNewTreatment,
            TreatmentHubSection.medications => medicationController.openNewLog,
            TreatmentHubSection.visits => visitsController.openNewVisit,
          },
          backgroundColor: palette.primary,
          foregroundColor: palette.onPrimary,
          icon: Icon(fabIcon),
          label: Text(fabLabel),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.md,
                  AppSpacing.xs,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: _SectionSegmentedBar(
                      selected: active,
                      onChanged: controller.setSection,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: switch (active) {
                  TreatmentHubSection.treatments =>
                    const TreatmentListSection(),
                  TreatmentHubSection.medications =>
                    const MedicationHistorySection(),
                  TreatmentHubSection.visits => const DoctorVisitsSection(),
                },
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _SectionSegmentedBar extends StatelessWidget {
  const _SectionSegmentedBar({required this.selected, required this.onChanged});

  final TreatmentHubSection selected;
  final ValueChanged<TreatmentHubSection> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.surfaceMuted,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: TreatmentHubSection.values.map((section) {
          final isSelected = section == selected;
          final icon = switch (section) {
            TreatmentHubSection.treatments => Icons.medical_services_outlined,
            TreatmentHubSection.medications => Icons.fact_check_outlined,
            TreatmentHubSection.visits => Icons.medical_information_outlined,
          };

          return Expanded(
            child: InkWell(
              onTap: () => onChanged(section),
              borderRadius: AppRadius.smAll,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: AppSpacing.xs + 2,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? palette.surface : Colors.transparent,
                  borderRadius: AppRadius.smAll,
                  boxShadow: (isSelected && !isDark) ? AppShadows.soft : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icon,
                      size: 16,
                      color: isSelected
                          ? palette.primary
                          : palette.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        section.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelMedium.copyWith(
                          color: isSelected
                              ? palette.primary
                              : palette.textSecondary,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
