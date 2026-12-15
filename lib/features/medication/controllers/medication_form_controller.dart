import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/utils/app_feedback.dart';
import '../../../data/models/medication_log_model.dart';
import '../../../data/repositories/medication_repository.dart';
import '../../../data/repositories/treatment_repository.dart';
import '../../../core/utils/id_generator.dart';

/// Handles adding or editing a medication intake log locally in memory.
class MedicationFormController extends GetxController {
  MedicationFormController(
    this._medicationRepository,
    this._treatmentRepository, {
    this.initialLog,
  });

  final MedicationRepository _medicationRepository;
  final TreatmentRepository _treatmentRepository;
  final MedicationLogModel? initialLog;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  late final TextEditingController medicationNameController;
  late final TextEditingController notesController;
  late final Rx<DateTime> selectedDate;
  late final Rx<MedicationStatus> status;

  final RxList<String> suggestedMedications = <String>[].obs;
  final RxBool isSaving = false.obs;
  final RxnString validationError = RxnString();

  bool get isEditing => initialLog != null;

  @override
  void onInit() {
    super.onInit();
    final existing = initialLog;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    medicationNameController = TextEditingController(
      text: existing?.medicationName ?? '',
    );
    notesController = TextEditingController(text: existing?.notes ?? '');
    selectedDate = (existing?.date ?? today).obs;
    status = (existing?.status ?? MedicationStatus.taken).obs;

    _loadSuggestions();
  }

  @override
  void onClose() {
    medicationNameController.dispose();
    notesController.dispose();
    super.onClose();
  }

  Future<void> _loadSuggestions() async {
    final treatments = await _treatmentRepository.fetchTreatments();
    final names = treatments.map((t) => t.name).toSet().toList();
    suggestedMedications.assignAll(names);
  }

  void applySuggestion(String name) {
    medicationNameController.text = name;
  }

  void updateDate(DateTime date) {
    selectedDate.value = DateTime(date.year, date.month, date.day);
  }

  void updateStatus(MedicationStatus newStatus) {
    status.value = newStatus;
  }

  Future<bool> saveLog() async {
    validationError.value = null;
    if (!(formKey.currentState?.validate() ?? false)) {
      return false;
    }

    isSaving.value = true;
    try {
      final model = MedicationLogModel(
        id: initialLog?.id ?? IdGenerator.newId(),
        medicationName: medicationNameController.text.trim(),
        date: selectedDate.value,
        status: status.value,
        notes: notesController.text.trim(),
      );
      final saved = await _medicationRepository.saveLog(model);
      Get.back<MedicationLogModel>(result: saved);
      AppFeedback.showMessage(
        isEditing
            ? 'Medication log updated.'
            : '${saved.medicationName} logged as ${saved.status.label.toLowerCase()}.',
      );
      return true;
    } catch (_) {
      validationError.value =
          'Could not save medication log. Please try again.';
      return false;
    } finally {
      isSaving.value = false;
    }
  }
}
