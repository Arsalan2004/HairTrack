import 'package:get/get.dart';

import '../../../core/services/photo_picker_service.dart';
import '../../../data/local/local_hair_track_store.dart';
import '../../../data/models/photo_session_model.dart';
import '../../../data/repositories/photo_session_repository.dart';
import '../controllers/photo_session_form_controller.dart';

/// Registers dependencies for creating or editing a photo session.
class PhotoSessionFormBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<PhotoSessionRepository>()) {
      Get.lazyPut<PhotoSessionRepository>(
        () => LocalPhotoSessionRepository(Get.find<LocalHairTrackStore>()),
      );
    }
    if (!Get.isRegistered<PhotoPickerService>()) {
      Get.lazyPut<PhotoPickerService>(DevicePhotoPickerService.new);
    }
    final args = Get.arguments;
    final initialSession = args is PhotoSessionModel ? args : null;

    Get.lazyPut<PhotoSessionFormController>(
      () => PhotoSessionFormController(
        Get.find<PhotoSessionRepository>(),
        Get.find<PhotoPickerService>(),
        initialSession: initialSession,
      ),
    );
  }
}
