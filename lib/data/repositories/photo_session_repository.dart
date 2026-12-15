import '../local/local_hair_track_store.dart';
import '../models/photo_session_model.dart';

/// Abstract contract for CRUD operations on weekly hair photo sessions.
abstract class PhotoSessionRepository {
  Future<List<PhotoSessionModel>> fetchSessions();
  Future<PhotoSessionModel> saveSession(PhotoSessionModel session);
  Future<void> deleteSession(String sessionId);
  DateTime get treatmentStartDate;
  Stream<void> get changes;
}

/// Stage 1 in-memory repository backed by [LocalHairTrackStore].
class LocalPhotoSessionRepository implements PhotoSessionRepository {
  LocalPhotoSessionRepository(this._store);

  final LocalHairTrackStore _store;

  @override
  DateTime get treatmentStartDate => _store.profile.value.treatmentStartDate;

  @override
  Stream<void> get changes => _store.sessions.stream.map((_) {});

  @override
  Future<List<PhotoSessionModel>> fetchSessions() async {
    final sorted = List<PhotoSessionModel>.from(_store.sessions)
      ..sort((a, b) => b.date.compareTo(a.date));
    return sorted;
  }

  @override
  Future<PhotoSessionModel> saveSession(PhotoSessionModel session) async {
    final index = _store.sessions.indexWhere((s) => s.id == session.id);
    if (index >= 0) {
      _store.sessions[index] = session;
    } else {
      _store.sessions.add(session);
    }
    return session;
  }

  @override
  Future<void> deleteSession(String sessionId) async {
    _store.sessions.removeWhere((s) => s.id == sessionId);
  }
}
