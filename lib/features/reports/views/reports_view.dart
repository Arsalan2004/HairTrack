import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_bar.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_state_view.dart';
import '../controllers/reports_controller.dart';
import '../widgets/report_configuration_card.dart';
import '../widgets/report_visual_preview.dart';

/// Reports tab for configuring, previewing, sharing, saving, and printing PDFs.
class ReportsView extends GetView<ReportsController> {
  const ReportsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: HairTrackAppBar(
        title: 'Reports',
        subtitle: 'Doctor Appointment PDFs',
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
          if (controller.isLoading.value && controller.bundle == null) {
            return const AppStateView.loading(
              title: 'Preparing Reports',
              message: 'Gathering your tracking history...',
            );
          }

          if (controller.errorMessage.value != null &&
              controller.bundle == null) {
            return AppStateView.error(
              message: controller.errorMessage.value!,
              onAction: controller.loadReportData,
            );
          }

          final activeBundle = controller.bundle;
          if (activeBundle == null) {
            return const AppStateView(
              icon: Icons.description_outlined,
              title: 'Report unavailable',
              message: 'Could not prepare local report data.',
            );
          }

          return RefreshIndicator(
            color: context.palette.primary,
            onRefresh: () => controller.loadReportData(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: AppSpacing.screenPadding,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 820),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ReportConfigurationCard(
                        titleController: controller.titleController,
                        preset: controller.preset.value,
                        startDate: controller.startDate.value,
                        endDate: controller.endDate.value,
                        includePhotos: controller.includePhotos.value,
                        includeComparisons: controller.includeComparisons.value,
                        includeTreatments: controller.includeTreatments.value,
                        includeMedications: controller.includeMedications.value,
                        includeDoctorVisits:
                            controller.includeDoctorVisits.value,
                        onPresetSelected: controller.selectPreset,
                        onPickStartDate: () => _pickStartDate(context),
                        onPickEndDate: () => _pickEndDate(context),
                        onTogglePhotos: (v) =>
                            controller.includePhotos.value = v,
                        onToggleComparisons: (v) =>
                            controller.includeComparisons.value = v,
                        onToggleTreatments: (v) =>
                            controller.includeTreatments.value = v,
                        onToggleMedications: (v) =>
                            controller.includeMedications.value = v,
                        onToggleDoctorVisits: (v) =>
                            controller.includeDoctorVisits.value = v,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _buildExportActionsCard(),
                      const SizedBox(height: AppSpacing.md),
                      ReportVisualPreview(bundle: activeBundle),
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

  Widget _buildExportActionsCard() {
    final busy = controller.isGeneratingPdf.value;
    return AppCard(
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Export PDF Report', style: AppTypography.titleMedium),
          const SizedBox(height: AppSpacing.xxs),
          const Text(
            'Generated locally on your device using your selected date range.',
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Preview PDF',
            icon: Icons.picture_as_pdf_outlined,
            isLoading: busy,
            isFullWidth: true,
            onPressed: busy ? null : controller.openPdfPreview,
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              _ExportChipButton(
                icon: Icons.share_outlined,
                label: 'Share',
                onTap: busy ? null : controller.shareReport,
              ),
              _ExportChipButton(
                icon: Icons.save_alt_rounded,
                label: 'Save',
                onTap: busy ? null : controller.saveReport,
              ),
              _ExportChipButton(
                icon: Icons.print_outlined,
                label: 'Print',
                onTap: busy ? null : controller.printReport,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pickStartDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: controller.startDate.value,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 1),
    );
    if (picked != null) {
      controller.setCustomStartDate(picked);
    }
  }

  Future<void> _pickEndDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: controller.endDate.value,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 1),
    );
    if (picked != null) {
      controller.setCustomEndDate(picked);
    }
  }
}

class _ExportChipButton extends StatelessWidget {
  const _ExportChipButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 17),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 42),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
      ),
    );
  }
}
