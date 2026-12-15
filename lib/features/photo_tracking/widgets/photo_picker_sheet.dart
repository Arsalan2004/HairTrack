import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/services/photo_picker_service.dart';
import '../../../core/widgets/app_session_image.dart';
import '../../../data/models/photo_category.dart';

/// Bottom sheet letting the user choose Camera, Gallery, or a bundled local sample.
class PhotoPickerSheet extends StatelessWidget {
  const PhotoPickerSheet({
    super.key,
    required this.category,
    required this.samplePaths,
    required this.onPickSource,
    required this.onPickSample,
  });

  final PhotoCategory category;
  final List<String> samplePaths;
  final ValueChanged<PhotoPickSource> onPickSource;
  final ValueChanged<String> onPickSample;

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
            Text(
              'Select ${category.label} Photo',
              style: AppTypography.titleLarge,
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Photos stay local on your device during Stage 1.',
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
                'Take Photo with Camera',
                style: AppTypography.titleSmall,
              ),
              subtitle: const Text(
                'Capture a new photo directly',
                style: AppTypography.bodySmall,
              ),
              onTap: () {
                Navigator.of(context).pop();
                onPickSource(PhotoPickSource.camera);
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
                'Choose from Gallery',
                style: AppTypography.titleSmall,
              ),
              subtitle: const Text(
                'Select an existing image from your device',
                style: AppTypography.bodySmall,
              ),
              onTap: () {
                Navigator.of(context).pop();
                onPickSource(PhotoPickSource.gallery);
              },
            ),
            if (samplePaths.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              const Divider(),
              const SizedBox(height: AppSpacing.sm),
              const Text(
                'Or pick a local sample photo',
                style: AppTypography.labelMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              SizedBox(
                height: 92,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: samplePaths.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpacing.xs),
                  itemBuilder: (context, index) {
                    final path = samplePaths[index];
                    return InkWell(
                      borderRadius: AppRadius.smAll,
                      onTap: () {
                        Navigator.of(context).pop();
                        onPickSample(path);
                      },
                      child: SizedBox(
                        width: 72,
                        child: AppSessionImage(
                          imagePath: path,
                          fit: BoxFit.cover,
                          borderRadius: AppRadius.smAll,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
