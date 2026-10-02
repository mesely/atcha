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

  /// Sign in with Apple is offered only when the build says the provider is
  /// configured (`--dart-define=AUTH_APPLE_ENABLED=true`). Credentials live
  /// in Supabase, never in the app.
  static const appleSignInEnabled = bool.fromEnvironment('AUTH_APPLE_ENABLED');

  /// Same for Google (`--dart-define=AUTH_GOOGLE_ENABLED=true`).
  static const googleSignInEnabled = bool.fromEnvironment(
    'AUTH_GOOGLE_ENABLED',
  );

  /// Push through Firebase Cloud Messaging, only when the build includes the
  /// Firebase config files (`google-services.json`, `GoogleService-Info.plist`)
  /// and says so (`--dart-define=PUSH_ENABLED=true`). See docs/release.md.
  static const pushEnabled = bool.fromEnvironment('PUSH_ENABLED');

  /// Names of the defines that are missing or malformed.
  static List<String> get problems => [
    if (Uri.tryParse(supabaseUrl)?.hasScheme != true) 'SUPABASE_URL',
    if (supabaseAnonKey.isEmpty) 'SUPABASE_ANON_KEY',
  ];

  static bool get isComplete => problems.isEmpty;
}
