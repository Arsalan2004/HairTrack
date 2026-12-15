import 'package:get/get.dart';

import '../../../data/local/local_hair_track_store.dart';
import '../../../data/repositories/dashboard_repository.dart';
import '../../../data/repositories/photo_session_repository.dart';
import '../../../data/repositories/settings_repository.dart';
import '../controllers/dashboard_controller.dart';

/// Registers the Dashboard repository and controller dependencies.
///
/// The dashboard is built from the settings and photo session repositories,
/// so it follows whichever versions (local or Supabase) are registered.
class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<SettingsRepository>()) {
      Get.lazyPut<SettingsRepository>(
        () => LocalSettingsRepository(Get.find<LocalHairTrackStore>()),
      );
    }
    if (!Get.isRegistered<PhotoSessionRepository>()) {
      Get.lazyPut<PhotoSessionRepository>(
        () => LocalPhotoSessionRepository(Get.find<LocalHairTrackStore>()),
      );
    }
    if (!Get.isRegistered<DashboardRepository>()) {
      Get.lazyPut<DashboardRepository>(
        () => CombinedDashboardRepository(
          settingsRepository: Get.find<SettingsRepository>(),
          photoSessionRepository: Get.find<PhotoSessionRepository>(),
        ),
      );
    }
    if (!Get.isRegistered<DashboardController>()) {
      Get.lazyPut<DashboardController>(
        () => DashboardController(Get.find<DashboardRepository>()),
      );
    }
  }
}
