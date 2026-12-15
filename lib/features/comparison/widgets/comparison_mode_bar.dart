import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../controllers/comparison_controller.dart';

/// Three-way segmented selector for switching between comparison modes.
class ComparisonModeBar extends StatelessWidget {
  const ComparisonModeBar({
    super.key,
    required this.selectedMode,
    required this.onModeChanged,
  });

  final ComparisonMode selectedMode;
  final ValueChanged<ComparisonMode> onModeChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.surfaceMuted,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: ComparisonMode.values.map((mode) {
          final isSelected = mode == selectedMode;
          final icon = switch (mode) {
            ComparisonMode.sideBySide => Icons.view_column_outlined,
            ComparisonMode.slider => Icons.compare_rounded,
            ComparisonMode.timeline => Icons.view_carousel_outlined,
          };

          return Expanded(
            child: InkWell(
              onTap: () => onModeChanged(mode),
              borderRadius: AppRadius.smAll,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: AppSpacing.xs + 2,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? palette.surface : Colors.transparent,
                  borderRadius: AppRadius.smAll,
                  boxShadow: (isSelected && !isDark) ? AppShadows.soft : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icon,
                      size: 16,
                      color: isSelected
                          ? palette.primary
                          : palette.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        mode.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelMedium.copyWith(
                          color: isSelected
                              ? palette.primary
                              : palette.textSecondary,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
