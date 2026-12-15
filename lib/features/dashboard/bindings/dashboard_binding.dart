import 'package:get/get.dart';

import '../../../data/local/local_hair_track_store.dart';
import '../../../data/repositories/dashboard_repository.dart';
import '../controllers/dashboard_controller.dart';

/// Registers the Dashboard repository and controller dependencies.
class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<DashboardRepository>()) {
      Get.lazyPut<DashboardRepository>(
        () => LocalDashboardRepository(Get.find<LocalHairTrackStore>()),
      );
    }
    if (!Get.isRegistered<DashboardController>()) {
      Get.lazyPut<DashboardController>(
        () => DashboardController(Get.find<DashboardRepository>()),
      );
    }
  }
}
