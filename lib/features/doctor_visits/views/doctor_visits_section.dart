import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_confirm_dialog.dart';
import '../../../core/widgets/app_state_view.dart';
import '../../../data/models/doctor_visit_model.dart';
import '../controllers/doctor_visits_controller.dart';

/// Chronological doctor appointment listing inside the Treatment hub.
class DoctorVisitsSection extends GetView<DoctorVisitsController> {
  const DoctorVisitsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.visits.isEmpty) {
        return const AppStateView.loading(
          title: 'Loading Visits',
          message: 'Fetching your doctor appointment records...',
        );
      }

      if (controller.errorMessage.value != null && controller.visits.isEmpty) {
        return AppStateView.error(
          message: controller.errorMessage.value!,
          onAction: controller.loadVisits,
        );
      }

      final upcoming = controller.upcomingFollowUpVisit;

      return RefreshIndicator(
        color: context.palette.primary,
        onRefresh: controller.loadVisits,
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
                    if (upcoming != null &&
                        upcoming.nextAppointmentDate != null) ...[
                      _UpcomingFollowUpBanner(visit: upcoming),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    if (controller.visits.isEmpty)
                      AppCard(
                        child: AppStateView(
                          icon: Icons.medical_information_outlined,
                          title: 'No doctor visits recorded',
                          message:
                              'Keep a record of dermatologist consultations, observations, and follow-up instructions.',
                          actionLabel: 'Add Doctor Visit',
                          onAction: controller.openNewVisit,
                        ),
                      )
                    else
                      ...controller.visits.map(
                        (visit) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: _DoctorVisitCard(
                            visit: visit,
                            onTap: () => controller.openVisitDetail(visit),
                            onEdit: () => controller.editVisit(visit),
                            onDelete: () => _confirmDelete(context, visit),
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
    DoctorVisitModel visit,
  ) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Delete appointment record?',
      message:
          'Remove the ${DateFormatter.formatMedium(visit.appointmentDate)} appointment with ${visit.doctorName}?',
    );
    if (confirmed) {
      await controller.deleteVisit(visit);
    }
  }
}

class _UpcomingFollowUpBanner extends StatelessWidget {
  const _UpcomingFollowUpBanner({required this.visit});

  final DoctorVisitModel visit;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final nextDate = visit.nextAppointmentDate!;

    return AppCard(
      backgroundColor: palette.primaryContainer,
      borderColor: palette.primary.withAlpha(80),
      showShadow: false,
      padding: AppSpacing.cardPadding,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: AppRadius.mdAll,
            ),
            child: Icon(Icons.event_available_rounded, color: palette.primary),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Next Follow-up · ${DateFormatter.formatRelativeDay(nextDate)}',
                  style: AppTypography.titleSmall.copyWith(
                    color: palette.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${DateFormatter.formatMedium(nextDate)} with ${visit.doctorName}',
                  style: AppTypography.bodySmall.copyWith(
                    color: palette.onPrimaryContainer,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DoctorVisitCard extends StatelessWidget {
  const _DoctorVisitCard({
    required this.visit,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final DoctorVisitModel visit;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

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
                  color: palette.secondaryContainer,
                  borderRadius: AppRadius.pillAll,
                ),
                child: Text(
                  DateFormatter.formatMedium(visit.appointmentDate),
                  style: AppTypography.labelSmall.copyWith(
                    color: palette.onSecondaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              const Spacer(),
              PopupMenuButton<String>(
                tooltip: 'Appointment options',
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
                    child: Text('Edit appointment'),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      'Delete appointment',
                      style: TextStyle(color: palette.error),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(visit.doctorName, style: AppTypography.titleLarge),
          if (visit.observations.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              visit.observations,
              style: AppTypography.bodyMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (visit.prescriptions.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Icon(
                  Icons.attach_file_rounded,
                  size: 15,
                  color: palette.secondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${visit.prescriptions.length} '
                    '${visit.prescriptions.length == 1 ? 'prescription' : 'prescriptions'} attached',
                    style: AppTypography.labelMedium.copyWith(
                      color: palette.secondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (visit.nextAppointmentDate != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Icon(
                  Icons.event_repeat_rounded,
                  size: 15,
                  color: palette.primary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Next visit: ${DateFormatter.formatMedium(visit.nextAppointmentDate!)}',
                    style: AppTypography.labelMedium.copyWith(
                      color: palette.primary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
