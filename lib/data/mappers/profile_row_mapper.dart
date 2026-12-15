import '../../core/utils/db_date.dart';
import '../models/user_profile_model.dart';

/// Maps [UserProfileModel] to and from a `profiles` table row.
abstract final class ProfileRowMapper {
  static Map<String, dynamic> toRow(UserProfileModel profile, String userId) {
    return {
      'id': userId,
      'name': profile.name,
      'treatment_start_date': DbDate.format(profile.treatmentStartDate),
      'next_reminder_date': DbDate.format(profile.nextReminderDate),
      'reminder_schedule_label': profile.reminderScheduleLabel,
      'weekly_reminder_enabled': profile.weeklyReminderEnabled,
      'reminder_weekday': profile.reminderWeekday,
      'reminder_hour': profile.reminderHour,
      'reminder_minute': profile.reminderMinute,
      'theme_preference': profile.themePreference.name,
    };
  }

  static UserProfileModel fromRow(Map<String, dynamic> row) {
    return UserProfileModel(
      name: row['name'] as String? ?? '',
      treatmentStartDate: DbDate.parse(row['treatment_start_date'] as String),
      nextReminderDate: DbDate.parse(row['next_reminder_date'] as String),
      reminderScheduleLabel: row['reminder_schedule_label'] as String? ?? '',
      weeklyReminderEnabled: row['weekly_reminder_enabled'] as bool? ?? true,
      reminderWeekday: row['reminder_weekday'] as int? ?? DateTime.sunday,
      reminderHour: row['reminder_hour'] as int? ?? 9,
      reminderMinute: row['reminder_minute'] as int? ?? 0,
      themePreference: _themeFromName(row['theme_preference'] as String?),
    );
  }

  /// Unknown or missing values fall back to light so a bad row never blocks
  /// the Settings screen.
  static AppThemePreference _themeFromName(String? name) {
    for (final pref in AppThemePreference.values) {
      if (pref.name == name) return pref;
    }
    return AppThemePreference.light;
  }
}
