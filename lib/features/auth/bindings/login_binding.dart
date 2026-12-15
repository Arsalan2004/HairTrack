import 'package:get/get.dart';

import '../../../data/local/local_hair_track_store.dart';
import '../../../data/repositories/auth_repository.dart';
import '../controllers/login_controller.dart';

/// Registers AuthRepository and LoginController dependencies.
class LoginBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<AuthRepository>()) {
      Get.lazyPut<AuthRepository>(
        () => LocalAuthRepository(Get.find<LocalHairTrackStore>()),
      );
    }
    Get.lazyPut<LoginController>(
      () => LoginController(Get.find<AuthRepository>()),
    );
  }
}
