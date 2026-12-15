import '../../../data/models/doctor_visit_model.dart';
import '../../../data/models/medication_log_model.dart';
import '../../../data/models/photo_category.dart';
import '../../../data/models/photo_session_model.dart';
import '../../../data/models/treatment_model.dart';
import '../../../data/models/user_profile_model.dart';

/// Quick presets for choosing a report date window.
enum ReportRangePreset {
  allTime('All Time'),
  last30Days('Last 30 Days'),
  last90Days('Last 90 Days'),
  custom('Custom Range');

  const ReportRangePreset(this.label);

  final String label;
}

/// User-selected configuration for generating a HairTrack report.
class ReportConfigModel {
  const ReportConfigModel({
    required this.title,
    required this.startDate,
    required this.endDate,
    this.preset = ReportRangePreset.allTime,
    this.includePhotos = true,
    this.includeComparisons = true,
    this.includeTreatments = true,
    this.includeMedications = true,
    this.includeDoctorVisits = true,
  });

  final String title;
  final DateTime startDate;
  final DateTime endDate;
  final ReportRangePreset preset;
  final bool includePhotos;
  final bool includeComparisons;
  final bool includeTreatments;
  final bool includeMedications;
  final bool includeDoctorVisits;
}

/// Pair of earliest and latest photos for one category inside the report range.
class ReportComparisonPair {
  const ReportComparisonPair({
    required this.category,
    required this.beforeSession,
    required this.afterSession,
  });

  final PhotoCategory category;
  final PhotoSessionModel beforeSession;
  final PhotoSessionModel afterSession;
}

/// Consolidated local dataset rendered in both on-screen and PDF reports.
class ReportDataBundle {
  const ReportDataBundle({
    required this.config,
    required this.profile,
    required this.trackingDurationLabel,
    required this.elapsedDays,
    required this.sessions,
    required this.comparisons,
    required this.treatments,
    required this.medicationLogs,
    required this.doctorVisits,
  });

  final ReportConfigModel config;
  final UserProfileModel profile;
  final String trackingDurationLabel;
  final int elapsedDays;
  final List<PhotoSessionModel> sessions;
  final List<ReportComparisonPair> comparisons;
  final List<TreatmentModel> treatments;
  final List<MedicationLogModel> medicationLogs;
  final List<DoctorVisitModel> doctorVisits;

  int get totalPhotos =>
      sessions.fold<int>(0, (sum, session) => sum + session.photoCount);

  int get takenMedicationsCount =>
      medicationLogs.where((log) => log.isTaken).length;

  int get missedMedicationsCount =>
      medicationLogs.where((log) => !log.isTaken).length;
}
