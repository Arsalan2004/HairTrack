import '../../core/utils/id_generator.dart';
import '../local/local_hair_track_store.dart';
import '../models/auth_user_model.dart';

/// User-facing authentication error thrown by any [AuthRepository].
///
/// Named `AuthFailure` (not `AuthException`) so it does not clash with
/// `AuthException` from `supabase_flutter`.
class AuthFailure implements Exception {
  const AuthFailure(this.message);
  final String message;
}

/// Authentication contract, implemented locally and by Supabase Auth.
abstract class AuthRepository {
  AuthUserModel? get currentUser;
  Stream<AuthUserModel?> get authStateChanges;

  /// Whether [signInWithDemo] is supported. Only the local in-memory
  /// repository has a demo account; the login screen hides the button
  /// otherwise.
  bool get isDemoAvailable;

  Future<AuthUserModel> signIn({
    required String email,
    required String password,
  });

  Future<AuthUserModel> signUp({
    required String name,
    required String email,
    required String password,
  });

  Future<AuthUserModel> signInWithDemo();

  Future<void> signOut();
}

/// Stage 1 in-memory auth repository backed by [LocalHairTrackStore].
class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository(this._store);

  final LocalHairTrackStore _store;

  @override
  AuthUserModel? get currentUser => _store.currentUser.value;

  @override
  bool get isDemoAvailable => true;

  @override
  Stream<AuthUserModel?> get authStateChanges => _store.currentUser.stream;

  @override
  Future<AuthUserModel> signIn({
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    final record = _store.registeredAccounts[normalized];
    if (record == null || record.password != password) {
      throw const AuthFailure(
        'Invalid email or password. Try alex@hairtrack.app / password123 or create a new account.',
      );
    }
    _store.currentUser.value = record.user;
    _store.profile.value = _store.profile.value.copyWith(
      name: record.user.name,
    );
    return record.user;
  }

  @override
  Future<AuthUserModel> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (_store.registeredAccounts.containsKey(normalized)) {
      throw const AuthFailure('An account with this email already exists.');
    }

    final cleanName = name.trim();
    final newUser = AuthUserModel(
      id: IdGenerator.newId(),
      name: cleanName,
      email: normalized,
      createdAt: DateTime.now(),
    );
    _store.registeredAccounts[normalized] = (user: newUser, password: password);
    _store.currentUser.value = newUser;
    _store.profile.value = _store.profile.value.copyWith(name: cleanName);
    return newUser;
  }

  @override
  Future<AuthUserModel> signInWithDemo() async {
    final demo = _store.registeredAccounts['alex@hairtrack.app']!.user;
    _store.currentUser.value = demo;
    _store.profile.value = _store.profile.value.copyWith(name: demo.name);
    return demo;
  }

  @override
  Future<void> signOut() async {
    _store.currentUser.value = null;
  }
}
