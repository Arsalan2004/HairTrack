import 'dart:async';

import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../data/models/photo_category.dart';
import '../../../data/models/photo_session_model.dart';
import '../../../data/repositories/photo_session_repository.dart';

/// Available visual comparison modes on the Compare tab.
enum ComparisonMode {
  sideBySide('Side-by-Side'),
  slider('Slider'),
  timeline('Timeline');

  const ComparisonMode(this.label);

  final String label;
}

/// Manages session selection, category filtering, and comparison mode state.
class ComparisonController extends GetxController {
  ComparisonController(this._repository);

  final PhotoSessionRepository _repository;

  final RxList<PhotoSessionModel> allSessions = <PhotoSessionModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxnString errorMessage = RxnString();

  final Rx<ComparisonMode> mode = ComparisonMode.sideBySide.obs;
  final Rx<PhotoCategory> selectedCategory = PhotoCategory.crown.obs;
  final RxnString beforeSessionId = RxnString();
  final RxnString afterSessionId = RxnString();
  final RxDouble sliderFraction = 0.5.obs;
  final RxInt timelineIndex = 0.obs;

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

  Future<void> loadSessions({bool silent = false}) async {
    if (!silent) {
      isLoading.value = true;
    }
    errorMessage.value = null;
    try {
      final fetched = await _repository.fetchSessions();
      // Keep chronological oldest -> newest order for comparison logic.
      fetched.sort((a, b) => a.date.compareTo(b.date));
      allSessions.assignAll(fetched);
      _syncSelectionsForCategory();
    } catch (_) {
      errorMessage.value =
          'Could not load sessions for comparison. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  /// Sessions sorted oldest-to-newest that contain a photo for [category].
  List<PhotoSessionModel> sessionsForCategory(PhotoCategory category) {
    return allSessions
        .where((session) => session.photos.containsKey(category))
        .toList();
  }

  List<PhotoSessionModel> get eligibleSessions =>
      sessionsForCategory(selectedCategory.value);

  bool get canComparePair => eligibleSessions.length >= 2;

  bool get hasTimelineItems => eligibleSessions.isNotEmpty;

  PhotoSessionModel? get beforeSession {
    final id = beforeSessionId.value;
    if (id == null) return null;
    return eligibleSessions.firstWhereOrNull((s) => s.id == id);
  }

  PhotoSessionModel? get afterSession {
    final id = afterSessionId.value;
    if (id == null) return null;
    return eligibleSessions.firstWhereOrNull((s) => s.id == id);
  }

  /// Candidate older sessions strictly preceding the active [afterSession].
  List<PhotoSessionModel> get beforeOptions {
    if (eligibleSessions.length < 2) return const [];
    final after = afterSession ?? eligibleSessions.last;
    final afterIdx = eligibleSessions.indexWhere((s) => s.id == after.id);
    if (afterIdx <= 0) return [eligibleSessions.first];
    return eligibleSessions.sublist(0, afterIdx);
  }

  /// Candidate newer sessions strictly following the active [beforeSession].
  List<PhotoSessionModel> get afterOptions {
    if (eligibleSessions.length < 2) return const [];
    final before = beforeSession ?? eligibleSessions.first;
    final beforeIdx = eligibleSessions.indexWhere((s) => s.id == before.id);
    if (beforeIdx < 0 || beforeIdx >= eligibleSessions.length - 1) {
      return [eligibleSessions.last];
    }
    return eligibleSessions.sublist(beforeIdx + 1);
  }

  PhotoSessionModel? get activeTimelineSession {
    if (eligibleSessions.isEmpty) return null;
    final clamped = timelineIndex.value.clamp(0, eligibleSessions.length - 1);
    return eligibleSessions[clamped];
  }

  void setMode(ComparisonMode newMode) {
    mode.value = newMode;
  }

  void selectCategory(PhotoCategory category) {
    if (selectedCategory.value == category) return;
    selectedCategory.value = category;
    _syncSelectionsForCategory();
  }

  void selectBeforeSession(String? sessionId) {
    if (sessionId == null) return;
    beforeSessionId.value = sessionId;
  }

  void selectAfterSession(String? sessionId) {
    if (sessionId == null) return;
    afterSessionId.value = sessionId;
  }

  void updateSliderFraction(double value) {
    sliderFraction.value = value.clamp(0.05, 0.95);
  }

  void setTimelineIndex(int index) {
    if (eligibleSessions.isEmpty) return;
    timelineIndex.value = index.clamp(0, eligibleSessions.length - 1);
  }

  void stepTimeline(int delta) {
    setTimelineIndex(timelineIndex.value + delta);
  }

  /// Picks the first other category that supports comparison, if one exists.
  PhotoCategory? get alternativeComparableCategory {
    for (final category in PhotoCategory.values) {
      if (category != selectedCategory.value &&
          sessionsForCategory(category).length >= 2) {
        return category;
      }
    }
    return null;
  }

  void openNewSession() {
    Get.toNamed(AppRoutes.photoSessionForm);
  }

  void openSettings() {
    Get.toNamed(AppRoutes.settings);
  }

  void _syncSelectionsForCategory() {
    final eligible = eligibleSessions;
    if (eligible.isEmpty) {
      beforeSessionId.value = null;
      afterSessionId.value = null;
      timelineIndex.value = 0;
      return;
    }

    timelineIndex.value = eligible.length - 1;

    if (eligible.length < 2) {
      beforeSessionId.value = eligible.first.id;
      afterSessionId.value = null;
      return;
    }

    final currentBeforeIdx = eligible.indexWhere(
      (s) => s.id == beforeSessionId.value,
    );
    final currentAfterIdx = eligible.indexWhere(
      (s) => s.id == afterSessionId.value,
    );

    if (currentBeforeIdx >= 0 &&
        currentAfterIdx > currentBeforeIdx &&
        currentAfterIdx < eligible.length) {
      return;
    }

    beforeSessionId.value = eligible.first.id;
    afterSessionId.value = eligible.last.id;
  }
}
