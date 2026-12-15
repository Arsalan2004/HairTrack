/// Supabase connection settings, supplied at build time.
///
/// Run or build with:
/// ```sh
/// flutter run --dart-define-from-file=.env.json
/// ```
/// `.env.json` is git-ignored; copy `.env.example.json` to create it.
///
/// Only the publishable (client) key belongs here. It is safe to ship in the
/// app because Row Level Security protects the data. Never put a secret or
/// service-role key in this file or in `.env.json`.
abstract final class SupabaseConfig {
  static const String url = String.fromEnvironment('SUPABASE_URL');

  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  /// True when both values were passed at build time.
  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;
}
