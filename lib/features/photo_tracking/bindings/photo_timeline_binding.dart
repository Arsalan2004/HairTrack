import 'package:get/get.dart';

import '../../../data/local/local_hair_track_store.dart';
import '../../../data/repositories/photo_session_repository.dart';
import '../controllers/photo_timeline_controller.dart';

/// Registers shared photo session repository and timeline controller.
class PhotoTimelineBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<PhotoSessionRepository>()) {
      Get.lazyPut<PhotoSessionRepository>(
        () => LocalPhotoSessionRepository(Get.find<LocalHairTrackStore>()),
      );
    }
    if (!Get.isRegistered<PhotoTimelineController>()) {
      Get.lazyPut<PhotoTimelineController>(
        () => PhotoTimelineController(Get.find<PhotoSessionRepository>()),
      );
    }
  }
}
