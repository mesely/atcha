import 'dart:async';
import 'dart:io' show Platform;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import '../../app/env.dart';
import '../../features/notifications/data/push_service.dart'
    show firebaseOptionsFrom;

/// What a crash report may say about an error: its type, never its message.
///
/// Exception messages can carry whatever the code was handling (an answer
/// being parsed, a message being sent, a URL with a token). Atcha reports
/// the error's type and the stack, which locate a bug without saying what
/// anyone wrote.
@immutable
class ScrubbedError implements Exception {
  const ScrubbedError(this.type);

  /// e.g. `FormatException`, `PostgrestException`, `_TypeError`.
  final String type;

  factory ScrubbedError.of(Object error) =>
      ScrubbedError(error.runtimeType.toString());

  @override
  String toString() => type;
}

/// Crash reporting (Firebase Crashlytics) for release builds on Android.
///
/// Off in debug and profile builds, on the web, on iOS (the iOS Firebase app
/// is not registered for the free Apple account build, see
/// tool/ios/enable_paid_account.md) and in builds without Firebase defines.
/// No user id, no custom keys, no breadcrumbs: only the scrubbed error, its
/// stack and what Crashlytics adds itself (device model, OS, app version).
abstract final class CrashReporter {
  static bool _started = false;

  static bool get supported =>
      kReleaseMode &&
      !kIsWeb &&
      Platform.isAndroid &&
      Env.pushEnabled &&
      firebaseOptions != null;

  static FirebaseOptions? get firebaseOptions => firebaseOptionsFrom(
    apiKey: Env.firebaseApiKey,
    appId: Env.firebaseAppId,
    senderId: Env.firebaseSenderId,
    projectId: Env.firebaseProjectId,
  );

  /// Starts after the first frame so start-up never waits for Firebase.
  /// Errors before that are only printed, as before.
  static Future<void> start() async {
    if (_started || !supported) return;
    _started = true;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(options: firebaseOptions);
      }
      final crashlytics = FirebaseCrashlytics.instance;
      await crashlytics.setCrashlyticsCollectionEnabled(true);
      final previous = FlutterError.onError;
      FlutterError.onError = (details) {
        previous?.call(details);
        unawaited(
          crashlytics.recordError(
            ScrubbedError.of(details.exception),
            details.stack,
          ),
        );
      };
      PlatformDispatcher.instance.onError = (error, stack) {
        unawaited(crashlytics.recordError(ScrubbedError.of(error), stack));
        return true;
      };
    } on Object {
      // Crash reporting must never become the crash.
    }
  }
}
