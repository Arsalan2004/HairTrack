import 'package:get/get.dart';

import '../../../core/services/photo_picker_service.dart';
import '../../../core/services/prescription_picker_service.dart';
import '../../../data/local/local_hair_track_store.dart';
import '../../../data/models/doctor_visit_model.dart';
import '../../../data/repositories/doctor_visit_repository.dart';
import '../controllers/doctor_visit_form_controller.dart';

/// Registers dependencies for creating or editing a doctor visit.
class DoctorVisitFormBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<DoctorVisitRepository>()) {
      Get.lazyPut<DoctorVisitRepository>(
        () => LocalDoctorVisitRepository(Get.find<LocalHairTrackStore>()),
      );
    }
    if (!Get.isRegistered<PhotoPickerService>()) {
      Get.lazyPut<PhotoPickerService>(DevicePhotoPickerService.new);
    }
    if (!Get.isRegistered<PrescriptionPickerService>()) {
      Get.lazyPut<PrescriptionPickerService>(
        () => DevicePrescriptionPickerService(
          photoPickerService: Get.find<PhotoPickerService>(),
        ),
      );
    }
    final args = Get.arguments;
    final initialVisit = args is DoctorVisitModel ? args : null;

    Get.lazyPut<DoctorVisitFormController>(
      () => DoctorVisitFormController(
        Get.find<DoctorVisitRepository>(),
        Get.find<PrescriptionPickerService>(),
        initialVisit: initialVisit,
      ),
    );
  }
}
