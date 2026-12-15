import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/services/auth_session_service.dart';
import '../../core/services/theme_preference_service.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/repositories/supabase_auth_repository.dart';
import '../../data/repositories/supabase_settings_repository.dart';
import 'initial_binding.dart';

/// Root binding used when the app runs against Supabase.
///
/// Registers the shared [SupabaseClient] and the Supabase repositories that
/// have been migrated so far. Because every feature binding only registers a
/// local repository when none is registered yet, a repository put here
/// replaces the local one across the app. Features not migrated yet keep
/// using the local in-memory store, so the local bindings are still set up.
///
/// Migrated: Auth (Phase 3), Profile & Settings (Phase 4).
class SupabaseInitialBinding extends Bindings {
  @override
  void dependencies() {
    InitialBinding().dependencies();

    final client = Supabase.instance.client;
    if (!Get.isRegistered<SupabaseClient>()) {
      Get.put<SupabaseClient>(client, permanent: true);
    }
    if (!Get.isRegistered<AuthRepository>()) {
      Get.put<AuthRepository>(SupabaseAuthRepository(client), permanent: true);
    }
    if (!Get.isRegistered<SettingsRepository>()) {
      Get.put<SettingsRepository>(
        SupabaseSettingsRepository(client),
        permanent: true,
      );
    }
    if (!Get.isRegistered<AuthSessionService>()) {
      Get.put<AuthSessionService>(
        AuthSessionService(Get.find<AuthRepository>()),
        permanent: true,
      );
    }
    if (!Get.isRegistered<ThemePreferenceService>()) {
      Get.put<ThemePreferenceService>(
        ThemePreferenceService(
          authRepository: Get.find<AuthRepository>(),
          settingsRepository: Get.find<SettingsRepository>(),
        ),
        permanent: true,
      );
    }
  }
}
