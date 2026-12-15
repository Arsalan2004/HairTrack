import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/services/report_export_service.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/doctor_visit_model.dart';
import '../../../data/models/medication_log_model.dart';
import '../../../data/models/photo_category.dart';
import '../../../data/models/photo_session_model.dart';
import '../../../data/models/treatment_model.dart';
import '../../../data/models/user_profile_model.dart';
import '../../../data/repositories/doctor_visit_repository.dart';
import '../../../data/repositories/medication_repository.dart';
import '../../../data/repositories/photo_session_repository.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/repositories/treatment_repository.dart';
import '../models/report_models.dart';
import '../services/report_pdf_generator.dart';
import '../views/report_pdf_preview_view.dart';

/// Manages report configuration, filtered data aggregation, and PDF export actions.
class ReportsController extends GetxController {
  ReportsController({
    required this.settingsRepository,
    required this.photoSessionRepository,
    required this.treatmentRepository,
    required this.medicationRepository,
    required this.doctorVisitRepository,
    required this.pdfGenerator,
    required this.exportService,
  });

  final SettingsRepository settingsRepository;
  final PhotoSessionRepository photoSessionRepository;
  final TreatmentRepository treatmentRepository;
  final MedicationRepository medicationRepository;
  final DoctorVisitRepository doctorVisitRepository;
  final ReportPdfGenerator pdfGenerator;
  final ReportExportService exportService;

  final TextEditingController titleController = TextEditingController(
    text: 'HairTrack Progress Report',
  );
  final RxString reportTitle = 'HairTrack Progress Report'.obs;

  final Rx<ReportRangePreset> preset = ReportRangePreset.allTime.obs;
  late final Rx<DateTime> startDate;
  late final Rx<DateTime> endDate;

  final RxBool includePhotos = true.obs;
  final RxBool includeComparisons = true.obs;
  final RxBool includeTreatments = true.obs;
  final RxBool includeMedications = true.obs;
  final RxBool includeDoctorVisits = true.obs;

  final RxBool isLoading = true.obs;
  final RxBool isGeneratingPdf = false.obs;
  final RxnString errorMessage = RxnString();

  final Rxn<UserProfileModel> _profile = Rxn<UserProfileModel>();
  final RxList<PhotoSessionModel> _sessions = <PhotoSessionModel>[].obs;
  final RxList<TreatmentModel> _treatments = <TreatmentModel>[].obs;
  final RxList<MedicationLogModel> _medicationLogs = <MedicationLogModel>[].obs;
  final RxList<DoctorVisitModel> _doctorVisits = <DoctorVisitModel>[].obs;

  final List<StreamSubscription<void>> _subscriptions = [];

  @override
  void onInit() {
    super.onInit();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    startDate = today.subtract(const Duration(days: 90)).obs;
    endDate = today.obs;

    titleController.addListener(() {
      final trimmed = titleController.text.trim();
      reportTitle.value = trimmed.isEmpty
          ? 'HairTrack Progress Report'
          : trimmed;
    });

    loadReportData(applyAllTimeDates: true);

    for (final stream in [
      settingsRepository.changes,
      photoSessionRepository.changes,
      treatmentRepository.changes,
      medicationRepository.changes,
      doctorVisitRepository.changes,
    ]) {
      _subscriptions.add(stream.listen((_) => loadReportData(silent: true)));
    }
  }

  @override
  void onClose() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    titleController.dispose();
    super.onClose();
  }

  Future<void> loadReportData({
    bool silent = false,
    bool applyAllTimeDates = false,
  }) async {
    if (!silent) {
      isLoading.value = true;
    }
    errorMessage.value = null;
    try {
      final results = await Future.wait<dynamic>([
        settingsRepository.fetchProfile(),
        photoSessionRepository.fetchSessions(),
        treatmentRepository.fetchTreatments(),
        medicationRepository.fetchLogs(),
        doctorVisitRepository.fetchVisits(),
      ]);
      if (isClosed) return;

      _profile.value = results[0] as UserProfileModel;
      _sessions.assignAll(results[1] as List<PhotoSessionModel>);
      _treatments.assignAll(results[2] as List<TreatmentModel>);
      _medicationLogs.assignAll(results[3] as List<MedicationLogModel>);
      _doctorVisits.assignAll(results[4] as List<DoctorVisitModel>);

      if (applyAllTimeDates || preset.value == ReportRangePreset.allTime) {
        _applyPresetDates(ReportRangePreset.allTime);
      }
    } catch (_) {
      if (isClosed) return;
      errorMessage.value = 'Could not compile report data. Please try again.';
    } finally {
      if (!isClosed) {
        isLoading.value = false;
      }
    }
  }

  void selectPreset(ReportRangePreset value) {
    preset.value = value;
    if (value != ReportRangePreset.custom) {
      _applyPresetDates(value);
    }
  }

  void setCustomStartDate(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    preset.value = ReportRangePreset.custom;
    startDate.value = normalized;
    if (endDate.value.isBefore(normalized)) {
      endDate.value = normalized;
    }
  }

  void setCustomEndDate(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    preset.value = ReportRangePreset.custom;
    endDate.value = normalized;
    if (startDate.value.isAfter(normalized)) {
      startDate.value = normalized;
    }
  }

  void _applyPresetDates(ReportRangePreset value) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    switch (value) {
      case ReportRangePreset.allTime:
        final profileStart =
            _profile.value?.treatmentStartDate ??
            today.subtract(const Duration(days: 84));
        startDate.value = DateTime(
          profileStart.year,
          profileStart.month,
          profileStart.day,
        );
        endDate.value = today;
      case ReportRangePreset.last30Days:
        startDate.value = today.subtract(const Duration(days: 30));
        endDate.value = today;
      case ReportRangePreset.last90Days:
        startDate.value = today.subtract(const Duration(days: 90));
        endDate.value = today;
      case ReportRangePreset.custom:
        break;
    }
  }

  ReportDataBundle? get bundle {
    final profile = _profile.value;
    if (profile == null) return null;

    final start = startDate.value;
    final end = endDate.value;

    final filteredSessions =
        _sessions.where((s) => _inRange(s.date, start, end)).toList()
          ..sort((a, b) => b.date.compareTo(a.date));

    final chronologicalSessions = List<PhotoSessionModel>.from(filteredSessions)
      ..sort((a, b) => a.date.compareTo(b.date));

    final comparisons = <ReportComparisonPair>[];
    for (final category in PhotoCategory.values) {
      final matching = chronologicalSessions
          .where((s) => s.photos.containsKey(category))
          .toList();
      if (matching.length >= 2) {
        comparisons.add(
          ReportComparisonPair(
            category: category,
            beforeSession: matching.first,
            afterSession: matching.last,
          ),
        );
      }
    }

    final filteredTreatments = _treatments.where((t) {
      final tStart = DateTime(
        t.startDate.year,
        t.startDate.month,
        t.startDate.day,
      );
      final tEnd = t.endDate == null
          ? DateTime(2100)
          : DateTime(t.endDate!.year, t.endDate!.month, t.endDate!.day);
      return !tStart.isAfter(end) && !tEnd.isBefore(start);
    }).toList();

    final filteredLogs =
        _medicationLogs.where((l) => _inRange(l.date, start, end)).toList()
          ..sort((a, b) => b.date.compareTo(a.date));

    final filteredVisits =
        _doctorVisits
            .where((v) => _inRange(v.appointmentDate, start, end))
            .toList()
          ..sort((a, b) => b.appointmentDate.compareTo(a.appointmentDate));

    final config = ReportConfigModel(
      title: reportTitle.value,
      startDate: start,
      endDate: end,
      preset: preset.value,
      includePhotos: includePhotos.value,
      includeComparisons: includeComparisons.value,
      includeTreatments: includeTreatments.value,
      includeMedications: includeMedications.value,
      includeDoctorVisits: includeDoctorVisits.value,
    );

    return ReportDataBundle(
      config: config,
      profile: profile,
      trackingDurationLabel: DateFormatter.formatTrackingDuration(
        profile.treatmentStartDate,
      ),
      elapsedDays: DateFormatter.elapsedDays(profile.treatmentStartDate),
      sessions: filteredSessions,
      comparisons: comparisons,
      treatments: filteredTreatments,
      medicationLogs: filteredLogs,
      doctorVisits: filteredVisits,
    );
  }

  bool _inRange(DateTime value, DateTime start, DateTime end) {
    final day = DateTime(value.year, value.month, value.day);
    return !day.isBefore(start) && !day.isAfter(end);
  }

  String get suggestedFileName {
    final slug = reportTitle.value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    final prefix = slug.isEmpty ? 'hairtrack_report' : slug;
    return '$prefix.pdf';
  }

  Future<void> openPdfPreview() async {
    final activeBundle = bundle;
    if (activeBundle == null) return;

    isGeneratingPdf.value = true;
    try {
      final bytes = await pdfGenerator.generate(activeBundle);
      Get.to<void>(
        () => ReportPdfPreviewView(
          title: activeBundle.config.title,
          fileName: suggestedFileName,
          pdfBytes: bytes,
          onShare: () => shareBytes(bytes),
          onSave: () => saveBytes(bytes),
          onPrint: () => printBytes(bytes, activeBundle.config.title),
        ),
      );
    } catch (_) {
      AppFeedback.showMessage('Could not generate PDF preview.');
    } finally {
      isGeneratingPdf.value = false;
    }
  }

  Future<void> shareReport() async {
    final activeBundle = bundle;
    if (activeBundle == null) return;
    isGeneratingPdf.value = true;
    try {
      final bytes = await pdfGenerator.generate(activeBundle);
      await shareBytes(bytes);
    } finally {
      isGeneratingPdf.value = false;
    }
  }

  Future<void> saveReport() async {
    final activeBundle = bundle;
    if (activeBundle == null) return;
    isGeneratingPdf.value = true;
    try {
      final bytes = await pdfGenerator.generate(activeBundle);
      await saveBytes(bytes);
    } finally {
      isGeneratingPdf.value = false;
    }
  }

  Future<void> printReport() async {
    final activeBundle = bundle;
    if (activeBundle == null) return;
    isGeneratingPdf.value = true;
    try {
      final bytes = await pdfGenerator.generate(activeBundle);
      await printBytes(bytes, activeBundle.config.title);
    } finally {
      isGeneratingPdf.value = false;
    }
  }

  Future<void> shareBytes(dynamic bytes) async {
    try {
      await exportService.sharePdf(bytes, suggestedFileName);
    } on ReportExportException catch (error) {
      AppFeedback.showMessage(error.message);
    }
  }

  Future<void> saveBytes(dynamic bytes) async {
    try {
      final savedPath = await exportService.savePdf(bytes, suggestedFileName);
      AppFeedback.showMessage('PDF saved locally: $savedPath');
    } on ReportExportException catch (error) {
      AppFeedback.showMessage(error.message);
    }
  }

  Future<void> printBytes(dynamic bytes, String title) async {
    try {
      await exportService.printPdf(bytes, title);
    } on ReportExportException catch (error) {
      AppFeedback.showMessage(error.message);
    }
  }

  void openSettings() {
    Get.toNamed(AppRoutes.settings);
  }
}
