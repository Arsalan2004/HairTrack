import '../../core/utils/db_date.dart';
import '../models/medication_log_model.dart';

/// Maps [MedicationLogModel] to and from a `medication_logs` table row.
abstract final class MedicationLogRowMapper {
  static Map<String, dynamic> toRow(MedicationLogModel log, String userId) {
    return {
      'id': log.id,
      'user_id': userId,
      'medication_name': log.medicationName,
      'log_date': DbDate.format(log.date),
      'status': log.status.name,
      'notes': log.notes,
    };
  }

  static MedicationLogModel fromRow(Map<String, dynamic> row) {
    return MedicationLogModel(
      id: row['id'] as String,
      medicationName: row['medication_name'] as String,
      date: DbDate.parse(row['log_date'] as String),
      status: MedicationStatus.values.byName(row['status'] as String),
      notes: row['notes'] as String? ?? '',
    );
  }
}
