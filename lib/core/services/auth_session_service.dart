import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../data/models/auth_user_model.dart';
import '../../data/repositories/auth_repository.dart';

/// Watches the auth session for the whole app lifetime and returns the user
/// to the login screen whenever a signed-in session ends: logout, a token
/// that could not be refreshed, or a user removed on the server.
///
/// Only a change from signed in to signed out triggers navigation, so the
/// first event emitted at startup never navigates before the app is built.
class AuthSessionService extends GetxService {
  AuthSessionService(this._authRepository);

  final AuthRepository _authRepository;
  StreamSubscription<AuthUserModel?>? _subscription;
  String? _currentUserId;

  /// The signed-in user's id, or null when signed out.
  String? get currentUserId => _currentUserId;

  @override
  void onInit() {
    super.onInit();
    _currentUserId = _authRepository.currentUser?.id;
    _subscription = _authRepository.authStateChanges.listen(
      _onAuthUserChanged,
      // Without a handler, a token refresh attempted while offline surfaces
      // as an unhandled exception. The session stays as it is; the next
      // successful refresh or sign-out emits a normal event.
      onError: (Object error) =>
          debugPrint('AuthSessionService: auth stream error: $error'),
    );
  }

  void _onAuthUserChanged(AuthUserModel? user) {
    final previousId = _currentUserId;
    _currentUserId = user?.id;
    if (previousId != null && user == null) {
      _goToLogin();
    }
  }

  void _goToLogin() {
    const authRoutes = {AppRoutes.login, AppRoutes.register};
    if (authRoutes.contains(Get.currentRoute)) return;
    Get.offAllNamed<void>(AppRoutes.login);
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}
