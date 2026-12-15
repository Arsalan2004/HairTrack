import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../data/models/photo_category.dart';

/// Category filter chips ensuring comparisons always stay within the same angle.
class ComparisonCategorySelector extends StatelessWidget {
  const ComparisonCategorySelector({
    super.key,
    required this.selectedCategory,
    required this.countForCategory,
    required this.onSelect,
  });

  final PhotoCategory selectedCategory;
  final int Function(PhotoCategory category) countForCategory;
  final ValueChanged<PhotoCategory> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: PhotoCategory.values.map((category) {
        final isSelected = category == selectedCategory;
        final count = countForCategory(category);

        return ChoiceChip(
          selected: isSelected,
          showCheckmark: false,
          onSelected: (_) => onSelect(category),
          avatar: Icon(
            category.icon,
            size: 16,
            color: isSelected ? palette.primary : palette.textSecondary,
          ),
          label: Text('${category.label} ($count)'),
          backgroundColor: palette.surface,
          selectedColor: palette.primaryContainer,
          side: BorderSide(
            color: isSelected ? palette.primary : palette.border,
          ),
          labelStyle: AppTypography.labelMedium.copyWith(
            color: isSelected
                ? palette.onPrimaryContainer
                : palette.textPrimary,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        );
      }).toList(),
    );
  }
}
