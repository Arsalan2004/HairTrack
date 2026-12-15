import 'package:get/get.dart';

import '../../../data/local/local_hair_track_store.dart';
import '../../../data/models/medication_log_model.dart';
import '../../../data/repositories/medication_repository.dart';
import '../../../data/repositories/treatment_repository.dart';
import '../controllers/medication_form_controller.dart';

/// Registers dependencies for creating or editing a medication log.
class MedicationFormBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<MedicationRepository>()) {
      Get.lazyPut<MedicationRepository>(
        () => LocalMedicationRepository(Get.find<LocalHairTrackStore>()),
      );
    }
    if (!Get.isRegistered<TreatmentRepository>()) {
      Get.lazyPut<TreatmentRepository>(
        () => LocalTreatmentRepository(Get.find<LocalHairTrackStore>()),
      );
    }
    final args = Get.arguments;
    final initialLog = args is MedicationLogModel ? args : null;

    Get.lazyPut<MedicationFormController>(
      () => MedicationFormController(
        Get.find<MedicationRepository>(),
        Get.find<TreatmentRepository>(),
        initialLog: initialLog,
      ),
    );
  }
}
