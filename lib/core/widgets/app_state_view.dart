import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import 'app_button.dart';

/// Reusable empty, loading, and error state presentation widget.
class AppStateView extends StatelessWidget {
  const AppStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.iconColor,
    this.iconBackground,
  })  : _isLoading = false,
        _isError = false;

  const AppStateView.loading({
    super.key,
    this.title = 'Loading',
    this.message = 'Preparing your records...',
  })  : icon = Icons.hourglass_top_rounded,
        actionLabel = null,
        onAction = null,
        iconColor = null,
        iconBackground = null,
        _isLoading = true,
        _isError = false;

  const AppStateView.error({
    super.key,
    this.title = 'Something went wrong',
    required this.message,
    this.actionLabel = 'Try Again',
    this.onAction,
  })  : icon = Icons.error_outline_rounded,
        iconColor = null,
        iconBackground = null,
        _isLoading = false,
        _isError = true;

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Color? iconColor;
  final Color? iconBackground;
  final bool _isLoading;
  final bool _isError;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final resolvedIconColor = iconColor ??
        (_isError ? palette.error : palette.primary);
    final resolvedIconBg = iconBackground ??
        (_isError ? palette.errorContainer : palette.primaryContainer);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: resolvedIconBg,
                  shape: BoxShape.circle,
                ),
                child: _isLoading
                    ? Center(
                        child: SizedBox(
                          width: 26,
                          height: 26,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: palette.primary,
                          ),
                        ),
                      )
                    : Icon(icon, size: 30, color: resolvedIconColor),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                title,
                style: AppTypography.titleLarge.copyWith(
                  color: palette.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                message,
                style: AppTypography.bodyMedium.copyWith(
                  color: palette.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: actionLabel!,
                  onPressed: onAction,
                  variant: AppButtonVariant.tonal,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
