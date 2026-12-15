import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/photo_picker_service.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../data/models/photo_category.dart';
import '../../../data/models/photo_session_model.dart';
import '../../../data/repositories/photo_session_repository.dart';
import '../../../core/utils/id_generator.dart';

/// Handles creating and editing a weekly photo session locally in memory.
class PhotoSessionFormController extends GetxController {
  PhotoSessionFormController(
    this._repository,
    this._pickerService, {
    this.initialSession,
  });

  final PhotoSessionRepository _repository;
  final PhotoPickerService _pickerService;
  final PhotoSessionModel? initialSession;

  late final Rx<DateTime> selectedDate;
  final RxMap<PhotoCategory, String> selectedPhotos =
      <PhotoCategory, String>{}.obs;
  late final TextEditingController notesController;

  final RxBool isSaving = false.obs;
  final Rxn<PhotoCategory> pickingCategory = Rxn<PhotoCategory>();
  final RxnString validationError = RxnString();

  bool get isEditing => initialSession != null;

  /// Bundled local sample photos available for quick UI testing on any platform.
  static const Map<PhotoCategory, List<String>> sampleOptions = {
    PhotoCategory.crown: [
      'assets/images/samples/week1_crown.png',
      'assets/images/samples/week6_crown.png',
      'assets/images/samples/week12_crown.png',
    ],
    PhotoCategory.front: [
      'assets/images/samples/week1_front.png',
      'assets/images/samples/week6_front.png',
      'assets/images/samples/week12_front.png',
    ],
    PhotoCategory.left: [
      'assets/images/samples/week1_left.png',
      'assets/images/samples/week6_left.png',
      'assets/images/samples/week12_left.png',
    ],
    PhotoCategory.right: [
      'assets/images/samples/week1_right.png',
      'assets/images/samples/week12_right.png',
    ],
  };

  @override
  void onInit() {
    super.onInit();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    selectedDate = (initialSession?.date ?? today).obs;
    if (initialSession != null) {
      selectedPhotos.assignAll(initialSession!.photos);
    }
    notesController = TextEditingController(text: initialSession?.notes ?? '');
    _loadTreatmentStartDate().ignore();
  }

  @override
  void onClose() {
    notesController.dispose();
    super.onClose();
  }

  /// Treatment start date, loaded from the repository in [onInit].
  final Rxn<DateTime> treatmentStartDate = Rxn<DateTime>();

  Future<DateTime> _loadTreatmentStartDate() async {
    final cached = treatmentStartDate.value;
    if (cached != null) return cached;
    final start = await _repository.fetchTreatmentStartDate();
    if (!isClosed) treatmentStartDate.value = start;
    return start;
  }

  /// Week number for [selectedDate]. Until the start date has loaded, falls
  /// back to the edited session's week (or week 1).
  int get computedWeekNumber {
    final start = treatmentStartDate.value;
    if (start == null) return initialSession?.weekNumber ?? 1;
    final startDay = DateTime(start.year, start.month, start.day);
    final chosen = selectedDate.value;
    final chosenDay = DateTime(chosen.year, chosen.month, chosen.day);
    final diffDays = chosenDay.difference(startDay).inDays;
    if (diffDays <= 0) return 1;
    return (diffDays ~/ 7) + 1;
  }

  int get selectedPhotoCount => selectedPhotos.length;

  void updateDate(DateTime date) {
    selectedDate.value = DateTime(date.year, date.month, date.day);
  }

  Future<void> pickFromSource(
    PhotoCategory category,
    PhotoPickSource source,
  ) async {
    pickingCategory.value = category;
    validationError.value = null;
    try {
      final path = await _pickerService.pickImage(source);
      if (path != null && path.isNotEmpty) {
        selectedPhotos[category] = path;
      }
    } on PhotoPickerException catch (error) {
      AppFeedback.showMessage(error.message);
    } finally {
      pickingCategory.value = null;
    }
  }

  void selectSamplePhoto(PhotoCategory category, String assetPath) {
    validationError.value = null;
    selectedPhotos[category] = assetPath;
  }

  void removePhoto(PhotoCategory category) {
    selectedPhotos.remove(category);
  }

  Future<bool> saveSession() async {
    final notes = notesController.text.trim();
    if (selectedPhotos.isEmpty && notes.isEmpty) {
      validationError.value =
          'Add at least one photograph or a session note before saving.';
      return false;
    }

    validationError.value = null;
    isSaving.value = true;
    try {
      await _loadTreatmentStartDate();
      final session = PhotoSessionModel(
        id: initialSession?.id ?? IdGenerator.newId(),
        date: selectedDate.value,
        weekNumber: computedWeekNumber,
        photos: Map<PhotoCategory, String>.from(selectedPhotos),
        notes: notes,
      );
      final saved = await _repository.saveSession(session);
      Get.back<PhotoSessionModel>(result: saved);
      AppFeedback.showMessage(
        isEditing
            ? 'Week ${saved.weekNumber} session updated.'
            : 'Week ${saved.weekNumber} session saved locally.',
      );
      return true;
    } catch (_) {
      validationError.value = 'Could not save session. Please try again.';
      return false;
    } finally {
      isSaving.value = false;
    }
  }
}
