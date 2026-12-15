import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_session_image.dart';
import '../../../data/models/photo_category.dart';
import '../../../data/models/photo_session_model.dart';

/// Interactive draggable divider revealing Before and After images without stretching.
class SliderComparisonView extends StatelessWidget {
  const SliderComparisonView({
    super.key,
    required this.category,
    required this.beforeSession,
    required this.afterSession,
    required this.fraction,
    required this.onFractionChanged,
  });

  final PhotoCategory category;
  final PhotoSessionModel beforeSession;
  final PhotoSessionModel afterSession;
  final double fraction;
  final ValueChanged<double> onFractionChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final beforePath = beforeSession.photos[category]!;
    final afterPath = afterSession.photos[category]!;

    return AppCard(
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Slider Reveal · ${category.label}',
            style: AppTypography.titleMedium,
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Drag the divider horizontally to compare before and after.',
            style: AppTypography.bodySmall.copyWith(
              color: palette.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final dividerX = (width * fraction).clamp(16.0, width - 16.0);

                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (details) {
                      onFractionChanged(details.localPosition.dx / width);
                    },
                    onHorizontalDragUpdate: (details) {
                      onFractionChanged(details.localPosition.dx / width);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: palette.surfaceMuted,
                        borderRadius: AppRadius.lgAll,
                        border: Border.all(color: palette.border),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: AspectRatio(
                        aspectRatio: 4 / 5,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            // After image (right / revealed base layer).
                            AppSessionImage(
                              imagePath: afterPath,
                              fit: BoxFit.contain,
                              borderRadius: BorderRadius.zero,
                            ),
                            // Before image clipped horizontally without altering scale.
                            ClipRect(
                              clipper: _HorizontalSplitClipper(fraction),
                              child: AppSessionImage(
                                imagePath: beforePath,
                                fit: BoxFit.contain,
                                borderRadius: BorderRadius.zero,
                              ),
                            ),
                            // Overlay corner labels.
                            Positioned(
                              top: AppSpacing.sm,
                              left: AppSpacing.sm,
                              child: _OverlayDateChip(
                                label:
                                    'BEFORE · Wk ${beforeSession.weekNumber}',
                              ),
                            ),
                            Positioned(
                              top: AppSpacing.sm,
                              right: AppSpacing.sm,
                              child: _OverlayDateChip(
                                label: 'AFTER · Wk ${afterSession.weekNumber}',
                                isPrimary: true,
                              ),
                            ),
                            // Vertical divider line + draggable circular handle.
                            Positioned(
                              left: dividerX - 18,
                              top: 0,
                              bottom: 0,
                              width: 36,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Container(
                                    width: 2.5,
                                    color: AppColors.surface,
                                  ),
                                  Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: palette.primary,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppColors.surface,
                                        width: 2,
                                      ),
                                      boxShadow: AppShadows.card,
                                    ),
                                    child: Icon(
                                      Icons.compare_arrows_rounded,
                                      size: 18,
                                      color: palette.onPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Before: ${DateFormatter.formatMedium(beforeSession.date)}',
                  style: AppTypography.bodySmall,
                ),
              ),
              Expanded(
                child: Text(
                  'After: ${DateFormatter.formatMedium(afterSession.date)}',
                  style: AppTypography.bodySmall,
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
          Slider(
            value: fraction.clamp(0.05, 0.95),
            min: 0.05,
            max: 0.95,
            activeColor: palette.primary,
            onChanged: onFractionChanged,
          ),
        ],
      ),
    );
  }
}

class _HorizontalSplitClipper extends CustomClipper<Rect> {
  const _HorizontalSplitClipper(this.fraction);

  final double fraction;

  @override
  Rect getClip(Size size) {
    return Rect.fromLTWH(0, 0, size.width * fraction, size.height);
  }

  @override
  bool shouldReclip(covariant _HorizontalSplitClipper oldClipper) {
    return oldClipper.fraction != fraction;
  }
}

class _OverlayDateChip extends StatelessWidget {
  const _OverlayDateChip({required this.label, this.isPrimary = false});

  final String label;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: isPrimary
            ? palette.primary.withAlpha(225)
            : AppColors.textPrimary.withAlpha(205),
        borderRadius: AppRadius.pillAll,
      ),
      child: Text(
        label,
        style: AppTypography.labelSmall.copyWith(
          color: isPrimary ? palette.onPrimary : AppColors.onPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
