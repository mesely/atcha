import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'app/env.dart';
import 'core/storage/preferences.dart';
import 'core/supabase/secure_session_storage.dart';
import 'design/art/art_licenses.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerArtLicenses();

  if (!Env.isComplete) {
    runApp(const ConfigErrorApp());
    return;
  }

  final (prefs, _) = await (
    SharedPreferences.getInstance(),
    Supabase.initialize(
      url: Env.supabaseUrl,
      publishableKey: Env.supabaseAnonKey,
      authOptions: FlutterAuthClientOptions(
        localStorage: SecureSessionStorage(),
        pkceAsyncStorage: SecurePkceStorage(),
      ),
      debug: false,
    ),
  ).wait;

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const AtchaApp(),
    ),
  );
}
