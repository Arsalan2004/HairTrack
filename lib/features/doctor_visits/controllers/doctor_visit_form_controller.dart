import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/photo_picker_service.dart';
import '../../../core/services/prescription_picker_service.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../data/models/doctor_visit_model.dart';
import '../../../data/repositories/doctor_visit_repository.dart';

/// Handles adding or editing a doctor appointment and its local prescription files.
class DoctorVisitFormController extends GetxController {
  DoctorVisitFormController(
    this._repository,
    this._pickerService, {
    this.initialVisit,
  });

  final DoctorVisitRepository _repository;
  final PrescriptionPickerService _pickerService;
  final DoctorVisitModel? initialVisit;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  late final TextEditingController doctorNameController;
  late final TextEditingController observationsController;
  late final TextEditingController instructionsController;
  late final TextEditingController notesController;

  late final Rx<DateTime> appointmentDate;
  late final Rxn<DateTime> nextAppointmentDate;
  final RxList<PrescriptionAttachment> prescriptions =
      <PrescriptionAttachment>[].obs;

  final RxBool isSaving = false.obs;
  final RxBool isPickingPrescription = false.obs;
  final RxnString validationError = RxnString();

  bool get isEditing => initialVisit != null;

  static const List<PrescriptionAttachment> samplePrescriptions = [
    PrescriptionAttachment(
      id: 'sample_rx_img',
      path: 'assets/images/samples/sample_prescription.png',
      fileName: 'sample_prescription.png',
      type: PrescriptionFileType.image,
    ),
    PrescriptionAttachment(
      id: 'sample_rx_pdf',
      path: 'assets/images/samples/sample_prescription.pdf',
      fileName: 'dr_lin_prescription.pdf',
      type: PrescriptionFileType.pdf,
    ),
  ];

  @override
  void onInit() {
    super.onInit();
    final existing = initialVisit;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    doctorNameController =
        TextEditingController(text: existing?.doctorName ?? '');
    observationsController =
        TextEditingController(text: existing?.observations ?? '');
    instructionsController =
        TextEditingController(text: existing?.doctorInstructions ?? '');
    notesController = TextEditingController(text: existing?.notes ?? '');

    appointmentDate = (existing?.appointmentDate ?? today).obs;
    nextAppointmentDate = Rxn<DateTime>(existing?.nextAppointmentDate);
    if (existing != null) {
      prescriptions.assignAll(existing.prescriptions);
    }
  }

  @override
  void onClose() {
    doctorNameController.dispose();
    observationsController.dispose();
    instructionsController.dispose();
    notesController.dispose();
    super.onClose();
  }

  void setAppointmentDate(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    appointmentDate.value = normalized;
    final next = nextAppointmentDate.value;
    if (next != null && next.isBefore(normalized)) {
      nextAppointmentDate.value = normalized;
    }
    validationError.value = null;
  }

  void setNextAppointmentDate(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    if (normalized.isBefore(appointmentDate.value)) {
      validationError.value =
          'Next appointment date cannot be before the visit date.';
      return;
    }
    validationError.value = null;
    nextAppointmentDate.value = normalized;
  }

  void clearNextAppointmentDate() {
    nextAppointmentDate.value = null;
    validationError.value = null;
  }

  Future<void> pickPrescriptionFromCamera() =>
      _pickAttachment(_pickerService.pickFromCamera);

  Future<void> pickPrescriptionFromGallery() =>
      _pickAttachment(_pickerService.pickFromGallery);

  Future<void> pickPrescriptionFile() =>
      _pickAttachment(_pickerService.pickDocumentFile);

  Future<void> _pickAttachment(
    Future<PrescriptionAttachment?> Function() action,
  ) async {
    isPickingPrescription.value = true;
    try {
      final attachment = await action();
      if (attachment != null) {
        prescriptions.add(attachment);
      }
    } on PhotoPickerException catch (error) {
      AppFeedback.showMessage(error.message);
    } finally {
      isPickingPrescription.value = false;
    }
  }

  void addSamplePrescription(PrescriptionAttachment sample) {
    prescriptions.add(
      PrescriptionAttachment(
        id: 'rx_${DateTime.now().microsecondsSinceEpoch}',
        path: sample.path,
        fileName: sample.fileName,
        type: sample.type,
      ),
    );
  }

  void removePrescription(String id) {
    prescriptions.removeWhere((item) => item.id == id);
  }

  Future<bool> saveVisit() async {
    validationError.value = null;
    if (!(formKey.currentState?.validate() ?? false)) {
      return false;
    }

    final next = nextAppointmentDate.value;
    if (next != null && next.isBefore(appointmentDate.value)) {
      validationError.value =
          'Next appointment date cannot be earlier than appointment date.';
      return false;
    }

    isSaving.value = true;
    try {
      final model = DoctorVisitModel(
        id: initialVisit?.id ??
            'visit_${DateTime.now().microsecondsSinceEpoch}',
        appointmentDate: appointmentDate.value,
        doctorName: doctorNameController.text.trim(),
        observations: observationsController.text.trim(),
        doctorInstructions: instructionsController.text.trim(),
        nextAppointmentDate: next,
        notes: notesController.text.trim(),
        prescriptions: prescriptions.toList(),
      );
      final saved = await _repository.saveVisit(model);
      Get.back<DoctorVisitModel>(result: saved);
      AppFeedback.showMessage(
        isEditing
            ? 'Appointment with ${saved.doctorName} updated.'
            : 'Appointment with ${saved.doctorName} saved.',
      );
      return true;
    } catch (_) {
      validationError.value =
          'Could not save appointment. Please try again.';
      return false;
    } finally {
      isSaving.value = false;
    }
  }
}
