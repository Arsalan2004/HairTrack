import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_confirm_dialog.dart';
import '../../../core/widgets/app_state_view.dart';
import '../../../data/models/treatment_model.dart';
import '../controllers/treatment_controller.dart';

/// Displays active and completed treatments inside the Treatment hub.
class TreatmentListSection extends GetView<TreatmentController> {
  const TreatmentListSection({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Obx(() {
      if (controller.isLoading.value && controller.treatments.isEmpty) {
        return const AppStateView.loading(
          title: 'Loading Treatments',
          message: 'Gathering your treatment records...',
        );
      }

      if (controller.errorMessage.value != null &&
          controller.treatments.isEmpty) {
        return AppStateView.error(
          message: controller.errorMessage.value!,
          onAction: controller.loadTreatments,
        );
      }

      final items = controller.filteredTreatments;

      return RefreshIndicator(
        color: palette.primary,
        onRefresh: controller.loadTreatments,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            96,
          ),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: TreatmentFilter.values.map((filter) {
                        final isSelected = controller.filter.value == filter;
                        final count = controller.countForFilter(filter);
                        return ChoiceChip(
                          selected: isSelected,
                          showCheckmark: false,
                          label: Text('${filter.label} ($count)'),
                          onSelected: (_) => controller.setFilter(filter),
                          backgroundColor: palette.surface,
                          selectedColor: palette.primaryContainer,
                          side: BorderSide(
                            color: isSelected
                                ? palette.primary
                                : palette.border,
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
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (items.isEmpty)
                      AppCard(
                        child: AppStateView(
                          icon: Icons.medical_services_outlined,
                          title: switch (controller.filter.value) {
                            TreatmentFilter.active => 'No active treatments',
                            TreatmentFilter.completed =>
                              'No completed treatments',
                            TreatmentFilter.all => 'No treatments recorded',
                          },
                          message:
                              'Add your prescribed or topical hair treatments to track dosage, instructions, and timelines.',
                          actionLabel: 'Add Treatment',
                          onAction: controller.openNewTreatment,
                        ),
                      )
                    else
                      ...items.map(
                        (treatment) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: _TreatmentCard(
                            treatment: treatment,
                            onTap: () =>
                                controller.openTreatmentDetail(treatment),
                            onEdit: () => controller.editTreatment(treatment),
                            onMarkCompleted: () =>
                                controller.markCompleted(treatment),
                            onDelete: () => _confirmDelete(context, treatment),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Future<void> _confirmDelete(
    BuildContext context,
    TreatmentModel treatment,
  ) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Delete ${treatment.name}?',
      message: 'This removes this treatment record from your local list.',
    );
    if (confirmed) {
      await controller.deleteTreatment(treatment);
    }
  }
}

class _TreatmentCard extends StatelessWidget {
  const _TreatmentCard({
    required this.treatment,
    required this.onTap,
    required this.onEdit,
    required this.onMarkCompleted,
    required this.onDelete,
  });

  final TreatmentModel treatment;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onMarkCompleted;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isActive = treatment.isActiveAt();
    final dateRange = treatment.endDate == null
        ? 'Started ${DateFormatter.formatMedium(treatment.startDate)} · Ongoing'
        : '${DateFormatter.formatMedium(treatment.startDate)} – '
            '${DateFormatter.formatMedium(treatment.endDate!)}';

    return AppCard(
      onTap: onTap,
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: isActive
                      ? palette.successContainer
                      : palette.surfaceVariant,
                  borderRadius: AppRadius.pillAll,
                ),
                child: Text(
                  isActive ? 'Active' : 'Completed',
                  style: AppTypography.labelSmall.copyWith(
                    color: isActive ? palette.success : palette.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  dateRange,
                  style: AppTypography.bodySmall.copyWith(
                    color: palette.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Treatment options',
                icon: Icon(
                  Icons.more_horiz_rounded,
                  color: palette.textSecondary,
                ),
                onSelected: (value) {
                  switch (value) {
                    case 'view':
                      onTap();
                    case 'edit':
                      onEdit();
                    case 'complete':
                      onMarkCompleted();
                    case 'delete':
                      onDelete();
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'view',
                    child: Text('View details'),
                  ),
                  const PopupMenuItem(
                    value: 'edit',
                    child: Text('Edit treatment'),
                  ),
                  if (isActive)
                    const PopupMenuItem(
                      value: 'complete',
                      child: Text('Mark completed'),
                    ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      'Delete treatment',
                      style: TextStyle(color: palette.error),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(treatment.name, style: AppTypography.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              _InfoChip(
                icon: Icons.medication_outlined,
                label: treatment.dosage,
              ),
              _InfoChip(
                icon: Icons.schedule_rounded,
                label: treatment.frequency,
              ),
            ],
          ),
          if (treatment.doctorInstructions.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              treatment.doctorInstructions,
              style: AppTypography.bodyMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: palette.surfaceMuted,
        borderRadius: AppRadius.pillAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: palette.primary),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTypography.labelMedium.copyWith(
              color: palette.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
