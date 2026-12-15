import 'dart:async';

import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../data/models/doctor_visit_model.dart';
import '../../../data/repositories/doctor_visit_repository.dart';

/// Displays full details of a doctor appointment and stays synced with edits.
class DoctorVisitDetailController extends GetxController {
  DoctorVisitDetailController(
    this._repository, {
    required this.initialVisit,
  });

  final DoctorVisitRepository _repository;
  final DoctorVisitModel initialVisit;

  final Rxn<DoctorVisitModel> visit = Rxn<DoctorVisitModel>();
  StreamSubscription<void>? _changesSubscription;

  @override
  void onInit() {
    super.onInit();
    visit.value = initialVisit;
    _changesSubscription = _repository.changes.listen((_) async {
      final list = await _repository.fetchVisits();
      final match = list.firstWhereOrNull((v) => v.id == visit.value?.id);
      if (match != null) {
        visit.value = match;
      }
    });
  }

  @override
  void onClose() {
    _changesSubscription?.cancel();
    super.onClose();
  }

  void editVisit() {
    final current = visit.value;
    if (current == null) return;
    Get.toNamed(AppRoutes.doctorVisitForm, arguments: current);
  }

  Future<void> deleteVisit() async {
    final current = visit.value;
    if (current == null) return;
    await _repository.deleteVisit(current.id);
    Get.back<void>();
    AppFeedback.showMessage('Appointment with ${current.doctorName} deleted.');
  }
}
