import 'dart:async';

import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/photo_session_model.dart';
import '../../../data/models/user_profile_model.dart';
import '../../../data/repositories/dashboard_repository.dart';
import '../../shell/controllers/shell_controller.dart';

/// Manages Dashboard state, computed summary metrics, and quick navigation.
class DashboardController extends GetxController {
  DashboardController(this._repository);

  final DashboardRepository _repository;

  final RxBool isLoading = true.obs;
  final RxnString errorMessage = RxnString();
  final Rxn<DashboardSummary> summary = Rxn<DashboardSummary>();

  StreamSubscription<void>? _changesSubscription;

  @override
  void onInit() {
    super.onInit();
    loadDashboard();
    _changesSubscription = _repository.changes.listen((_) {
      loadDashboard(silent: true);
    });
  }

  @override
  void onClose() {
    _changesSubscription?.cancel();
    super.onClose();
  }

  /// Loads or refreshes the dashboard summary from the active repository.
  Future<void> loadDashboard({bool silent = false}) async {
    if (!silent) {
      isLoading.value = true;
    }
    errorMessage.value = null;
    try {
      summary.value = await _repository.fetchDashboardSummary();
    } catch (_) {
      errorMessage.value =
          'Could not load your tracking summary. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  UserProfileModel? get profile => summary.value?.profile;

  PhotoSessionModel? get latestSession => summary.value?.latestSession;

  bool get hasSessions => (summary.value?.totalSessions ?? 0) > 0;

  int get totalSessions => summary.value?.totalSessions ?? 0;

  int get totalPhotos => summary.value?.totalPhotos ?? 0;

  String get greetingTitle {
    final greeting = DateFormatter.timeAwareGreeting(DateTime.now());
    final name = profile?.name;
    if (name == null || name.isEmpty) return greeting;
    return '$greeting, $name';
  }

  String get trackingDurationLabel {
    final startDate = profile?.treatmentStartDate;
    if (startDate == null) return '—';
    return DateFormatter.formatTrackingDuration(startDate);
  }

  int get elapsedDays {
    final startDate = profile?.treatmentStartDate;
    if (startDate == null) return 0;
    return DateFormatter.elapsedDays(startDate);
  }

  String get treatmentStartDateLabel {
    final startDate = profile?.treatmentStartDate;
    if (startDate == null) return 'Not set';
    return DateFormatter.formatMedium(startDate);
  }

  String get nextReminderDateLabel {
    final reminder = profile?.nextReminderDate;
    if (reminder == null) return 'Not scheduled';
    return DateFormatter.formatWeekdayShort(reminder);
  }

  String get nextReminderRelativeLabel {
    final reminder = profile?.nextReminderDate;
    if (reminder == null) return 'Set in Settings';
    return DateFormatter.formatRelativeDay(reminder);
  }

  void openAddWeeklyPhotos() {
    Get.toNamed(AppRoutes.photoSessionForm);
  }

  void openPhotoTimeline() {
    Get.find<ShellController>().changeTab(1);
  }

  void openComparePhotos() {
    Get.find<ShellController>().changeTab(2);
  }

  void openSettings() {
    Get.toNamed(AppRoutes.settings);
  }
}
