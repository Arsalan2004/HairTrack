import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_confirm_dialog.dart';
import '../../../core/widgets/app_state_view.dart';
import '../../../data/models/medication_log_model.dart';
import '../controllers/medication_controller.dart';

/// Chronological medication intake history section inside the Treatment hub.
class MedicationHistorySection extends GetView<MedicationController> {
  const MedicationHistorySection({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Obx(() {
      if (controller.isLoading.value && controller.logs.isEmpty) {
        return const AppStateView.loading(
          title: 'Loading History',
          message: 'Fetching your medication logs...',
        );
      }

      if (controller.errorMessage.value != null && controller.logs.isEmpty) {
        return AppStateView.error(
          message: controller.errorMessage.value!,
          onAction: controller.loadLogs,
        );
      }

      final items = controller.filteredLogs;

      return RefreshIndicator(
        color: palette.primary,
        onRefresh: controller.loadLogs,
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
                    if (controller.logs.isNotEmpty) ...[
                      _buildAdherenceCard(context),
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: MedicationLogFilter.values.map((filter) {
                          final isSelected = controller.filter.value == filter;
                          final count = switch (filter) {
                            MedicationLogFilter.all => controller.logs.length,
                            MedicationLogFilter.taken => controller.takenCount,
                            MedicationLogFilter.missed =>
                              controller.missedCount,
                          };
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
                    ],
                    if (items.isEmpty)
                      AppCard(
                        child: AppStateView(
                          icon: Icons.fact_check_outlined,
                          title: controller.logs.isEmpty
                              ? 'No medication logs yet'
                              : 'No ${controller.filter.value.label.toLowerCase()} logs',
                          message:
                              'Log daily doses as Taken or Missed to build a clear adherence history.',
                          actionLabel: 'Log Medication',
                          onAction: controller.openNewLog,
                        ),
                      )
                    else
                      ...items.map(
                        (log) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: _MedicationLogCard(
                            log: log,
                            onEdit: () => controller.editLog(log),
                            onToggleStatus: () => controller.toggleStatus(log),
                            onDelete: () => _confirmDelete(context, log),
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

  Widget _buildAdherenceCard(BuildContext context) {
    final palette = context.palette;

    return AppCard(
      padding: AppSpacing.cardPadding,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: palette.primaryContainer,
              borderRadius: AppRadius.mdAll,
            ),
            child: Center(
              child: Text(
                '${controller.adherencePercent}%',
                style: AppTypography.titleSmall.copyWith(
                  color: palette.onPrimaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Recent Medication Adherence',
                  style: AppTypography.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  '${controller.takenCount} taken · ${controller.missedCount} missed',
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    MedicationLogModel log,
  ) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Delete medication log?',
      message:
          'Remove the ${DateFormatter.formatMedium(log.date)} entry for ${log.medicationName}?',
    );
    if (confirmed) {
      await controller.deleteLog(log);
    }
  }
}

class _MedicationLogCard extends StatelessWidget {
  const _MedicationLogCard({
    required this.log,
    required this.onEdit,
    required this.onToggleStatus,
    required this.onDelete,
  });

  final MedicationLogModel log;
  final VoidCallback onEdit;
  final VoidCallback onToggleStatus;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isTaken = log.isTaken;

    return AppCard(
      onTap: onEdit,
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
                  color: isTaken
                      ? palette.successContainer
                      : palette.errorContainer,
                  borderRadius: AppRadius.pillAll,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isTaken
                          ? Icons.check_circle_outline_rounded
                          : Icons.highlight_off_rounded,
                      size: 13,
                      color: isTaken ? palette.success : palette.error,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      log.status.label,
                      style: AppTypography.labelSmall.copyWith(
                        color: isTaken ? palette.success : palette.error,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  DateFormatter.formatMedium(log.date),
                  style: AppTypography.bodySmall.copyWith(
                    color: palette.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Medication log options',
                icon: Icon(
                  Icons.more_horiz_rounded,
                  color: palette.textSecondary,
                ),
                onSelected: (value) {
                  switch (value) {
                    case 'edit':
                      onEdit();
                    case 'toggle':
                      onToggleStatus();
                    case 'delete':
                      onDelete();
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(value: 'edit', child: Text('Edit log')),
                  PopupMenuItem(
                    value: 'toggle',
                    child: Text(
                      isTaken ? 'Mark as Missed' : 'Mark as Taken',
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      'Delete log',
                      style: TextStyle(color: palette.error),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(log.medicationName, style: AppTypography.titleMedium),
          if (log.notes.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(log.notes, style: AppTypography.bodyMedium),
          ],
        ],
      ),
    );
  }
}
