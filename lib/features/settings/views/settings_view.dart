import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_bar.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_confirm_dialog.dart';
import '../../../core/widgets/app_state_view.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../data/models/user_profile_model.dart';
import '../controllers/settings_controller.dart';

/// Settings screen for local profile, reminders, theme, about, and privacy details.
class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      appBar: const HairTrackAppBar(
        title: 'Settings',
        subtitle: 'Preferences & Privacy',
      ),
      bottomNavigationBar: Obx(
        () => controller.isLoading.value
            ? const SizedBox.shrink()
            : Container(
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
                          label: 'Save Preferences',
                          icon: Icons.check_circle_outline_rounded,
                          isLoading: controller.isSaving.value,
                          isFullWidth: true,
                          onPressed: controller.saveSettings,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const AppStateView.loading(
              title: 'Loading Settings',
              message: 'Reading your local preferences...',
            );
          }

          if (controller.errorMessage.value != null) {
            return AppStateView.error(
              message: controller.errorMessage.value!,
              onAction: controller.loadProfile,
            );
          }

          final startCtrl = TextEditingController(
            text: DateFormatter.formatMedium(
              controller.treatmentStartDate.value,
            ),
          );

          return SingleChildScrollView(
            padding: AppSpacing.screenPadding,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Form(
                  key: controller.formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppCard(
                        padding: AppSpacing.cardPadding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Profile & Tracking',
                              style: AppTypography.titleLarge,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(
                              controller: controller.nameController,
                              label: 'Display Name *',
                              hintText: 'Your name for greetings & reports',
                              validator: (val) =>
                                  (val == null || val.trim().isEmpty)
                                      ? 'Enter your display name'
                                      : null,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(
                              controller: startCtrl,
                              label: 'Tracking Start Date',
                              readOnly: true,
                              prefixIcon: const Icon(
                                Icons.calendar_today_outlined,
                                size: 18,
                              ),
                              onTap: () => _pickStartDate(context),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _buildReminderCard(context),
                      const SizedBox(height: AppSpacing.md),
                      _buildThemeCard(context),
                      const SizedBox(height: AppSpacing.md),
                      _buildInfoCard(context),
                      const SizedBox(height: AppSpacing.md),
                      _buildAccountCard(context),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildReminderCard(BuildContext context) {
    final palette = context.palette;
    final enabled = controller.weeklyReminderEnabled.value;

    return AppCard(
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Weekly Photo Reminder',
              style: AppTypography.titleLarge,
            ),
            subtitle: Text(
              'Saved locally to remind you of your weekly photo check-in.',
              style: AppTypography.bodySmall.copyWith(
                color: palette.textSecondary,
              ),
            ),
            activeThumbColor: palette.primary,
            value: enabled,
            onChanged: controller.toggleWeeklyReminder,
          ),
          if (enabled) ...[
            const SizedBox(height: AppSpacing.sm),
            const Text('Reminder Day', style: AppTypography.labelMedium),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: SettingsController.weekdayLabels.entries.map((entry) {
                final isSelected =
                    controller.reminderWeekday.value == entry.key;
                return ChoiceChip(
                  selected: isSelected,
                  showCheckmark: false,
                  label: Text(entry.value),
                  onSelected: (_) => controller.setReminderWeekday(entry.key),
                  backgroundColor: palette.surfaceMuted,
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
            ),
            const SizedBox(height: AppSpacing.md),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: palette.primaryContainer,
                  borderRadius: AppRadius.smAll,
                ),
                child: Icon(
                  Icons.access_time_rounded,
                  color: palette.primary,
                ),
              ),
              title: const Text('Reminder Time', style: AppTypography.titleSmall),
              subtitle: Text(
                controller.formattedTime(context),
                style: AppTypography.bodyMedium,
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _pickTime(context),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildThemeCard(BuildContext context) {
    final palette = context.palette;

    return AppCard(
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Theme Preference', style: AppTypography.titleLarge),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Switch between calm Light mode, Dark mode, or follow your device.',
            style: AppTypography.bodySmall.copyWith(
              color: palette.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: AppThemePreference.values.map((pref) {
              final isSelected = controller.themePreference.value == pref;
              final icon = switch (pref) {
                AppThemePreference.light => Icons.light_mode_outlined,
                AppThemePreference.dark => Icons.dark_mode_outlined,
                AppThemePreference.system => Icons.brightness_auto_outlined,
              };
              return ChoiceChip(
                selected: isSelected,
                showCheckmark: false,
                avatar: Icon(
                  icon,
                  size: 16,
                  color: isSelected ? palette.primary : palette.textSecondary,
                ),
                label: Text(pref.label),
                onSelected: (_) => controller.setThemePreference(pref),
                backgroundColor: palette.surfaceMuted,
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
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context) {
    final palette = context.palette;

    return AppCard(
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('About & Privacy', style: AppTypography.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.info_outline_rounded, color: palette.primary),
            title: const Text(
              'About ${AppConstants.appName}',
              style: AppTypography.titleSmall,
            ),
            subtitle: const Text(
              'Version 1.0.0 · Personal Hair Growth & Treatment Tracker',
              style: AppTypography.bodySmall,
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => _showInfoDialog(
              context,
              title: 'About ${AppConstants.appName}',
              body:
                  '${AppConstants.appName} helps you record weekly progress photos, '
                  'compare visual changes over time, log treatments and medication adherence, '
                  'keep doctor visit records with prescriptions, and export PDF reports for appointments.',
            ),
          ),
          const Divider(),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              Icons.verified_user_outlined,
              color: palette.primary,
            ),
            title: const Text(
              'Privacy Information',
              style: AppTypography.titleSmall,
            ),
            subtitle: const Text(
              'All photos, notes, and reports stay local on your device.',
              style: AppTypography.bodySmall,
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => _showInfoDialog(
              context,
              title: 'Privacy Information',
              body:
                  'During Stage 1, HairTrack runs 100% offline with local in-memory state '
                  'and local device files. No photographs, prescriptions, or medical notes '
                  'are uploaded or transmitted to any external server.',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountCard(BuildContext context) {
    final palette = context.palette;
    final user = controller.currentUser;

    return AppCard(
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Account', style: AppTypography.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: palette.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.person_outline_rounded,
                  color: palette.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.name ?? 'Local Stage 1 Session',
                      style: AppTypography.titleSmall,
                    ),
                    Text(
                      user?.email ?? 'Signed in locally',
                      style: AppTypography.bodySmall.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: () => _confirmLogout(context),
            icon: Icon(Icons.logout_rounded, size: 18, color: palette.error),
            label: Text(
              'Log Out',
              style: AppTypography.labelLarge.copyWith(color: palette.error),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: palette.error.withAlpha(110)),
              minimumSize: const Size(0, 48),
              shape: RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Log out of HairTrack?',
      message:
          'You will return to the login screen. Your local Stage 1 data remains in memory during this app session.',
      confirmLabel: 'Log Out',
    );
    if (confirmed) {
      await controller.logout();
    }
  }

  Future<void> _pickStartDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: controller.treatmentStartDate.value,
      firstDate: DateTime(now.year - 10),
      lastDate: now,
    );
    if (picked != null) {
      controller.setTreatmentStartDate(picked);
    }
  }

  Future<void> _pickTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: controller.reminderTime.value,
    );
    if (picked != null) {
      controller.setReminderTime(picked);
    }
  }

  void _showInfoDialog(
    BuildContext context, {
    required String title,
    required String body,
  }) {
    final palette = context.palette;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: palette.surface,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.xlAll),
        title: Text(title, style: AppTypography.titleLarge),
        content: Text(body, style: AppTypography.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
