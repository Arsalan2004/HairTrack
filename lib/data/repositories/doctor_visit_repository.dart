import '../local/local_hair_track_store.dart';
import '../models/doctor_visit_model.dart';

/// Abstract contract for doctor appointment CRUD operations.
abstract class DoctorVisitRepository {
  Future<List<DoctorVisitModel>> fetchVisits();
  Future<DoctorVisitModel> saveVisit(DoctorVisitModel visit);
  Future<void> deleteVisit(String visitId);
  Stream<void> get changes;
}

/// Stage 1 in-memory repository backed by [LocalHairTrackStore].
class LocalDoctorVisitRepository implements DoctorVisitRepository {
  LocalDoctorVisitRepository(this._store);

  final LocalHairTrackStore _store;

  @override
  Stream<void> get changes => _store.doctorVisits.stream.map((_) {});

  @override
  Future<List<DoctorVisitModel>> fetchVisits() async {
    final sorted = List<DoctorVisitModel>.from(_store.doctorVisits)
      ..sort((a, b) => b.appointmentDate.compareTo(a.appointmentDate));
    return sorted;
  }

  @override
  Future<DoctorVisitModel> saveVisit(DoctorVisitModel visit) async {
    final idx = _store.doctorVisits.indexWhere((v) => v.id == visit.id);
    if (idx >= 0) {
      _store.doctorVisits[idx] = visit;
    } else {
      _store.doctorVisits.insert(0, visit);
    }
    return visit;
  }

  @override
  Future<void> deleteVisit(String visitId) async {
    _store.doctorVisits.removeWhere((v) => v.id == visitId);
  }
}
