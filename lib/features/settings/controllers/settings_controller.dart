import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../data/models/auth_user_model.dart';
import '../../../data/models/user_profile_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/settings_repository.dart';

/// Manages local profile, tracking start date, reminder, theme, and logout actions.
class SettingsController extends GetxController {
  SettingsController(this._repository, {this.authRepository});

  final SettingsRepository _repository;
  final AuthRepository? authRepository;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();

  final RxBool isLoading = true.obs;
  final RxBool isSaving = false.obs;
  final RxnString errorMessage = RxnString();

  late final Rx<DateTime> treatmentStartDate;
  final RxBool weeklyReminderEnabled = true.obs;
  final RxInt reminderWeekday = DateTime.sunday.obs;
  final Rx<TimeOfDay> reminderTime = const TimeOfDay(hour: 9, minute: 0).obs;
  final Rx<AppThemePreference> themePreference = AppThemePreference.light.obs;

  static const Map<int, String> weekdayLabels = {
    DateTime.monday: 'Mon',
    DateTime.tuesday: 'Tue',
    DateTime.wednesday: 'Wed',
    DateTime.thursday: 'Thu',
    DateTime.friday: 'Fri',
    DateTime.saturday: 'Sat',
    DateTime.sunday: 'Sun',
  };

  static const Map<int, String> weekdayFullNames = {
    DateTime.monday: 'Monday',
    DateTime.tuesday: 'Tuesday',
    DateTime.wednesday: 'Wednesday',
    DateTime.thursday: 'Thursday',
    DateTime.friday: 'Friday',
    DateTime.saturday: 'Saturday',
    DateTime.sunday: 'Sunday',
  };

  @override
  void onInit() {
    super.onInit();
    final now = DateTime.now();
    treatmentStartDate = DateTime(now.year, now.month, now.day).obs;
    loadProfile();
  }

  @override
  void onClose() {
    nameController.dispose();
    super.onClose();
  }

  Future<void> loadProfile() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final profile = await _repository.fetchProfile();
      nameController.text = profile.name;
      treatmentStartDate.value = profile.treatmentStartDate;
      weeklyReminderEnabled.value = profile.weeklyReminderEnabled;
      reminderWeekday.value = profile.reminderWeekday;
      reminderTime.value = TimeOfDay(
        hour: profile.reminderHour,
        minute: profile.reminderMinute,
      );
      themePreference.value = profile.themePreference;
    } catch (_) {
      errorMessage.value = 'Could not load settings. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  void setTreatmentStartDate(DateTime date) {
    treatmentStartDate.value = DateTime(date.year, date.month, date.day);
  }

  void toggleWeeklyReminder(bool enabled) {
    weeklyReminderEnabled.value = enabled;
  }

  void setReminderWeekday(int weekday) {
    reminderWeekday.value = weekday;
  }

  void setReminderTime(TimeOfDay time) {
    reminderTime.value = time;
  }

  void setThemePreference(AppThemePreference pref) {
    themePreference.value = pref;
    Get.changeThemeMode(switch (pref) {
      AppThemePreference.light => ThemeMode.light,
      AppThemePreference.dark => ThemeMode.dark,
      AppThemePreference.system => ThemeMode.system,
    });
  }

  String formattedTime(BuildContext context) {
    return reminderTime.value.format(context);
  }

  String _scheduleLabel() {
    if (!weeklyReminderEnabled.value) return 'Reminders paused';
    final day = weekdayFullNames[reminderWeekday.value] ?? 'Sunday';
    final hour = reminderTime.value.hourOfPeriod == 0
        ? 12
        : reminderTime.value.hourOfPeriod;
    final minute = reminderTime.value.minute.toString().padLeft(2, '0');
    final period = reminderTime.value.period == DayPeriod.am ? 'AM' : 'PM';
    return 'Every $day · $hour:$minute $period';
  }

  DateTime _computeNextReminderDate() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = (reminderWeekday.value - today.weekday + 7) % 7;
    return today.add(Duration(days: diff == 0 ? 7 : diff));
  }

  AuthUserModel? get currentUser => authRepository?.currentUser;

  Future<void> logout() async {
    await authRepository?.signOut();
    // With Supabase, AuthSessionService may already have navigated on the
    // signed-out event.
    if (Get.currentRoute != AppRoutes.login) {
      Get.offAllNamed<void>(AppRoutes.login);
    }
    AppFeedback.showMessage('Logged out.');
  }

  Future<bool> saveSettings() async {
    if (!(formKey.currentState?.validate() ?? false)) {
      return false;
    }

    isSaving.value = true;
    try {
      final updated = UserProfileModel(
        name: nameController.text.trim(),
        treatmentStartDate: treatmentStartDate.value,
        nextReminderDate: _computeNextReminderDate(),
        reminderScheduleLabel: _scheduleLabel(),
        weeklyReminderEnabled: weeklyReminderEnabled.value,
        reminderWeekday: reminderWeekday.value,
        reminderHour: reminderTime.value.hour,
        reminderMinute: reminderTime.value.minute,
        themePreference: themePreference.value,
      );
      await _repository.saveProfile(updated);
      AppFeedback.showMessage('Preferences saved locally.');
      return true;
    } catch (_) {
      AppFeedback.showMessage('Could not save settings. Please try again.');
      return false;
    } finally {
      isSaving.value = false;
    }
  }
}
