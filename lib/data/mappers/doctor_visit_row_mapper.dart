import '../../core/utils/db_date.dart';
import '../models/doctor_visit_model.dart';

/// Maps [DoctorVisitModel] to and from `doctor_visits` and its child
/// `prescription_attachments` rows.
///
/// Attachment paths in the model are storage paths once saved to Supabase.
abstract final class DoctorVisitRowMapper {
  /// Name of the nested relation in a
  /// `select('*, prescription_attachments(*)')` query.
  static const String attachmentsRelation = 'prescription_attachments';

  static Map<String, dynamic> toRow(DoctorVisitModel visit, String userId) {
    return {
      'id': visit.id,
      'user_id': userId,
      'appointment_date': DbDate.format(visit.appointmentDate),
      'doctor_name': visit.doctorName,
      'observations': visit.observations,
      'doctor_instructions': visit.doctorInstructions,
      'next_appointment_date': DbDate.formatNullable(visit.nextAppointmentDate),
      'notes': visit.notes,
    };
  }

  /// A `prescription_attachments` row. [storagePath] is the uploaded object
  /// path, which replaces the local file path held in [attachment].
  static Map<String, dynamic> attachmentToRow(
    PrescriptionAttachment attachment, {
    required String visitId,
    required String userId,
    required String storagePath,
  }) {
    return {
      'id': attachment.id,
      'visit_id': visitId,
      'user_id': userId,
      'storage_path': storagePath,
      'file_name': attachment.fileName,
      'file_type': attachment.type.name,
    };
  }

  static PrescriptionAttachment attachmentFromRow(Map<String, dynamic> row) {
    return PrescriptionAttachment(
      id: row['id'] as String,
      path: row['storage_path'] as String,
      fileName: row['file_name'] as String,
      type: PrescriptionFileType.values.byName(row['file_type'] as String),
    );
  }

  /// Builds a visit from a row with nested [attachmentsRelation] rows, keeping
  /// the order the query returned them in.
  static DoctorVisitModel fromRow(Map<String, dynamic> row) {
    final attachmentRows =
        (row[attachmentsRelation] as List<dynamic>? ?? const [])
            .cast<Map<String, dynamic>>();
    return DoctorVisitModel(
      id: row['id'] as String,
      appointmentDate: DbDate.parse(row['appointment_date'] as String),
      doctorName: row['doctor_name'] as String,
      observations: row['observations'] as String? ?? '',
      doctorInstructions: row['doctor_instructions'] as String? ?? '',
      nextAppointmentDate: DbDate.parseNullable(row['next_appointment_date']),
      notes: row['notes'] as String? ?? '',
      prescriptions: attachmentRows.map(attachmentFromRow).toList(),
    );
  }
}
