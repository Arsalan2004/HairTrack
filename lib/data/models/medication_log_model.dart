/// Adherence status for a daily medication or topical application entry.
enum MedicationStatus {
  taken('Taken'),
  missed('Missed');

  const MedicationStatus(this.label);

  final String label;
}

/// Represents a single chronological medication intake log entry.
class MedicationLogModel {
  const MedicationLogModel({
    required this.id,
    required this.medicationName,
    required this.date,
    required this.status,
    this.notes = '',
  });

  final String id;
  final String medicationName;
  final DateTime date;
  final MedicationStatus status;
  final String notes;

  bool get isTaken => status == MedicationStatus.taken;

  MedicationLogModel copyWith({
    String? id,
    String? medicationName,
    DateTime? date,
    MedicationStatus? status,
    String? notes,
  }) {
    return MedicationLogModel(
      id: id ?? this.id,
      medicationName: medicationName ?? this.medicationName,
      date: date ?? this.date,
      status: status ?? this.status,
      notes: notes ?? this.notes,
    );
  }
}
