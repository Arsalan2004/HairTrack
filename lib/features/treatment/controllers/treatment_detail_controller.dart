import 'dart:async';

import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../data/models/treatment_model.dart';
import '../../../data/repositories/treatment_repository.dart';

/// Displays full details for a single treatment and syncs with edits.
class TreatmentDetailController extends GetxController {
  TreatmentDetailController(this._repository, {required this.initialTreatment});

  final TreatmentRepository _repository;
  final TreatmentModel initialTreatment;

  final Rxn<TreatmentModel> treatment = Rxn<TreatmentModel>();
  StreamSubscription<void>? _changesSubscription;

  @override
  void onInit() {
    super.onInit();
    treatment.value = initialTreatment;
    _changesSubscription = _repository.changes.listen((_) async {
      final list = await _repository.fetchTreatments();
      final match = list.firstWhereOrNull((t) => t.id == treatment.value?.id);
      if (match != null) {
        treatment.value = match;
      }
    });
  }

  @override
  void onClose() {
    _changesSubscription?.cancel();
    super.onClose();
  }

  void editTreatment() {
    final current = treatment.value;
    if (current == null) return;
    Get.toNamed(AppRoutes.treatmentForm, arguments: current);
  }

  Future<void> markCompleted() async {
    final current = treatment.value;
    if (current == null) return;
    final now = DateTime.now();
    final yesterday = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(const Duration(days: 1));
    final end = yesterday.isBefore(current.startDate)
        ? current.startDate
        : yesterday;
    final updated = current.copyWith(endDate: end);
    await _repository.saveTreatment(updated);
    treatment.value = updated;
    AppFeedback.showMessage('${current.name} marked as completed.');
  }

  Future<void> deleteTreatment() async {
    final current = treatment.value;
    if (current == null) return;
    await _repository.deleteTreatment(current.id);
    Get.back<void>();
    AppFeedback.showMessage('${current.name} deleted.');
  }
}
