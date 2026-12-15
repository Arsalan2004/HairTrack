import 'package:get/get.dart';

import '../../../data/local/local_hair_track_store.dart';
import '../../../data/repositories/auth_repository.dart';
import '../controllers/register_controller.dart';

/// Registers AuthRepository and RegisterController dependencies.
class RegisterBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<AuthRepository>()) {
      Get.lazyPut<AuthRepository>(
        () => LocalAuthRepository(Get.find<LocalHairTrackStore>()),
      );
    }
    Get.lazyPut<RegisterController>(
      () => RegisterController(Get.find<AuthRepository>()),
    );
  }
}
