import 'package:get/get.dart';

import '../../../data/local/local_hair_track_store.dart';
import '../../../data/models/treatment_model.dart';
import '../../../data/repositories/treatment_repository.dart';
import '../controllers/treatment_detail_controller.dart';

/// Registers dependencies for viewing a treatment plan in detail.
class TreatmentDetailBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<TreatmentRepository>()) {
      Get.lazyPut<TreatmentRepository>(
        () => LocalTreatmentRepository(Get.find<LocalHairTrackStore>()),
      );
    }
    final args = Get.arguments;
    final treatment = args is TreatmentModel
        ? args
        : TreatmentModel(
            id: 'empty',
            name: 'Treatment',
            dosage: '-',
            frequency: '-',
            startDate: DateTime.now(),
          );

    Get.lazyPut<TreatmentDetailController>(
      () => TreatmentDetailController(
        Get.find<TreatmentRepository>(),
        initialTreatment: treatment,
      ),
    );
  }
}
