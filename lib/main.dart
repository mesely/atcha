import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'app/env.dart';
import 'core/crash/crash_reporter.dart';
import 'core/storage/preferences.dart';
import 'core/supabase/secure_session_storage.dart';
import 'design/art/art_licenses.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Decoded photos and art stay in memory across ordinary navigation
  // (the default 100 MB fills after a dozen large photos).
  PaintingBinding.instance.imageCache.maximumSizeBytes = 180 << 20;
  registerArtLicenses();

  if (!Env.isComplete) {
    await _portraitOnPhones();
    runApp(const ConfigErrorApp());
    return;
  }

  // Independent start-up work runs side by side; the first frame waits only
  // for preferences and the restored Supabase session it needs.
  final (prefs, _, _) = await (
    SharedPreferences.getInstance(),
    _portraitOnPhones(),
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
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        cachePreferencesProvider.overrideWithValue(prefs),
      ],
      child: const AtchaApp(),
    ),
  );
  // Crash reporting starts once the first frame is up (release, Android).
  WidgetsBinding.instance.addPostFrameCallback(
    (_) => unawaited(CrashReporter.start()),
  );
}

/// Phones stay upright (the layouts are designed and checked in portrait;
/// iOS also says so in Info.plist); tablets and desktops rotate freely.
Future<void> _portraitOnPhones() async {
  if (kIsWeb) return; // A browser window is not a phone to rotate.
  final views = PlatformDispatcher.instance.views;
  if (views.isEmpty) return;
  final view = views.first;
  final shortest = view.physicalSize.shortestSide / view.devicePixelRatio;
  if (shortest >= 600) return;
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
}
