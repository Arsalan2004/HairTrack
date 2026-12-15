import 'dart:async';

import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../data/models/photo_session_model.dart';
import '../../../data/repositories/photo_session_repository.dart';

/// Manages the chronological Photo Timeline list and session actions.
class PhotoTimelineController extends GetxController {
  PhotoTimelineController(this._repository);

  final PhotoSessionRepository _repository;

  final RxList<PhotoSessionModel> sessions = <PhotoSessionModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxnString errorMessage = RxnString();

  StreamSubscription<void>? _changesSubscription;

  @override
  void onInit() {
    super.onInit();
    loadSessions();
    _changesSubscription = _repository.changes.listen((_) {
      loadSessions(silent: true);
    });
  }

  @override
  void onClose() {
    _changesSubscription?.cancel();
    super.onClose();
  }

  int get totalPhotos =>
      sessions.fold<int>(0, (sum, session) => sum + session.photoCount);

  Future<void> loadSessions({bool silent = false}) async {
    if (!silent) {
      isLoading.value = true;
    }
    errorMessage.value = null;
    try {
      final loaded = await _repository.fetchSessions();
      sessions.assignAll(loaded);
    } catch (_) {
      errorMessage.value =
          'Could not load your photo sessions. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  void openNewSession() {
    Get.toNamed(AppRoutes.photoSessionForm);
  }

  void openSessionDetail(PhotoSessionModel session) {
    Get.toNamed(AppRoutes.photoSessionDetail, arguments: session);
  }

  void editSession(PhotoSessionModel session) {
    Get.toNamed(AppRoutes.photoSessionForm, arguments: session);
  }

  Future<void> deleteSession(String sessionId) async {
    await _repository.deleteSession(sessionId);
    AppFeedback.showMessage(
      'Photo session removed from your local timeline.',
    );
  }

  void openSettings() {
    Get.toNamed(AppRoutes.settings);
  }
}
