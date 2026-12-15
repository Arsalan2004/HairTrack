import 'package:intl/intl.dart';

/// Formatting helpers for dates, durations, and greeting text.
abstract final class DateFormatter {
  static final DateFormat _mediumDate = DateFormat('MMM d, y');
  static final DateFormat _weekdayShort = DateFormat('EEE, MMM d');

  static String formatMedium(DateTime date) => _mediumDate.format(date);

  static String formatWeekdayShort(DateTime date) => _weekdayShort.format(date);

  static String timeAwareGreeting(DateTime now) {
    final hour = now.hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  /// Returns a human-friendly tracking duration such as "12 Weeks" or "5 Days".
  static String formatTrackingDuration(DateTime startDate, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final startDay = DateTime(startDate.year, startDate.month, startDate.day);
    final today = DateTime(current.year, current.month, current.day);
    final days = today.difference(startDay).inDays;

    if (days <= 0) return 'Day 1';
    if (days < 7) return '$days ${days == 1 ? 'Day' : 'Days'}';

    final weeks = days ~/ 7;
    return '$weeks ${weeks == 1 ? 'Week' : 'Weeks'}';
  }

  static int elapsedDays(DateTime startDate, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final startDay = DateTime(startDate.year, startDate.month, startDate.day);
    final today = DateTime(current.year, current.month, current.day);
    final diff = today.difference(startDay).inDays;
    return diff < 0 ? 0 : diff;
  }

  /// Describes a date relative to today (e.g., "In 3 days", "Today", "2 days ago").
  static String formatRelativeDay(DateTime target, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final today = DateTime(current.year, current.month, current.day);
    final date = DateTime(target.year, target.month, target.day);
    final diff = date.difference(today).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    if (diff == -1) return 'Yesterday';
    if (diff > 1) return 'In $diff days';
    return '${diff.abs()} days ago';
  }
}
