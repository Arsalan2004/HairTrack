import '../../core/utils/db_date.dart';
import '../models/photo_category.dart';
import '../models/photo_session_model.dart';

/// Maps [PhotoSessionModel] to and from `photo_sessions` and its child
/// `session_photos` rows.
///
/// Photo values in the model are storage paths (not signed URLs) once a
/// session has been saved to Supabase; URLs are resolved at display time.
abstract final class PhotoSessionRowMapper {
  /// Name of the nested relation in a `select('*, session_photos(*)')` query.
  static const String photosRelation = 'session_photos';

  static Map<String, dynamic> toRow(PhotoSessionModel session, String userId) {
    return {
      'id': session.id,
      'user_id': userId,
      'session_date': DbDate.format(session.date),
      'week_number': session.weekNumber,
      'notes': session.notes,
    };
  }

  /// One `session_photos` row per category, given the uploaded storage path
  /// for each category.
  static List<Map<String, dynamic>> photoRows({
    required String sessionId,
    required String userId,
    required Map<PhotoCategory, String> storagePaths,
  }) {
    return [
      for (final entry in storagePaths.entries)
        {
          'session_id': sessionId,
          'user_id': userId,
          'category': entry.key.name,
          'storage_path': entry.value,
        },
    ];
  }

  /// Builds a session from a row with nested [photosRelation] rows.
  static PhotoSessionModel fromRow(Map<String, dynamic> row) {
    final photoRows = (row[photosRelation] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();
    final photos = <PhotoCategory, String>{
      for (final photo in photoRows)
        PhotoCategory.values.byName(photo['category'] as String):
            photo['storage_path'] as String,
    };
    return PhotoSessionModel(
      id: row['id'] as String,
      date: DbDate.parse(row['session_date'] as String),
      weekNumber: row['week_number'] as int,
      photos: photos,
      notes: row['notes'] as String? ?? '',
    );
  }
}
