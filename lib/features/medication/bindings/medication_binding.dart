import 'package:get/get.dart';

import '../../../data/local/local_hair_track_store.dart';
import '../../../data/repositories/medication_repository.dart';
import '../controllers/medication_controller.dart';

/// Registers medication repository and controller dependencies.
class MedicationBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<MedicationRepository>()) {
      Get.lazyPut<MedicationRepository>(
        () => LocalMedicationRepository(Get.find<LocalHairTrackStore>()),
      );
    }
    if (!Get.isRegistered<MedicationController>()) {
      Get.lazyPut<MedicationController>(
        () => MedicationController(Get.find<MedicationRepository>()),
      );
    }
  }
}
