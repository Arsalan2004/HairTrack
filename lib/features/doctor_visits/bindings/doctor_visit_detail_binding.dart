import 'package:get/get.dart';

import '../../../data/local/local_hair_track_store.dart';
import '../../../data/models/doctor_visit_model.dart';
import '../../../data/repositories/doctor_visit_repository.dart';
import '../controllers/doctor_visit_detail_controller.dart';

/// Registers dependencies for viewing a doctor visit in detail.
class DoctorVisitDetailBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<DoctorVisitRepository>()) {
      Get.lazyPut<DoctorVisitRepository>(
        () => LocalDoctorVisitRepository(Get.find<LocalHairTrackStore>()),
      );
    }
    final args = Get.arguments;
    final visit = args is DoctorVisitModel
        ? args
        : DoctorVisitModel(
            id: 'empty',
            appointmentDate: DateTime.now(),
            doctorName: 'Doctor',
          );

    Get.lazyPut<DoctorVisitDetailController>(
      () => DoctorVisitDetailController(
        Get.find<DoctorVisitRepository>(),
        initialVisit: visit,
      ),
    );
  }
}
