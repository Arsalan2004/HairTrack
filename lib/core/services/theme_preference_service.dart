import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/auth_user_model.dart';
import '../../data/models/user_profile_model.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/settings_repository.dart';

/// Applies the signed-in user's saved theme preference app-wide.
///
/// - On sign-in or a restored session: loads the profile and applies its
///   theme.
/// - When the profile is saved: applies the saved theme.
/// - On sign-out: resets to light so the next account does not inherit it.
class ThemePreferenceService extends GetxService {
  ThemePreferenceService({
    required AuthRepository authRepository,
    required SettingsRepository settingsRepository,
  }) : _auth = authRepository,
       _settings = settingsRepository;

  final AuthRepository _auth;
  final SettingsRepository _settings;
  final List<StreamSubscription<Object?>> _subscriptions = [];
  String? _appliedForUserId;

  static ThemeMode themeModeFor(AppThemePreference preference) {
    return switch (preference) {
      AppThemePreference.light => ThemeMode.light,
      AppThemePreference.dark => ThemeMode.dark,
      AppThemePreference.system => ThemeMode.system,
    };
  }

  @override
  void onInit() {
    super.onInit();
    _onUser(_auth.currentUser);
    _subscriptions
      ..add(
        _auth.authStateChanges.listen(
          _onUser,
          onError: (Object error) =>
              debugPrint('ThemePreferenceService: auth stream error: $error'),
        ),
      )
      ..add(
        _settings.changes.listen((_) {
          if (_auth.currentUser != null) _applyFromProfile();
        }),
      );
  }

  void _onUser(AuthUserModel? user) {
    if (user?.id == _appliedForUserId) return;
    _appliedForUserId = user?.id;
    if (user == null) {
      Get.changeThemeMode(ThemeMode.light);
    } else {
      _applyFromProfile();
    }
  }

  Future<void> _applyFromProfile() async {
    final forUserId = _appliedForUserId;
    try {
      final profile = await _settings.fetchProfile();
      // The user may have signed out or switched while this was loading.
      if (forUserId != _appliedForUserId) return;
      Get.changeThemeMode(themeModeFor(profile.themePreference));
    } catch (error) {
      // Keep the current theme; Settings shows its own load error.
      debugPrint('ThemePreferenceService: could not load profile: $error');
    }
  }

  @override
  void onClose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.onClose();
  }
}
