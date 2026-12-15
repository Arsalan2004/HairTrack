import 'package:get/get.dart';

import '../../../data/local/local_hair_track_store.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/settings_repository.dart';
import '../controllers/settings_controller.dart';

/// Registers Settings and Auth repository dependencies.
class SettingsBinding extends Bindings {
  @override
  void dependencies() {
    final store = Get.find<LocalHairTrackStore>();
    if (!Get.isRegistered<SettingsRepository>()) {
      Get.lazyPut<SettingsRepository>(() => LocalSettingsRepository(store));
    }
    if (!Get.isRegistered<AuthRepository>()) {
      Get.lazyPut<AuthRepository>(() => LocalAuthRepository(store));
    }
    Get.lazyPut<SettingsController>(
      () => SettingsController(
        Get.find<SettingsRepository>(),
        authRepository: Get.find<AuthRepository>(),
      ),
    );
  }
}
