import '../../core/utils/db_date.dart';
import '../models/treatment_model.dart';

/// Maps [TreatmentModel] to and from a `treatments` table row.
abstract final class TreatmentRowMapper {
  static Map<String, dynamic> toRow(TreatmentModel treatment, String userId) {
    return {
      'id': treatment.id,
      'user_id': userId,
      'name': treatment.name,
      'dosage': treatment.dosage,
      'frequency': treatment.frequency,
      'start_date': DbDate.format(treatment.startDate),
      'end_date': DbDate.formatNullable(treatment.endDate),
      'doctor_instructions': treatment.doctorInstructions,
      'personal_notes': treatment.personalNotes,
    };
  }

  static TreatmentModel fromRow(Map<String, dynamic> row) {
    return TreatmentModel(
      id: row['id'] as String,
      name: row['name'] as String,
      dosage: row['dosage'] as String,
      frequency: row['frequency'] as String,
      startDate: DbDate.parse(row['start_date'] as String),
      endDate: DbDate.parseNullable(row['end_date']),
      doctorInstructions: row['doctor_instructions'] as String? ?? '',
      personalNotes: row['personal_notes'] as String? ?? '',
    );
  }
}
