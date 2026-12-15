import 'dart:async';

import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../data/models/doctor_visit_model.dart';
import '../../../data/repositories/doctor_visit_repository.dart';

/// Manages chronological doctor visit listings and appointment CRUD actions.
class DoctorVisitsController extends GetxController {
  DoctorVisitsController(this._repository);

  final DoctorVisitRepository _repository;

  final RxList<DoctorVisitModel> visits = <DoctorVisitModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxnString errorMessage = RxnString();

  StreamSubscription<void>? _changesSubscription;

  @override
  void onInit() {
    super.onInit();
    loadVisits();
    _changesSubscription = _repository.changes.listen((_) {
      loadVisits(silent: true);
    });
  }

  @override
  void onClose() {
    _changesSubscription?.cancel();
    super.onClose();
  }

  /// Returns the earliest upcoming scheduled follow-up date across visits.
  DoctorVisitModel? get upcomingFollowUpVisit {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final candidates = visits.where((visit) {
      final next = visit.nextAppointmentDate;
      if (next == null) return false;
      final nextDay = DateTime(next.year, next.month, next.day);
      return !nextDay.isBefore(today);
    }).toList();

    if (candidates.isEmpty) return null;
    candidates.sort(
      (a, b) => a.nextAppointmentDate!.compareTo(b.nextAppointmentDate!),
    );
    return candidates.first;
  }

  Future<void> loadVisits({bool silent = false}) async {
    if (!silent) {
      isLoading.value = true;
    }
    errorMessage.value = null;
    try {
      final fetched = await _repository.fetchVisits();
      visits.assignAll(fetched);
    } catch (_) {
      errorMessage.value =
          'Could not load doctor visit records. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  void openNewVisit() {
    Get.toNamed(AppRoutes.doctorVisitForm);
  }

  void openVisitDetail(DoctorVisitModel visit) {
    Get.toNamed(AppRoutes.doctorVisitDetail, arguments: visit);
  }

  void editVisit(DoctorVisitModel visit) {
    Get.toNamed(AppRoutes.doctorVisitForm, arguments: visit);
  }

  Future<void> deleteVisit(DoctorVisitModel visit) async {
    await _repository.deleteVisit(visit.id);
    AppFeedback.showMessage('Appointment with ${visit.doctorName} deleted.');
  }
}
