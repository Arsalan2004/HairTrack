import 'dart:io';

import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_session_image.dart';
import '../../../data/models/doctor_visit_model.dart';

/// Displays an attached doctor prescription (image thumbnail or PDF badge).
class PrescriptionAttachmentTile extends StatelessWidget {
  const PrescriptionAttachmentTile({
    super.key,
    required this.attachment,
    required this.onTap,
    this.onRemove,
  });

  final PrescriptionAttachment attachment;
  final VoidCallback onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Material(
      color: palette.scaffoldBackground,
      borderRadius: AppRadius.mdAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.mdAll,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.xs),
          decoration: BoxDecoration(
            borderRadius: AppRadius.mdAll,
            border: Border.all(color: palette.border),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 46,
                height: 46,
                child: attachment.isPdf
                    ? Container(
                        decoration: BoxDecoration(
                          color: palette.errorContainer,
                          borderRadius: AppRadius.smAll,
                        ),
                        child: Icon(
                          Icons.picture_as_pdf_rounded,
                          color: palette.error,
                          size: 24,
                        ),
                      )
                    : AppSessionImage(
                        imagePath: attachment.path,
                        fit: BoxFit.cover,
                        borderRadius: AppRadius.smAll,
                      ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      attachment.fileName,
                      style: AppTypography.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${attachment.type.label} · Tap to preview',
                      style: AppTypography.bodySmall.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (onRemove != null)
                IconButton(
                  tooltip: 'Remove ${attachment.fileName}',
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 20,
                    color: palette.error,
                  ),
                  onPressed: onRemove,
                )
              else
                Icon(
                  Icons.open_in_new_rounded,
                  size: 18,
                  color: palette.textTertiary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Modal preview dialog for both image and PDF prescription attachments.
Future<void> showPrescriptionPreviewDialog(
  BuildContext context,
  PrescriptionAttachment attachment,
) {
  final palette = context.palette;
  final fileSizeLabel = _localFileSizeLabel(attachment.path);

  return showDialog<void>(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: palette.surface,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.xlAll),
      insetPadding: const EdgeInsets.all(AppSpacing.md),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    attachment.isPdf
                        ? Icons.picture_as_pdf_rounded
                        : Icons.image_outlined,
                    color: attachment.isPdf ? palette.error : palette.primary,
                    size: 20,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          attachment.fileName,
                          style: AppTypography.titleMedium.copyWith(
                            color: palette.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${attachment.type.label} Prescription'
                          '${fileSizeLabel != null ? ' · $fileSizeLabel' : ''}',
                          style: AppTypography.bodySmall.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close preview',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(dialogContext).pop(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (attachment.isPdf)
                Container(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  decoration: BoxDecoration(
                    color: palette.scaffoldBackground,
                    borderRadius: AppRadius.mdAll,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: palette.errorContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.picture_as_pdf_rounded,
                          size: 30,
                          color: palette.error,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        attachment.fileName,
                        style: AppTypography.titleSmall.copyWith(
                          color: palette.textPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'PDF prescription attached locally for this visit.',
                        style: AppTypography.bodySmall.copyWith(
                          color: palette.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else
                Flexible(
                  child: AspectRatio(
                    aspectRatio: 4 / 5,
                    child: Container(
                      decoration: BoxDecoration(
                        color: palette.surfaceMuted,
                        borderRadius: AppRadius.mdAll,
                      ),
                      child: AppSessionImage(
                        imagePath: attachment.path,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

String? _localFileSizeLabel(String path) {
  if (path.startsWith('assets/')) return 'Local sample';
  try {
    final file = File(path);
    if (!file.existsSync()) return null;
    final bytes = file.lengthSync();
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  } catch (_) {
    return null;
  }
}
