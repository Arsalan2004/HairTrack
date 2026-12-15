import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_bar.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_photo_viewer_dialog.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../data/models/photo_category.dart';
import '../controllers/photo_session_form_controller.dart';
import '../widgets/photo_category_slot_card.dart';
import '../widgets/photo_picker_sheet.dart';

/// Screen for creating or editing a weekly hair photo session.
class PhotoSessionFormView extends GetView<PhotoSessionFormController> {
  const PhotoSessionFormView({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      appBar: HairTrackAppBar(
        title: controller.isEditing ? 'Edit Session' : 'New Photo Session',
        subtitle: 'All four photo angles are optional',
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
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: AppButton(
                    label: controller.isEditing
                        ? 'Update Session'
                        : 'Save Session',
                    icon: Icons.check_circle_outline_rounded,
                    isLoading: controller.isSaving.value,
                    isFullWidth: true,
                    onPressed: controller.saveSession,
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
              constraints: const BoxConstraints(maxWidth: 760),
              child: Obx(
                () => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildDateSection(context),
                    const SizedBox(height: AppSpacing.md),
                    _buildPhotoSlotsSection(context),
                    const SizedBox(height: AppSpacing.md),
                    _buildNotesSection(),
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
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              color: palette.error,
                              size: 18,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Text(
                                controller.validationError.value!,
                                style: AppTypography.bodySmall.copyWith(
                                  color: palette.error,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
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
    );
  }

  Widget _buildDateSection(BuildContext context) {
    final palette = context.palette;
    final date = controller.selectedDate.value;
    final dateController = TextEditingController(
      text: DateFormatter.formatMedium(date),
    );

    return AppCard(
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Session Date', style: AppTypography.titleMedium),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: palette.primaryContainer,
                  borderRadius: AppRadius.pillAll,
                ),
                child: Text(
                  'Week ${controller.computedWeekNumber}',
                  style: AppTypography.labelMedium.copyWith(
                    color: palette.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            controller: dateController,
            readOnly: true,
            hintText: 'Choose session date',
            prefixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
            suffixIcon: const Icon(Icons.arrow_drop_down_rounded),
            onTap: () => _pickDate(context, date),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoSlotsSection(BuildContext context) {
    final palette = context.palette;

    return AppCard(
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Progress Photographs',
                  style: AppTypography.titleMedium,
                ),
              ),
              Text(
                '${controller.selectedPhotoCount}/${PhotoCategory.values.length} added',
                style: AppTypography.labelMedium.copyWith(
                  color: palette.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          const Text(
            'Capture consistent lighting and angles. Incomplete sessions are allowed.',
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 560 ? 4 : 2;
              const spacing = AppSpacing.sm;
              final slotWidth =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: PhotoCategory.values.map((category) {
                  final path = controller.selectedPhotos[category];
                  return SizedBox(
                    width: slotWidth,
                    child: PhotoCategorySlotCard(
                      category: category,
                      imagePath: path,
                      isPicking: controller.pickingCategory.value == category,
                      onPick: () => _openPickerSheet(context, category),
                      onPreview: () {
                        if (path != null) {
                          _previewCategory(context, category);
                        }
                      },
                      onRemove: () => controller.removePhoto(category),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNotesSection() {
    return AppCard(
      padding: AppSpacing.cardPadding,
      child: AppTextField(
        controller: controller.notesController,
        label: 'Session Notes',
        hintText:
            'Record observations about hair density, shedding, scalp comfort, or lighting...',
        maxLines: 4,
        textInputAction: TextInputAction.newline,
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

  void _openPickerSheet(BuildContext context, PhotoCategory category) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (_) => PhotoPickerSheet(
        category: category,
        samplePaths:
            PhotoSessionFormController.sampleOptions[category] ?? const [],
        onPickSource: (source) => controller.pickFromSource(category, source),
        onPickSample: (path) => controller.selectSamplePhoto(category, path),
      ),
    );
  }

  void _previewCategory(BuildContext context, PhotoCategory category) {
    final available = PhotoCategory.values
        .where((c) => controller.selectedPhotos.containsKey(c))
        .toList();
    final items = available
        .map(
          (c) => ViewerPhotoItem(
            category: c,
            imagePath: controller.selectedPhotos[c]!,
          ),
        )
        .toList();
    final initialIndex = available.indexOf(category);

    showAppPhotoViewerDialog(
      context,
      items: items,
      initialIndex: initialIndex < 0 ? 0 : initialIndex,
      subtitle:
          'Week ${controller.computedWeekNumber} · ${DateFormatter.formatMedium(controller.selectedDate.value)}',
    );
  }
}
