/// Supported file types for doctor-shared prescriptions.
enum PrescriptionFileType {
  image('Image'),
  pdf('PDF');

  const PrescriptionFileType(this.label);

  final String label;
}

/// Local attachment metadata for a doctor-shared prescription (image or PDF).
class PrescriptionAttachment {
  const PrescriptionAttachment({
    required this.id,
    required this.path,
    required this.fileName,
    required this.type,
  });

  final String id;
  final String path;
  final String fileName;
  final PrescriptionFileType type;

  bool get isPdf => type == PrescriptionFileType.pdf;
}

/// Represents a dermatology or hair-specialist doctor appointment record.
class DoctorVisitModel {
  const DoctorVisitModel({
    required this.id,
    required this.appointmentDate,
    required this.doctorName,
    this.observations = '',
    this.doctorInstructions = '',
    this.nextAppointmentDate,
    this.notes = '',
    this.prescriptions = const [],
  });

  final String id;
  final DateTime appointmentDate;
  final String doctorName;
  final String observations;
  final String doctorInstructions;
  final DateTime? nextAppointmentDate;
  final String notes;
  final List<PrescriptionAttachment> prescriptions;

  DoctorVisitModel copyWith({
    String? id,
    DateTime? appointmentDate,
    String? doctorName,
    String? observations,
    String? doctorInstructions,
    DateTime? nextAppointmentDate,
    bool clearNextAppointmentDate = false,
    String? notes,
    List<PrescriptionAttachment>? prescriptions,
  }) {
    return DoctorVisitModel(
      id: id ?? this.id,
      appointmentDate: appointmentDate ?? this.appointmentDate,
      doctorName: doctorName ?? this.doctorName,
      observations: observations ?? this.observations,
      doctorInstructions: doctorInstructions ?? this.doctorInstructions,
      nextAppointmentDate: clearNextAppointmentDate
          ? null
          : (nextAppointmentDate ?? this.nextAppointmentDate),
      notes: notes ?? this.notes,
      prescriptions: prescriptions ?? this.prescriptions,
    );
  }
}
