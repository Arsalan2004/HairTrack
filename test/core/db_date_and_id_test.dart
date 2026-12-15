import 'package:flutter_test/flutter_test.dart';
import 'package:hairtrack/core/utils/db_date.dart';
import 'package:hairtrack/core/utils/id_generator.dart';

void main() {
  group('DbDate', () {
    test('formats the local calendar day, zero-padded', () {
      expect(DbDate.format(DateTime(2026, 3, 7)), '2026-03-07');
    });

    test('ignores the time of day, including just before midnight', () {
      expect(DbDate.format(DateTime(2026, 12, 31, 23, 59, 59)), '2026-12-31');
      expect(DbDate.format(DateTime(2026, 1, 1, 0, 0, 1)), '2026-01-01');
    });

    test('parses to local midnight', () {
      final parsed = DbDate.parse('2026-02-28');
      expect(parsed, DateTime(2026, 2, 28));
      expect(parsed.isUtc, isFalse);
    });

    test('uses only the day part of a timestamp', () {
      expect(DbDate.parse('2026-05-10T22:30:00+00:00'), DateTime(2026, 5, 10));
    });

    test('round-trips', () {
      final date = DateTime(2024, 2, 29);
      expect(DbDate.parse(DbDate.format(date)), date);
    });

    test('nullable helpers pass null through', () {
      expect(DbDate.formatNullable(null), isNull);
      expect(DbDate.parseNullable(null), isNull);
    });

    test('rejects malformed values', () {
      expect(() => DbDate.parse('2026/01/01'), throwsFormatException);
    });
  });

  group('IdGenerator', () {
    final uuidV4 = RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
    );

    test('creates UUID v4 values', () {
      expect(IdGenerator.newId(), matches(uuidV4));
    });

    test('does not repeat', () {
      final ids = {for (var i = 0; i < 1000; i++) IdGenerator.newId()};
      expect(ids, hasLength(1000));
    });
  });
}
