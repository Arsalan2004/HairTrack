/// Represents a hair-loss treatment regimen (active or completed).
class TreatmentModel {
  const TreatmentModel({
    required this.id,
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.startDate,
    this.endDate,
    this.doctorInstructions = '',
    this.personalNotes = '',
  });

  final String id;
  final String name;
  final String dosage;
  final String frequency;
  final DateTime startDate;
  final DateTime? endDate;
  final String doctorInstructions;
  final String personalNotes;

  /// A treatment is active if it has no end date or ends today/in the future.
  bool isActiveAt([DateTime? reference]) {
    final end = endDate;
    if (end == null) return true;
    final now = reference ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final endDay = DateTime(end.year, end.month, end.day);
    return !endDay.isBefore(today);
  }

  TreatmentModel copyWith({
    String? id,
    String? name,
    String? dosage,
    String? frequency,
    DateTime? startDate,
    DateTime? endDate,
    bool clearEndDate = false,
    String? doctorInstructions,
    String? personalNotes,
  }) {
    return TreatmentModel(
      id: id ?? this.id,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      frequency: frequency ?? this.frequency,
      startDate: startDate ?? this.startDate,
      endDate: clearEndDate ? null : (endDate ?? this.endDate),
      doctorInstructions: doctorInstructions ?? this.doctorInstructions,
      personalNotes: personalNotes ?? this.personalNotes,
    );
  }
}
