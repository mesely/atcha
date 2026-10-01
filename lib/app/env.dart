/// Build-time configuration, passed with `--dart-define`:
///
/// ```sh
/// flutter run \
///   --dart-define=SUPABASE_URL=https://<project>.supabase.co \
///   --dart-define=SUPABASE_ANON_KEY=<anon key>
/// ```
///
/// There are no fallback credentials. A build without them shows a
/// configuration screen instead of talking to a made-up backend.
abstract final class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Names of the defines that are missing or malformed.
  static List<String> get problems => [
    if (Uri.tryParse(supabaseUrl)?.hasScheme != true) 'SUPABASE_URL',
    if (supabaseAnonKey.isEmpty) 'SUPABASE_ANON_KEY',
  ];

  static bool get isComplete => problems.isEmpty;
}
