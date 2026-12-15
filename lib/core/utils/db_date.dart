/// Converts between Dart [DateTime] values and Postgres `date` columns.
///
/// `date` columns hold a calendar day with no time zone. Sending
/// `toIso8601String()` (or a UTC timestamp) can move the day across a time
/// zone boundary, so dates are always written as `yyyy-MM-dd` from the local
/// calendar fields and read back as local midnight.
abstract final class DbDate {
  /// Formats the local calendar day of [date] as `yyyy-MM-dd`.
  static String format(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Formats [date] like [format], or returns null when [date] is null.
  static String? formatNullable(DateTime? date) =>
      date == null ? null : format(date);

  /// Parses a `yyyy-MM-dd` value (or a longer timestamp, whose day part is
  /// used) into local midnight of that calendar day.
  static DateTime parse(String value) {
    final dayPart = value.length >= 10 ? value.substring(0, 10) : value;
    final parts = dayPart.split('-');
    if (parts.length != 3) {
      throw FormatException('Invalid date value', value);
    }
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  /// Parses [value] like [parse], or returns null when [value] is null.
  static DateTime? parseNullable(Object? value) =>
      value == null ? null : parse(value as String);
}
