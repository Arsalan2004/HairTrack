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
import '../../../data/models/medication_log_model.dart';
import '../controllers/medication_form_controller.dart';

/// Form screen for adding or editing a medication intake entry.
class MedicationFormView extends GetView<MedicationFormController> {
  const MedicationFormView({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      appBar: HairTrackAppBar(
        title: controller.isEditing ? 'Edit Medication Log' : 'Log Medication',
        subtitle: 'Record taken or missed doses',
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
                    label: controller.isEditing ? 'Update Log' : 'Save Log',
                    icon: Icons.check_circle_outline_rounded,
                    isLoading: controller.isSaving.value,
                    isFullWidth: true,
                    onPressed: controller.saveLog,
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
                  final date = controller.selectedDate.value;
                  final dateCtrl = TextEditingController(
                    text: DateFormatter.formatMedium(date),
                  );

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppCard(
                        padding: AppSpacing.cardPadding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppTextField(
                              controller: controller.medicationNameController,
                              label: 'Medication Name *',
                              hintText: 'e.g. Oral Finasteride',
                              validator: (val) =>
                                  (val == null || val.trim().isEmpty)
                                  ? 'Enter a medication name'
                                  : null,
                            ),
                            if (controller.suggestedMedications.isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.sm),
                              const Text(
                                'Quick select from treatments',
                                style: AppTypography.labelSmall,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Wrap(
                                spacing: AppSpacing.xs,
                                runSpacing: AppSpacing.xs,
                                children: controller.suggestedMedications
                                    .map(
                                      (name) => ActionChip(
                                        label: Text(name),
                                        backgroundColor: palette.surfaceMuted,
                                        onPressed: () =>
                                            controller.applySuggestion(name),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppCard(
                        padding: AppSpacing.cardPadding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppTextField(
                              controller: dateCtrl,
                              label: 'Date',
                              readOnly: true,
                              prefixIcon: const Icon(
                                Icons.calendar_today_outlined,
                                size: 18,
                              ),
                              onTap: () => _pickDate(context, date),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            const Text(
                              'Status',
                              style: AppTypography.labelMedium,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Row(
                              children: MedicationStatus.values.map((item) {
                                final isSelected =
                                    controller.status.value == item;
                                final isTaken = item == MedicationStatus.taken;
                                final activeBg = isTaken
                                    ? palette.successContainer
                                    : palette.errorContainer;
                                final activeFg = isTaken
                                    ? palette.success
                                    : palette.error;

                                return Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                      right: item == MedicationStatus.taken
                                          ? AppSpacing.xs
                                          : 0,
                                      left: item == MedicationStatus.missed
                                          ? AppSpacing.xs
                                          : 0,
                                    ),
                                    child: InkWell(
                                      onTap: () =>
                                          controller.updateStatus(item),
                                      borderRadius: AppRadius.mdAll,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: AppSpacing.sm,
                                          horizontal: AppSpacing.sm,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? activeBg
                                              : palette.scaffoldBackground,
                                          borderRadius: AppRadius.mdAll,
                                          border: Border.all(
                                            color: isSelected
                                                ? activeFg
                                                : palette.border,
                                            width: isSelected ? 1.5 : 1,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              isTaken
                                                  ? Icons
                                                        .check_circle_outline_rounded
                                                  : Icons.highlight_off_rounded,
                                              size: 18,
                                              color: isSelected
                                                  ? activeFg
                                                  : palette.textSecondary,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              item.label,
                                              style: AppTypography.labelLarge
                                                  .copyWith(
                                                    color: isSelected
                                                        ? activeFg
                                                        : palette.textSecondary,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppCard(
                        padding: AppSpacing.cardPadding,
                        child: AppTextField(
                          controller: controller.notesController,
                          label: 'Additional Notes',
                          hintText:
                              'Timing, missed reason, or scalp/side-effect notes...',
                          maxLines: 3,
                        ),
                      ),
                      if (controller.validationError.value != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          controller.validationError.value!,
                          style: AppTypography.bodySmall.copyWith(
                            color: palette.error,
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

  Future<void> _pickDate(BuildContext context, DateTime current) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 1),
    );
    if (picked != null) {
      controller.updateDate(picked);
    }
  }
}
