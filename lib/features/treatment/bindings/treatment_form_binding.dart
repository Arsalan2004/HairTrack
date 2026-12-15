import 'package:get/get.dart';

import '../../../data/local/local_hair_track_store.dart';
import '../../../data/models/treatment_model.dart';
import '../../../data/repositories/treatment_repository.dart';
import '../controllers/treatment_form_controller.dart';

/// Registers dependencies for creating or editing a treatment plan.
class TreatmentFormBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<TreatmentRepository>()) {
      Get.lazyPut<TreatmentRepository>(
        () => LocalTreatmentRepository(Get.find<LocalHairTrackStore>()),
      );
    }
    final args = Get.arguments;
    final initialTreatment = args is TreatmentModel ? args : null;

    Get.lazyPut<TreatmentFormController>(
      () => TreatmentFormController(
        Get.find<TreatmentRepository>(),
        initialTreatment: initialTreatment,
      ),
    );
  }
}
