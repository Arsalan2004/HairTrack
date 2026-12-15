import 'package:get/get.dart';

import '../../../data/local/local_hair_track_store.dart';
import '../../../data/repositories/photo_session_repository.dart';
import '../controllers/comparison_controller.dart';

/// Registers Comparison dependencies using the shared photo session repository.
class ComparisonBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<PhotoSessionRepository>()) {
      Get.lazyPut<PhotoSessionRepository>(
        () => LocalPhotoSessionRepository(Get.find<LocalHairTrackStore>()),
      );
    }
    if (!Get.isRegistered<ComparisonController>()) {
      Get.lazyPut<ComparisonController>(
        () => ComparisonController(Get.find<PhotoSessionRepository>()),
      );
    }
  }
}
