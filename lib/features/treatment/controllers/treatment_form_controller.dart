import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/utils/app_feedback.dart';
import '../../../data/models/treatment_model.dart';
import '../../../data/repositories/treatment_repository.dart';
import '../../../core/utils/id_generator.dart';

/// Handles adding or editing a treatment plan locally in memory.
class TreatmentFormController extends GetxController {
  TreatmentFormController(this._repository, {this.initialTreatment});

  final TreatmentRepository _repository;
  final TreatmentModel? initialTreatment;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  late final TextEditingController nameController;
  late final TextEditingController dosageController;
  late final TextEditingController frequencyController;
  late final TextEditingController instructionsController;
  late final TextEditingController notesController;

  late final Rx<DateTime> startDate;
  late final Rxn<DateTime> endDate;
  final RxBool isSaving = false.obs;
  final RxnString validationError = RxnString();

  bool get isEditing => initialTreatment != null;

  @override
  void onInit() {
    super.onInit();
    final existing = initialTreatment;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    nameController = TextEditingController(text: existing?.name ?? '');
    dosageController = TextEditingController(text: existing?.dosage ?? '');
    frequencyController = TextEditingController(
      text: existing?.frequency ?? '',
    );
    instructionsController = TextEditingController(
      text: existing?.doctorInstructions ?? '',
    );
    notesController = TextEditingController(
      text: existing?.personalNotes ?? '',
    );

    startDate = (existing?.startDate ?? today).obs;
    endDate = Rxn<DateTime>(existing?.endDate);
  }

  @override
  void onClose() {
    nameController.dispose();
    dosageController.dispose();
    frequencyController.dispose();
    instructionsController.dispose();
    notesController.dispose();
    super.onClose();
  }

  void setStartDate(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    startDate.value = normalized;
    final currentEnd = endDate.value;
    if (currentEnd != null && currentEnd.isBefore(normalized)) {
      endDate.value = normalized;
    }
    validationError.value = null;
  }

  void setEndDate(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    if (normalized.isBefore(startDate.value)) {
      validationError.value = 'End date cannot be before start date.';
      return;
    }
    validationError.value = null;
    endDate.value = normalized;
  }

  void clearEndDate() {
    endDate.value = null;
    validationError.value = null;
  }

  Future<bool> saveTreatment() async {
    validationError.value = null;
    if (!(formKey.currentState?.validate() ?? false)) {
      return false;
    }

    final currentEnd = endDate.value;
    if (currentEnd != null && currentEnd.isBefore(startDate.value)) {
      validationError.value = 'End date cannot be earlier than start date.';
      return false;
    }

    isSaving.value = true;
    try {
      final model = TreatmentModel(
        id: initialTreatment?.id ?? IdGenerator.newId(),
        name: nameController.text.trim(),
        dosage: dosageController.text.trim(),
        frequency: frequencyController.text.trim(),
        startDate: startDate.value,
        endDate: currentEnd,
        doctorInstructions: instructionsController.text.trim(),
        personalNotes: notesController.text.trim(),
      );
      final saved = await _repository.saveTreatment(model);
      Get.back<TreatmentModel>(result: saved);
      AppFeedback.showMessage(
        isEditing
            ? '${saved.name} updated.'
            : '${saved.name} added to treatments.',
      );
      return true;
    } catch (_) {
      validationError.value = 'Could not save treatment. Please try again.';
      return false;
    } finally {
      isSaving.value = false;
    }
  }
}
