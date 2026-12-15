import 'package:get/get.dart';

import '../../../core/services/report_export_service.dart';
import '../../../data/local/local_hair_track_store.dart';
import '../../../data/repositories/doctor_visit_repository.dart';
import '../../../data/repositories/medication_repository.dart';
import '../../../data/repositories/photo_session_repository.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/repositories/treatment_repository.dart';
import '../controllers/reports_controller.dart';
import '../services/report_pdf_generator.dart';

/// Registers all local repositories, PDF generator, and export service for Reports.
class ReportsBinding extends Bindings {
  @override
  void dependencies() {
    final store = Get.find<LocalHairTrackStore>();

    if (!Get.isRegistered<SettingsRepository>()) {
      Get.lazyPut<SettingsRepository>(() => LocalSettingsRepository(store));
    }
    if (!Get.isRegistered<PhotoSessionRepository>()) {
      Get.lazyPut<PhotoSessionRepository>(
        () => LocalPhotoSessionRepository(store),
      );
    }
    if (!Get.isRegistered<TreatmentRepository>()) {
      Get.lazyPut<TreatmentRepository>(() => LocalTreatmentRepository(store));
    }
    if (!Get.isRegistered<MedicationRepository>()) {
      Get.lazyPut<MedicationRepository>(
        () => LocalMedicationRepository(store),
      );
    }
    if (!Get.isRegistered<DoctorVisitRepository>()) {
      Get.lazyPut<DoctorVisitRepository>(
        () => LocalDoctorVisitRepository(store),
      );
    }
    if (!Get.isRegistered<ReportPdfGenerator>()) {
      Get.lazyPut<ReportPdfGenerator>(ReportPdfGenerator.new);
    }
    if (!Get.isRegistered<ReportExportService>()) {
      Get.lazyPut<ReportExportService>(DeviceReportExportService.new);
    }
    if (!Get.isRegistered<ReportsController>()) {
      Get.lazyPut<ReportsController>(
        () => ReportsController(
          settingsRepository: Get.find<SettingsRepository>(),
          photoSessionRepository: Get.find<PhotoSessionRepository>(),
          treatmentRepository: Get.find<TreatmentRepository>(),
          medicationRepository: Get.find<MedicationRepository>(),
          doctorVisitRepository: Get.find<DoctorVisitRepository>(),
          pdfGenerator: Get.find<ReportPdfGenerator>(),
          exportService: Get.find<ReportExportService>(),
        ),
      );
    }
  }
}
