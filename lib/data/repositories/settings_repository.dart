import '../local/local_hair_track_store.dart';
import '../models/user_profile_model.dart';

/// Abstract contract for reading and persisting profile and reminder settings.
abstract class SettingsRepository {
  Future<UserProfileModel> fetchProfile();
  Future<UserProfileModel> saveProfile(UserProfileModel profile);
  Stream<void> get changes;
}

/// Stage 1 in-memory implementation backed by [LocalHairTrackStore].
class LocalSettingsRepository implements SettingsRepository {
  LocalSettingsRepository(this._store);

  final LocalHairTrackStore _store;

  @override
  Stream<void> get changes => _store.profile.stream.map((_) {});

  @override
  Future<UserProfileModel> fetchProfile() async {
    return _store.profile.value;
  }

  @override
  Future<UserProfileModel> saveProfile(UserProfileModel profile) async {
    _store.profile.value = profile;
    return profile;
  }
}
