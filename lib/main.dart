import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'app/bindings/supabase_initial_binding.dart';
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

  runApp(HairTrackApp(initialBinding: SupabaseInitialBinding()));
}
