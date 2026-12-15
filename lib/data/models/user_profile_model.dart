/// Theme preference options available in Settings.
enum AppThemePreference {
  light('Light'),
  dark('Dark'),
  system('System');

  const AppThemePreference(this.label);

  final String label;
}

/// Local user tracking profile and reminder preferences for Stage 1.
class UserProfileModel {
  const UserProfileModel({
    required this.name,
    required this.treatmentStartDate,
    required this.nextReminderDate,
    required this.reminderScheduleLabel,
    this.weeklyReminderEnabled = true,
    this.reminderWeekday = DateTime.sunday,
    this.reminderHour = 9,
    this.reminderMinute = 0,
    this.themePreference = AppThemePreference.light,
  });

  final String name;
  final DateTime treatmentStartDate;
  final DateTime nextReminderDate;
  final String reminderScheduleLabel;
  final bool weeklyReminderEnabled;
  final int reminderWeekday;
  final int reminderHour;
  final int reminderMinute;
  final AppThemePreference themePreference;

  UserProfileModel copyWith({
    String? name,
    DateTime? treatmentStartDate,
    DateTime? nextReminderDate,
    String? reminderScheduleLabel,
    bool? weeklyReminderEnabled,
    int? reminderWeekday,
    int? reminderHour,
    int? reminderMinute,
    AppThemePreference? themePreference,
  }) {
    return UserProfileModel(
      name: name ?? this.name,
      treatmentStartDate: treatmentStartDate ?? this.treatmentStartDate,
      nextReminderDate: nextReminderDate ?? this.nextReminderDate,
      reminderScheduleLabel:
          reminderScheduleLabel ?? this.reminderScheduleLabel,
      weeklyReminderEnabled:
          weeklyReminderEnabled ?? this.weeklyReminderEnabled,
      reminderWeekday: reminderWeekday ?? this.reminderWeekday,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      themePreference: themePreference ?? this.themePreference,
    );
  }
}
