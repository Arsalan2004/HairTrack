import 'dart:async';

import '../local/local_hair_track_store.dart';
import '../models/photo_session_model.dart';
import '../models/user_profile_model.dart';

/// Aggregated summary payload consumed by the Dashboard.
class DashboardSummary {
  const DashboardSummary({
    required this.profile,
    required this.sessions,
  });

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

/// Stage 1 local repository backed by [LocalHairTrackStore].
class LocalDashboardRepository implements DashboardRepository {
  LocalDashboardRepository(this._store);

  final LocalHairTrackStore _store;

  @override
  Future<DashboardSummary> fetchDashboardSummary() async {
    final sorted = List<PhotoSessionModel>.from(_store.sessions)
      ..sort((a, b) => b.date.compareTo(a.date));
    return DashboardSummary(
      profile: _store.profile.value,
      sessions: sorted,
    );
  }

  @override
  Stream<void> get changes => Stream<void>.multi((controller) {
        final s1 = _store.sessions.stream.listen((_) => controller.add(null));
        final s2 = _store.profile.stream.listen((_) => controller.add(null));
        controller.onCancel = () {
          s1.cancel();
          s2.cancel();
        };
      });
}
