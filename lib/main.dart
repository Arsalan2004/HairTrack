import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'app/bindings/supabase_initial_binding.dart';
import 'app/routes/app_routes.dart';
import 'core/config/supabase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!SupabaseConfig.isConfigured) {
    if (kReleaseMode) {
      throw StateError(
        'Supabase is not configured. Build with '
        '--dart-define-from-file=.env.json.',
      );
    }
    debugPrint(
      'HairTrack: SUPABASE_URL / SUPABASE_PUBLISHABLE_KEY missing. Running '
      'with local in-memory data only. Use --dart-define-from-file=.env.json '
      'to connect to Supabase.',
    );
    runApp(const HairTrackApp());
    return;
  }

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );

  // initialize() restores a saved session from device storage, so a user who
  // has not logged out goes straight to the shell. An expired access token is
  // refreshed in the background; if that fails, AuthSessionService returns
  // the user to login.
  final hasSession = Supabase.instance.client.auth.currentSession != null;

  runApp(
    HairTrackApp(
      initialRoute: hasSession ? AppRoutes.shell : AppRoutes.login,
      initialBinding: SupabaseInitialBinding(),
    ),
  );
}
