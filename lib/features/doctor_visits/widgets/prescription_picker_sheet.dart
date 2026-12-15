import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../data/models/doctor_visit_model.dart';

/// Scroll-safe bottom sheet for attaching an image or PDF prescription locally.
class PrescriptionPickerSheet extends StatelessWidget {
  const PrescriptionPickerSheet({
    super.key,
    required this.onCamera,
    required this.onGallery,
    required this.onDocument,
    required this.samples,
    required this.onPickSample,
  });

  final VoidCallback onCamera;
  final VoidCallback onGallery;
  final VoidCallback onDocument;
  final List<PrescriptionAttachment> samples;
  final ValueChanged<PrescriptionAttachment> onPickSample;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: palette.borderStrong,
                  borderRadius: AppRadius.pillAll,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const Text('Attach Prescription', style: AppTypography.titleLarge),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Upload an image or PDF shared by your doctor (stored locally).',
              style: AppTypography.bodySmall.copyWith(
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: palette.primaryContainer,
                  borderRadius: AppRadius.mdAll,
                ),
                child: Icon(
                  Icons.camera_alt_outlined,
                  color: palette.primary,
                ),
              ),
              title: const Text(
                'Take Photo of Prescription',
                style: AppTypography.titleSmall,
              ),
              subtitle: const Text(
                'Capture using your camera',
                style: AppTypography.bodySmall,
              ),
              onTap: () {
                Navigator.of(context).pop();
                onCamera();
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: palette.secondaryContainer,
                  borderRadius: AppRadius.mdAll,
                ),
                child: Icon(
                  Icons.photo_library_outlined,
                  color: palette.secondary,
                ),
              ),
              title: const Text(
                'Choose Image from Gallery',
                style: AppTypography.titleSmall,
              ),
              subtitle: const Text(
                'Select a saved prescription photo',
                style: AppTypography.bodySmall,
              ),
              onTap: () {
                Navigator.of(context).pop();
                onGallery();
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: palette.infoContainer,
                  borderRadius: AppRadius.mdAll,
                ),
                child: Icon(
                  Icons.upload_file_outlined,
                  color: palette.info,
                ),
              ),
              title: const Text(
                'Browse PDF or Image File',
                style: AppTypography.titleSmall,
              ),
              subtitle: const Text(
                'Pick a .pdf, .png, or .jpg document from Files',
                style: AppTypography.bodySmall,
              ),
              onTap: () {
                Navigator.of(context).pop();
                onDocument();
              },
            ),
            if (samples.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              const Divider(),
              const SizedBox(height: AppSpacing.sm),
              const Text(
                'Or attach a local sample prescription',
                style: AppTypography.labelMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: samples.map((sample) {
                  return ActionChip(
                    avatar: Icon(
                      sample.isPdf
                          ? Icons.picture_as_pdf_rounded
                          : Icons.image_outlined,
                      size: 16,
                      color: sample.isPdf ? palette.error : palette.primary,
                    ),
                    label: Text(sample.fileName),
                    backgroundColor: palette.surfaceMuted,
                    onPressed: () {
                      Navigator.of(context).pop();
                      onPickSample(sample);
                    },
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
