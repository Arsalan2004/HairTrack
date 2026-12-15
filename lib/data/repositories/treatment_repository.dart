import '../local/local_hair_track_store.dart';
import '../models/treatment_model.dart';

/// Abstract contract for treatment CRUD operations.
abstract class TreatmentRepository {
  Future<List<TreatmentModel>> fetchTreatments();
  Future<TreatmentModel> saveTreatment(TreatmentModel treatment);
  Future<void> deleteTreatment(String treatmentId);
  Stream<void> get changes;
}

/// Stage 1 in-memory repository backed by [LocalHairTrackStore].
class LocalTreatmentRepository implements TreatmentRepository {
  LocalTreatmentRepository(this._store);

  final LocalHairTrackStore _store;

  @override
  Stream<void> get changes => _store.treatments.stream.map((_) {});

  @override
  Future<List<TreatmentModel>> fetchTreatments() async {
    final list = List<TreatmentModel>.from(_store.treatments)
      ..sort((a, b) => b.startDate.compareTo(a.startDate));
    return list;
  }

  @override
  Future<TreatmentModel> saveTreatment(TreatmentModel treatment) async {
    final idx = _store.treatments.indexWhere((t) => t.id == treatment.id);
    if (idx >= 0) {
      _store.treatments[idx] = treatment;
    } else {
      _store.treatments.insert(0, treatment);
    }
    return treatment;
  }

  @override
  Future<void> deleteTreatment(String treatmentId) async {
    _store.treatments.removeWhere((t) => t.id == treatmentId);
  }
}
