import 'dart:async';

import '../models/photo_session_model.dart';
import '../models/user_profile_model.dart';
import 'photo_session_repository.dart';
import 'settings_repository.dart';

/// Aggregated summary payload consumed by the Dashboard.
class DashboardSummary {
  const DashboardSummary({required this.profile, required this.sessions});

  final UserProfileModel profile;
  final List<PhotoSessionModel> sessions;

  PhotoSessionModel? get latestSession =>
      sessions.isEmpty ? null : sessions.first;

  int get totalSessions => sessions.length;

  int get totalPhotos =>
      sessions.fold<int>(0, (sum, session) => sum + session.photoCount);
}

/// Abstract data contract so Stage 2 can swap in a Supabase repository cleanly.
abstract class DashboardRepository {
  Future<DashboardSummary> fetchDashboardSummary();

  /// Emits whenever underlying session or profile records change.
  Stream<void> get changes;
}

/// Builds the dashboard from the settings (profile) and photo session
/// repositories, so it works with whichever versions are registered (local or
/// Supabase) and needs no queries of its own.
class CombinedDashboardRepository implements DashboardRepository {
  CombinedDashboardRepository({
    required SettingsRepository settingsRepository,
    required PhotoSessionRepository photoSessionRepository,
  }) : _settings = settingsRepository,
       _photos = photoSessionRepository;

  final SettingsRepository _settings;
  final PhotoSessionRepository _photos;

  @override
  Future<DashboardSummary> fetchDashboardSummary() async {
    final results = await Future.wait<Object>([
      _settings.fetchProfile(),
      _photos.fetchSessions(),
    ]);
    // Sessions come newest first from the repository; sort anyway so the
    // "latest session" never depends on an implementation detail.
    final sessions = List<PhotoSessionModel>.from(
      results[1] as List<PhotoSessionModel>,
    )..sort((a, b) => b.date.compareTo(a.date));
    return DashboardSummary(
      profile: results[0] as UserProfileModel,
      sessions: sessions,
    );
  }

  @override
  Stream<void> get changes => Stream<void>.multi((controller) {
    final s1 = _settings.changes.listen(controller.add);
    final s2 = _photos.changes.listen(controller.add);
    controller.onCancel = () {
      s1.cancel();
      s2.cancel();
    };
  });
}
