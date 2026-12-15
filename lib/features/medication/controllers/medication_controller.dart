import 'dart:async';

import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../data/models/medication_log_model.dart';
import '../../../data/repositories/medication_repository.dart';

/// Filter options for viewing chronological medication logs.
enum MedicationLogFilter {
  all('All'),
  taken('Taken'),
  missed('Missed');

  const MedicationLogFilter(this.label);

  final String label;
}

/// Manages chronological medication history, adherence metrics, and CRUD actions.
class MedicationController extends GetxController {
  MedicationController(this._repository);

  final MedicationRepository _repository;

  final RxList<MedicationLogModel> logs = <MedicationLogModel>[].obs;
  final Rx<MedicationLogFilter> filter = MedicationLogFilter.all.obs;
  final RxBool isLoading = true.obs;
  final RxnString errorMessage = RxnString();

  StreamSubscription<void>? _changesSubscription;

  @override
  void onInit() {
    super.onInit();
    loadLogs();
    _changesSubscription = _repository.changes.listen((_) {
      loadLogs(silent: true);
    });
  }

  @override
  void onClose() {
    _changesSubscription?.cancel();
    super.onClose();
  }

  int get takenCount => logs.where((l) => l.isTaken).length;

  int get missedCount => logs.where((l) => !l.isTaken).length;

  int get adherencePercent {
    if (logs.isEmpty) return 0;
    return ((takenCount / logs.length) * 100).round();
  }

  List<MedicationLogModel> get filteredLogs => switch (filter.value) {
        MedicationLogFilter.all => logs.toList(),
        MedicationLogFilter.taken => logs.where((l) => l.isTaken).toList(),
        MedicationLogFilter.missed => logs.where((l) => !l.isTaken).toList(),
      };

  Future<void> loadLogs({bool silent = false}) async {
    if (!silent) {
      isLoading.value = true;
    }
    errorMessage.value = null;
    try {
      final fetched = await _repository.fetchLogs();
      logs.assignAll(fetched);
    } catch (_) {
      errorMessage.value =
          'Could not load medication logs. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  void setFilter(MedicationLogFilter value) {
    filter.value = value;
  }

  void openNewLog() {
    Get.toNamed(AppRoutes.medicationForm);
  }

  void editLog(MedicationLogModel log) {
    Get.toNamed(AppRoutes.medicationForm, arguments: log);
  }

  Future<void> toggleStatus(MedicationLogModel log) async {
    final nextStatus =
        log.isTaken ? MedicationStatus.missed : MedicationStatus.taken;
    final updated = log.copyWith(status: nextStatus);
    await _repository.saveLog(updated);
    AppFeedback.showMessage(
      '${log.medicationName} marked as ${nextStatus.label.toLowerCase()}.',
    );
  }

  Future<void> deleteLog(MedicationLogModel log) async {
    await _repository.deleteLog(log.id);
    AppFeedback.showMessage('Medication log removed.');
  }
}
