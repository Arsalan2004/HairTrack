import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_bar.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_confirm_dialog.dart';
import '../../../core/widgets/app_state_view.dart';
import '../../../data/models/doctor_visit_model.dart';
import '../controllers/doctor_visit_detail_controller.dart';
import '../widgets/prescription_attachment_tile.dart';

/// Detailed view of a doctor appointment including observations and instructions.
class DoctorVisitDetailView extends GetView<DoctorVisitDetailController> {
  const DoctorVisitDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final item = controller.visit.value;
      if (item == null) {
        return const Scaffold(
          appBar: HairTrackAppBar(title: 'Appointment Details'),
          body: AppStateView(
            icon: Icons.medical_information_outlined,
            title: 'Appointment unavailable',
            message: 'This appointment record could not be found.',
          ),
        );
      }

      return Scaffold(
        appBar: HairTrackAppBar(
          title: 'Appointment Details',
          subtitle: DateFormatter.formatMedium(item.appointmentDate),
          actions: [
            IconButton(
              tooltip: 'Edit appointment',
              icon: const Icon(Icons.edit_outlined),
              onPressed: controller.editVisit,
            ),
            IconButton(
              tooltip: 'Delete appointment',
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
                          Text(
                            item.doctorName,
                            style: AppTypography.headlineSmall,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _VisitFieldRow(
                            label: 'Visit Date',
                            value: DateFormatter.formatMedium(
                              item.appointmentDate,
                            ),
                          ),
                          const Divider(height: AppSpacing.lg),
                          _VisitFieldRow(
                            label: 'Next Visit',
                            value: item.nextAppointmentDate == null
                                ? 'Not scheduled'
                                : DateFormatter.formatMedium(
                                    item.nextAppointmentDate!,
                                  ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _VisitTextSectionCard(
                      title: 'Observations',
                      content: item.observations,
                      emptyFallback: 'No observations recorded.',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _VisitTextSectionCard(
                      title: 'Doctor Instructions',
                      content: item.doctorInstructions,
                      emptyFallback: 'No instructions recorded.',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _VisitTextSectionCard(
                      title: 'Additional Notes',
                      content: item.notes,
                      emptyFallback: 'No additional notes recorded.',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _PrescriptionsDetailCard(prescriptions: item.prescriptions),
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
    DoctorVisitModel visit,
  ) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Delete appointment record?',
      message:
          'Remove the ${DateFormatter.formatMedium(visit.appointmentDate)} appointment with ${visit.doctorName}?',
    );
    if (confirmed) {
      await controller.deleteVisit();
    }
  }
}

class _VisitFieldRow extends StatelessWidget {
  const _VisitFieldRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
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

class _VisitTextSectionCard extends StatelessWidget {
  const _VisitTextSectionCard({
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

class _PrescriptionsDetailCard extends StatelessWidget {
  const _PrescriptionsDetailCard({required this.prescriptions});

  final List<PrescriptionAttachment> prescriptions;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Doctor Prescriptions (${prescriptions.length})',
            style: AppTypography.titleMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          if (prescriptions.isEmpty)
            Text(
              'No prescription image or PDF attached for this visit.',
              style: AppTypography.bodyMedium.copyWith(
                color: context.palette.textTertiary,
                fontStyle: FontStyle.italic,
              ),
            )
          else
            ...prescriptions.map(
              (item) => Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: PrescriptionAttachmentTile(
                  attachment: item,
                  onTap: () => showPrescriptionPreviewDialog(context, item),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
