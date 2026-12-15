import 'package:get/get.dart';

import '../../data/local/local_hair_track_store.dart';

/// Global dependency injection entry point for shared Stage 1 services and stores.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<LocalHairTrackStore>()) {
      Get.put<LocalHairTrackStore>(LocalHairTrackStore(), permanent: true);
    }
  }
}
