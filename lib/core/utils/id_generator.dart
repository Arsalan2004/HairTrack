import 'package:uuid/uuid.dart';

/// Generates record IDs on the device.
///
/// IDs are UUID v4 so they match the `uuid` primary keys in Supabase. Creating
/// them before saving lets storage paths be built before the database insert
/// and makes retried saves idempotent (upsert on the same ID).
abstract final class IdGenerator {
  static const Uuid _uuid = Uuid();

  static String newId() => _uuid.v4();
}
