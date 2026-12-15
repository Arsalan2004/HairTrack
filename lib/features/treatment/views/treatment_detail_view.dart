import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_bar.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_confirm_dialog.dart';
import '../../../core/widgets/app_state_view.dart';
import '../../../data/models/treatment_model.dart';
import '../controllers/treatment_detail_controller.dart';

/// Detailed view of a treatment plan showing schedule, instructions, and notes.
class TreatmentDetailView extends GetView<TreatmentDetailController> {
  const TreatmentDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final item = controller.treatment.value;
      if (item == null) {
        return const Scaffold(
          appBar: HairTrackAppBar(title: 'Treatment Details'),
          body: AppStateView(
            icon: Icons.medical_services_outlined,
            title: 'Treatment unavailable',
            message: 'This treatment record could not be found.',
          ),
        );
      }

      final isActive = item.isActiveAt();

      return Scaffold(
        appBar: HairTrackAppBar(
          title: 'Treatment Details',
          subtitle: isActive ? 'Active Regimen' : 'Completed Regimen',
          actions: [
            IconButton(
              tooltip: 'Edit treatment',
              icon: const Icon(Icons.edit_outlined),
              onPressed: controller.editTreatment,
            ),
            IconButton(
              tooltip: 'Delete treatment',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () => _confirmDelete(context, item),
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: AppSpacing.screenPadding,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppCard(
                      padding: AppSpacing.cardPaddingLarge,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? context.palette.successContainer
                                  : context.palette.surfaceVariant,
                              borderRadius: AppRadius.pillAll,
                            ),
                            child: Text(
                              isActive ? 'Active' : 'Completed',
                              style: AppTypography.labelMedium.copyWith(
                                color: isActive
                                    ? context.palette.success
                                    : context.palette.textSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(item.name, style: AppTypography.headlineSmall),
                          const SizedBox(height: AppSpacing.md),
                          _DetailFieldRow(label: 'Dosage', value: item.dosage),
                          const Divider(height: AppSpacing.lg),
                          _DetailFieldRow(
                            label: 'Frequency',
                            value: item.frequency,
                          ),
                          const Divider(height: AppSpacing.lg),
                          _DetailFieldRow(
                            label: 'Start Date',
                            value: DateFormatter.formatMedium(item.startDate),
                          ),
                          const Divider(height: AppSpacing.lg),
                          _DetailFieldRow(
                            label: 'End Date',
                            value: item.endDate == null
                                ? 'Ongoing'
                                : DateFormatter.formatMedium(item.endDate!),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _TextSectionCard(
                      title: 'Doctor Instructions',
                      content: item.doctorInstructions,
                      emptyFallback: 'No doctor instructions added.',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _TextSectionCard(
                      title: 'Personal Notes',
                      content: item.personalNotes,
                      emptyFallback: 'No personal notes added.',
                    ),
                    if (isActive) ...[
                      const SizedBox(height: AppSpacing.lg),
                      AppButton(
                        label: 'Mark as Completed',
                        icon: Icons.check_circle_outline_rounded,
                        variant: AppButtonVariant.outlined,
                        isFullWidth: true,
                        onPressed: controller.markCompleted,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    });
  }

  Future<void> _confirmDelete(
    BuildContext context,
    TreatmentModel item,
  ) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Delete ${item.name}?',
      message: 'This removes this treatment record from your local list.',
    );
    if (confirmed) {
      await controller.deleteTreatment();
    }
  }
}

class _DetailFieldRow extends StatelessWidget {
  const _DetailFieldRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 112,
          child: Text(label, style: AppTypography.bodyMedium),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTypography.titleSmall,
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}

class _TextSectionCard extends StatelessWidget {
  const _TextSectionCard({
    required this.title,
    required this.content,
    required this.emptyFallback,
  });

  final String title;
  final String content;
  final String emptyFallback;

  @override
  Widget build(BuildContext context) {
    final hasContent = content.trim().isNotEmpty;
    return AppCard(
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            hasContent ? content : emptyFallback,
            style: hasContent
                ? AppTypography.bodyLarge
                : AppTypography.bodyMedium.copyWith(
                    color: context.palette.textTertiary,
                    fontStyle: FontStyle.italic,
                  ),
          ),
        ],
      ),
    );
  }
}
