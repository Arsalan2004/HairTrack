import 'package:get/get.dart';

import '../../../data/local/local_hair_track_store.dart';
import '../../../data/repositories/treatment_repository.dart';
import '../../doctor_visits/bindings/doctor_visits_binding.dart';
import '../../medication/bindings/medication_binding.dart';
import '../controllers/treatment_controller.dart';

/// Registers Treatment Hub, Medication History, and Doctor Visits dependencies.
class TreatmentBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<TreatmentRepository>()) {
      Get.lazyPut<TreatmentRepository>(
        () => LocalTreatmentRepository(Get.find<LocalHairTrackStore>()),
      );
    }
    if (!Get.isRegistered<TreatmentController>()) {
      Get.lazyPut<TreatmentController>(
        () => TreatmentController(Get.find<TreatmentRepository>()),
      );
    }
    MedicationBinding().dependencies();
    DoctorVisitsBinding().dependencies();
  }
}
