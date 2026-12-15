import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'initial_binding.dart';

/// Root binding used when the app runs against Supabase.
///
/// Registers the shared [SupabaseClient]. Supabase repositories are added here
/// phase by phase; because every feature binding only registers a local
/// repository when none is registered yet, a repository put here replaces the
/// local one across the app. Until a feature is migrated it keeps using the
/// local in-memory store, so the local bindings are still set up.
class SupabaseInitialBinding extends Bindings {
  @override
  void dependencies() {
    InitialBinding().dependencies();

    if (!Get.isRegistered<SupabaseClient>()) {
      Get.put<SupabaseClient>(Supabase.instance.client, permanent: true);
    }
  }
}
