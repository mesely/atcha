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

  /// Push through Firebase Cloud Messaging, only when the build says so
  /// (`--dart-define=PUSH_ENABLED=true`) and Firebase can start: from the
  /// `FIREBASE_*` defines below, or the platform config files
  /// (`google-services.json`, `GoogleService-Info.plist`). See
  /// docs/release-candidate.md.
  static const pushEnabled = bool.fromEnvironment('PUSH_ENABLED');

  /// The iPhone home screen widget (WidgetKit, App Group
  /// `group.app.atcha.atcha`). Needs the paid Apple Developer account:
  /// `--dart-define=IOS_WIDGET_ENABLED=true` once tool/ios/add_widget_target.rb
  /// ran (tool/ios/enable_paid_account.md).
  static const iosWidgetEnabled = bool.fromEnvironment('IOS_WIDGET_ENABLED');

  /// Remote push on iPhone through FCM/APNs (`--dart-define=IOS_REMOTE_PUSH=true`).
  /// Needs the paid Apple Developer account (Push Notifications entitlement
  /// and an APNs key in Firebase, tool/ios/enable_paid_account.md). Without
  /// it, iPhone uses local reminders only, as the free-account build must.
  static const iosRemotePush = bool.fromEnvironment('IOS_REMOTE_PUSH');

  /// The Firebase app of this platform's build (the app id differs per
  /// platform). All four set: push starts with these options and needs no
  /// config files.
  static const firebaseApiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const firebaseAppId = String.fromEnvironment('FIREBASE_APP_ID');
  static const firebaseSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );
  static const firebaseProjectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
  );

  /// The legal pages the stores require (hosted on the web).
  static const privacyPolicyUrl = String.fromEnvironment(
    'PRIVACY_POLICY_URL',
    defaultValue: 'https://mesely.github.io/atcha-legal/privacy.html',
  );
  static const termsUrl = String.fromEnvironment(
    'TERMS_URL',
    defaultValue: 'https://mesely.github.io/atcha-legal/terms.html',
  );

  /// Names of the defines that are missing or malformed.
  static List<String> get problems => [
    if (Uri.tryParse(supabaseUrl)?.hasScheme != true) 'SUPABASE_URL',
    if (supabaseAnonKey.isEmpty) 'SUPABASE_ANON_KEY',
  ];

  static bool get isComplete => problems.isEmpty;
}
