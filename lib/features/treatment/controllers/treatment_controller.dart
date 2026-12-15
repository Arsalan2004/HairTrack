import 'dart:async';

import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../data/models/treatment_model.dart';
import '../../../data/repositories/treatment_repository.dart';

/// Top-level sections hosted inside the Treatment tab.
enum TreatmentHubSection {
  treatments('Treatments'),
  medications('Medication'),
  visits('Visits');

  const TreatmentHubSection(this.label);

  final String label;
}

/// Filter options for viewing active vs. completed treatments.
enum TreatmentFilter {
  active('Active'),
  completed('Completed'),
  all('All');

  const TreatmentFilter(this.label);

  final String label;
}

/// Manages Treatment Hub navigation, filtering, and CRUD actions.
class TreatmentController extends GetxController {
  TreatmentController(this._repository);

  final TreatmentRepository _repository;

  final Rx<TreatmentHubSection> activeSection =
      TreatmentHubSection.treatments.obs;
  final Rx<TreatmentFilter> filter = TreatmentFilter.active.obs;
  final RxList<TreatmentModel> treatments = <TreatmentModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxnString errorMessage = RxnString();

  StreamSubscription<void>? _changesSubscription;

  @override
  void onInit() {
    super.onInit();
    loadTreatments();
    _changesSubscription = _repository.changes.listen((_) {
      loadTreatments(silent: true);
    });
  }

  @override
  void onClose() {
    _changesSubscription?.cancel();
    super.onClose();
  }

  List<TreatmentModel> get activeTreatments =>
      treatments.where((t) => t.isActiveAt()).toList();

  List<TreatmentModel> get completedTreatments =>
      treatments.where((t) => !t.isActiveAt()).toList();

  List<TreatmentModel> get filteredTreatments => switch (filter.value) {
        TreatmentFilter.active => activeTreatments,
        TreatmentFilter.completed => completedTreatments,
        TreatmentFilter.all => treatments.toList(),
      };

  int countForFilter(TreatmentFilter item) => switch (item) {
        TreatmentFilter.active => activeTreatments.length,
        TreatmentFilter.completed => completedTreatments.length,
        TreatmentFilter.all => treatments.length,
      };

  Future<void> loadTreatments({bool silent = false}) async {
    if (!silent) {
      isLoading.value = true;
    }
    errorMessage.value = null;
    try {
      final fetched = await _repository.fetchTreatments();
      treatments.assignAll(fetched);
    } catch (_) {
      errorMessage.value =
          'Could not load your treatment records. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  void setSection(TreatmentHubSection section) {
    activeSection.value = section;
  }

  void setFilter(TreatmentFilter value) {
    filter.value = value;
  }

  void openNewTreatment() {
    Get.toNamed(AppRoutes.treatmentForm);
  }

  void openTreatmentDetail(TreatmentModel treatment) {
    Get.toNamed(AppRoutes.treatmentDetail, arguments: treatment);
  }

  void editTreatment(TreatmentModel treatment) {
    Get.toNamed(AppRoutes.treatmentForm, arguments: treatment);
  }

  Future<void> markCompleted(TreatmentModel treatment) async {
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day)
        .subtract(const Duration(days: 1));
    final end = yesterday.isBefore(treatment.startDate)
        ? treatment.startDate
        : yesterday;
    final updated = treatment.copyWith(endDate: end);
    await _repository.saveTreatment(updated);
    AppFeedback.showMessage('${treatment.name} marked as completed.');
  }

  Future<void> deleteTreatment(TreatmentModel treatment) async {
    await _repository.deleteTreatment(treatment.id);
    AppFeedback.showMessage('${treatment.name} removed.');
  }

  void openSettings() {
    Get.toNamed(AppRoutes.settings);
  }
}
