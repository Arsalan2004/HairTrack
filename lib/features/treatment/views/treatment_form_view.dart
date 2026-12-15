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
import '../controllers/treatment_form_controller.dart';

/// Form screen for adding or editing a hair-loss treatment record.
class TreatmentFormView extends GetView<TreatmentFormController> {
  const TreatmentFormView({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      appBar: HairTrackAppBar(
        title: controller.isEditing ? 'Edit Treatment' : 'New Treatment',
        subtitle: 'Medication or topical routine details',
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
                        ? 'Update Treatment'
                        : 'Save Treatment',
                    icon: Icons.check_circle_outline_rounded,
                    isLoading: controller.isSaving.value,
                    isFullWidth: true,
                    onPressed: controller.saveTreatment,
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
                child: Obx(
                  () => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppCard(
                        padding: AppSpacing.cardPadding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppTextField(
                              controller: controller.nameController,
                              label: 'Treatment Name *',
                              hintText: 'e.g. Topical Minoxidil 5%',
                              textInputAction: TextInputAction.next,
                              validator: (val) =>
                                  (val == null || val.trim().isEmpty)
                                      ? 'Enter a treatment name'
                                      : null,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(
                              controller: controller.dosageController,
                              label: 'Dosage *',
                              hintText: 'e.g. 1 mL or 1 mg',
                              textInputAction: TextInputAction.next,
                              validator: (val) =>
                                  (val == null || val.trim().isEmpty)
                                      ? 'Enter the dosage'
                                      : null,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(
                              controller: controller.frequencyController,
                              label: 'Frequency *',
                              hintText: 'e.g. Twice daily',
                              textInputAction: TextInputAction.next,
                              validator: (val) =>
                                  (val == null || val.trim().isEmpty)
                                      ? 'Enter the frequency'
                                      : null,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _buildScheduleCard(context),
                      const SizedBox(height: AppSpacing.md),
                      AppCard(
                        padding: AppSpacing.cardPadding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppTextField(
                              controller: controller.instructionsController,
                              label: 'Doctor Instructions',
                              hintText:
                                  'Application directions, timing, or precautions...',
                              maxLines: 3,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(
                              controller: controller.notesController,
                              label: 'Personal Notes',
                              hintText:
                                  'Comfort, side effects, or routine reminders...',
                              maxLines: 3,
                            ),
                          ],
                        ),
                      ),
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
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScheduleCard(BuildContext context) {
    final start = controller.startDate.value;
    final end = controller.endDate.value;

    final startCtrl = TextEditingController(
      text: DateFormatter.formatMedium(start),
    );
    final endCtrl = TextEditingController(
      text: end == null ? 'Ongoing (No end date)' : DateFormatter.formatMedium(end),
    );

    return AppCard(
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Schedule Dates', style: AppTypography.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            controller: startCtrl,
            label: 'Start Date',
            readOnly: true,
            prefixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
            onTap: () => _pickStartDate(context, start),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: endCtrl,
            label: 'End Date (Optional)',
            readOnly: true,
            prefixIcon: const Icon(Icons.event_outlined, size: 18),
            suffixIcon: end != null
                ? IconButton(
                    tooltip: 'Clear end date',
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: controller.clearEndDate,
                  )
                : null,
            onTap: () => _pickEndDate(context, end ?? start),
          ),
        ],
      ),
    );
  }

  Future<void> _pickStartDate(BuildContext context, DateTime current) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      controller.setStartDate(picked);
    }
  }

  Future<void> _pickEndDate(BuildContext context, DateTime current) async {
    final now = DateTime.now();
    final start = controller.startDate.value;
    final initial = current.isBefore(start) ? start : current;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: start,
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      controller.setEndDate(picked);
    }
  }
}
