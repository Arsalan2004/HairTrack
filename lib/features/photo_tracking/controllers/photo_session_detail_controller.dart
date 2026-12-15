import 'dart:async';

import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../data/models/photo_session_model.dart';
import '../../../data/repositories/photo_session_repository.dart';

/// Displays a photo session in detail and supports stepping between sessions.
class PhotoSessionDetailController extends GetxController {
  PhotoSessionDetailController(
    this._repository, {
    required this.initialSession,
  });

  final PhotoSessionRepository _repository;
  final PhotoSessionModel initialSession;

  final RxList<PhotoSessionModel> sessions = <PhotoSessionModel>[].obs;
  final Rxn<PhotoSessionModel> currentSession = Rxn<PhotoSessionModel>();
  final RxBool isLoading = false.obs;

  StreamSubscription<void>? _changesSubscription;

  @override
  void onInit() {
    super.onInit();
    currentSession.value = initialSession;
    _syncSessions(targetId: initialSession.id);
    _changesSubscription = _repository.changes.listen((_) {
      _syncSessions(targetId: currentSession.value?.id);
    });
  }

  @override
  void onClose() {
    _changesSubscription?.cancel();
    super.onClose();
  }

  Future<void> _syncSessions({String? targetId}) async {
    isLoading.value = true;
    try {
      final fetched = await _repository.fetchSessions();
      sessions.assignAll(fetched);
      if (fetched.isEmpty) {
        currentSession.value = null;
        return;
      }
      final idx = targetId == null
          ? -1
          : fetched.indexWhere((session) => session.id == targetId);
      currentSession.value = idx >= 0 ? fetched[idx] : fetched.first;
    } finally {
      isLoading.value = false;
    }
  }

  int get currentIndex {
    final active = currentSession.value;
    if (active == null) return -1;
    return sessions.indexWhere((s) => s.id == active.id);
  }

  bool get canGoNewer => currentIndex > 0;

  bool get canGoOlder =>
      currentIndex >= 0 && currentIndex < sessions.length - 1;

  String get sessionPositionLabel {
    if (sessions.isEmpty || currentIndex < 0) return '';
    return '${currentIndex + 1} of ${sessions.length}';
  }

  void goToNewerSession() {
    if (!canGoNewer) return;
    currentSession.value = sessions[currentIndex - 1];
  }

  void goToOlderSession() {
    if (!canGoOlder) return;
    currentSession.value = sessions[currentIndex + 1];
  }

  void editCurrentSession() {
    final active = currentSession.value;
    if (active == null) return;
    Get.toNamed(AppRoutes.photoSessionForm, arguments: active);
  }

  Future<void> deleteCurrentSession() async {
    final active = currentSession.value;
    if (active == null) return;
    await _repository.deleteSession(active.id);
    Get.back<void>();
    AppFeedback.showMessage('Week ${active.weekNumber} session was removed.');
  }
}
