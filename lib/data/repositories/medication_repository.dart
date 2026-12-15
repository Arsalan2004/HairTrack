import '../local/local_hair_track_store.dart';
import '../models/medication_log_model.dart';

/// Abstract contract for chronological medication intake logs.
abstract class MedicationRepository {
  Future<List<MedicationLogModel>> fetchLogs();
  Future<MedicationLogModel> saveLog(MedicationLogModel log);
  Future<void> deleteLog(String logId);
  Stream<void> get changes;
}

/// Stage 1 in-memory repository backed by [LocalHairTrackStore].
class LocalMedicationRepository implements MedicationRepository {
  LocalMedicationRepository(this._store);

  final LocalHairTrackStore _store;

  @override
  Stream<void> get changes => _store.medicationLogs.stream.map((_) {});

  @override
  Future<List<MedicationLogModel>> fetchLogs() async {
    final sorted = List<MedicationLogModel>.from(_store.medicationLogs)
      ..sort((a, b) => b.date.compareTo(a.date));
    return sorted;
  }

  @override
  Future<MedicationLogModel> saveLog(MedicationLogModel log) async {
    final idx = _store.medicationLogs.indexWhere((item) => item.id == log.id);
    if (idx >= 0) {
      _store.medicationLogs[idx] = log;
    } else {
      _store.medicationLogs.insert(0, log);
    }
    return log;
  }

  @override
  Future<void> deleteLog(String logId) async {
    _store.medicationLogs.removeWhere((item) => item.id == logId);
  }
}
