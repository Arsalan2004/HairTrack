import 'package:get/get.dart';

import '../../../data/local/local_hair_track_store.dart';
import '../../../data/models/photo_session_model.dart';
import '../../../data/repositories/photo_session_repository.dart';
import '../controllers/photo_session_detail_controller.dart';

/// Registers dependencies for viewing a specific photo session.
class PhotoSessionDetailBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<PhotoSessionRepository>()) {
      Get.lazyPut<PhotoSessionRepository>(
        () => LocalPhotoSessionRepository(Get.find<LocalHairTrackStore>()),
      );
    }
    final args = Get.arguments;
    final session = args is PhotoSessionModel
        ? args
        : PhotoSessionModel(
            id: 'empty',
            date: DateTime.now(),
            weekNumber: 1,
            photos: const {},
          );

    Get.lazyPut<PhotoSessionDetailController>(
      () => PhotoSessionDetailController(
        Get.find<PhotoSessionRepository>(),
        initialSession: session,
      ),
    );
  }
}
