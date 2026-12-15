import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_bar.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../controllers/doctor_visit_form_controller.dart';
import '../widgets/prescription_attachment_tile.dart';
import '../widgets/prescription_picker_sheet.dart';

/// Form screen for adding or editing a doctor visit record.
class DoctorVisitFormView extends GetView<DoctorVisitFormController> {
  const DoctorVisitFormView({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      appBar: HairTrackAppBar(
        title: controller.isEditing ? 'Edit Appointment' : 'New Doctor Visit',
        subtitle: 'Doctor observations and follow-up plan',
      ),
      bottomNavigationBar: Obx(
        () => Container(
          decoration: BoxDecoration(
            color: palette.surface,
            border: Border(top: BorderSide(color: palette.divider)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: AppButton(
                    label: controller.isEditing
                        ? 'Update Appointment'
                        : 'Save Appointment',
                    icon: Icons.check_circle_outline_rounded,
                    isLoading: controller.isSaving.value,
                    isFullWidth: true,
                    onPressed: controller.saveVisit,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.screenPadding,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Form(
                key: controller.formKey,
                child: Obx(() {
                  final apptDate = controller.appointmentDate.value;
                  final nextDate = controller.nextAppointmentDate.value;
                  final apptCtrl = TextEditingController(
                    text: DateFormatter.formatMedium(apptDate),
                  );
                  final nextCtrl = TextEditingController(
                    text: nextDate == null
                        ? 'Not scheduled'
                        : DateFormatter.formatMedium(nextDate),
                  );

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppCard(
                        padding: AppSpacing.cardPadding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppTextField(
                              controller: controller.doctorNameController,
                              label: 'Doctor Name *',
                              hintText: 'e.g. Dr. Maya Lin, MD',
                              textInputAction: TextInputAction.next,
                              validator: (val) =>
                                  (val == null || val.trim().isEmpty)
                                  ? 'Enter the doctor name'
                                  : null,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(
                              controller: apptCtrl,
                              label: 'Appointment Date',
                              readOnly: true,
                              prefixIcon: const Icon(
                                Icons.calendar_today_outlined,
                                size: 18,
                              ),
                              onTap: () =>
                                  _pickAppointmentDate(context, apptDate),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(
                              controller: nextCtrl,
                              label: 'Next Appointment Date (Optional)',
                              readOnly: true,
                              prefixIcon: const Icon(
                                Icons.event_outlined,
                                size: 18,
                              ),
                              suffixIcon: nextDate != null
                                  ? IconButton(
                                      tooltip: 'Clear next appointment date',
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                      ),
                                      onPressed:
                                          controller.clearNextAppointmentDate,
                                    )
                                  : null,
                              onTap: () => _pickNextDate(
                                context,
                                nextDate ??
                                    apptDate.add(const Duration(days: 30)),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppCard(
                        padding: AppSpacing.cardPadding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppTextField(
                              controller: controller.observationsController,
                              label: 'Observations',
                              hintText:
                                  'Scalp exam findings, hair density notes...',
                              maxLines: 3,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(
                              controller: controller.instructionsController,
                              label: 'Doctor Instructions',
                              hintText:
                                  'Dosage changes, follow-up guidance, tests...',
                              maxLines: 3,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(
                              controller: controller.notesController,
                              label: 'Additional Notes',
                              hintText:
                                  'Questions for next visit or personal takeaways...',
                              maxLines: 3,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _buildPrescriptionsCard(context),
                      if (controller.validationError.value != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: palette.errorContainer,
                            borderRadius: AppRadius.mdAll,
                            border: Border.all(
                              color: palette.error.withAlpha(90),
                            ),
                          ),
                          child: Text(
                            controller.validationError.value!,
                            style: AppTypography.bodySmall.copyWith(
                              color: palette.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.lg),
                    ],
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickAppointmentDate(
    BuildContext context,
    DateTime current,
  ) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      controller.setAppointmentDate(picked);
    }
  }

  Future<void> _pickNextDate(BuildContext context, DateTime current) async {
    final now = DateTime.now();
    final minDate = controller.appointmentDate.value;
    final initial = current.isBefore(minDate) ? minDate : current;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: minDate,
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      controller.setNextAppointmentDate(picked);
    }
  }

  Widget _buildPrescriptionsCard(BuildContext context) {
    final items = controller.prescriptions;

    return AppCard(
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Prescription (Image or PDF)',
                  style: AppTypography.titleMedium,
                ),
              ),
              Text(
                '${items.length} attached',
                style: AppTypography.labelMedium.copyWith(
                  color: context.palette.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          const Text(
            'Attach photos or PDF prescriptions shared by your doctor.',
            style: AppTypography.bodySmall,
          ),
          if (items.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: PrescriptionAttachmentTile(
                  attachment: item,
                  onTap: () => showPrescriptionPreviewDialog(context, item),
                  onRemove: () => controller.removePrescription(item.id),
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Attach Prescription',
            icon: Icons.attach_file_rounded,
            variant: AppButtonVariant.tonal,
            isLoading: controller.isPickingPrescription.value,
            isFullWidth: true,
            onPressed: () => _openPrescriptionSheet(context),
          ),
        ],
      ),
    );
  }

  void _openPrescriptionSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (_) => PrescriptionPickerSheet(
        onCamera: controller.pickPrescriptionFromCamera,
        onGallery: controller.pickPrescriptionFromGallery,
        onDocument: controller.pickPrescriptionFile,
        samples: DoctorVisitFormController.samplePrescriptions,
        onPickSample: controller.addSamplePrescription,
      ),
    );
  }
}
