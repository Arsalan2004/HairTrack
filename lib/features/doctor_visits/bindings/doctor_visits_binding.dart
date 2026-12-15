import 'package:get/get.dart';

import '../../../data/local/local_hair_track_store.dart';
import '../../../data/repositories/doctor_visit_repository.dart';
import '../controllers/doctor_visits_controller.dart';

/// Registers Doctor Visits repository and listing controller dependencies.
class DoctorVisitsBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<DoctorVisitRepository>()) {
      Get.lazyPut<DoctorVisitRepository>(
        () => LocalDoctorVisitRepository(Get.find<LocalHairTrackStore>()),
      );
    }
    if (!Get.isRegistered<DoctorVisitsController>()) {
      Get.lazyPut<DoctorVisitsController>(
        () => DoctorVisitsController(Get.find<DoctorVisitRepository>()),
      );
    }
  }
}
