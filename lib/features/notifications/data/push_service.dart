import 'dart:async';
import 'dart:io' show Platform;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/env.dart';
import '../../home_widget/widget_sync.dart';
import '../domain/push_route.dart';
import 'ios_local_notifications.dart';

enum PushPermission {
  /// Never asked: the system prompt can still be shown.
  notDetermined,
  granted,
  denied,

  /// This build has no push configuration.
  unavailable,
}

/// Push on this device: permission, the token to register, and taps.
abstract interface class PushService {
  Future<PushPermission> permission();

  /// Shows the system prompt (when it still can). Returns the new state.
  Future<PushPermission> requestPermission();

  /// The device token, or null without permission / configuration.
  Future<String?> token();

  Stream<String> get tokenRefresh;

  /// Notifications tapped while the app was running or in the background.
  Stream<PushTap> get taps;

  /// The notification that launched the app, if any.
  Future<PushTap?> initialTap();

  /// `ios`, `android` or `web`, as `register_device` expects.
  String get platform;
}

/// A build without push configuration: honest "unavailable", no fake token.
class UnavailablePushService implements PushService {
  const UnavailablePushService();

  @override
  Future<PushPermission> permission() async => PushPermission.unavailable;

  @override
  Future<PushPermission> requestPermission() async =>
      PushPermission.unavailable;

  @override
  Future<String?> token() async => null;

  @override
  Stream<String> get tokenRefresh => const Stream.empty();

  @override
  Stream<PushTap> get taps => const Stream.empty();

  @override
  Future<PushTap?> initialTap() async => null;

  @override
  String get platform => 'android';
}

/// Firebase Cloud Messaging. Initialised lazily; if Firebase can't start
/// (config missing at runtime), it reports itself unavailable.
class FirebasePushService implements PushService {
  Future<bool>? _ready;

  Future<bool> _init() => _ready ??= () async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: firebaseOptionsFrom(
            apiKey: Env.firebaseApiKey,
            appId: Env.firebaseAppId,
            senderId: Env.firebaseSenderId,
            projectId: Env.firebaseProjectId,
          ),
        );
      }
      FirebaseMessaging.onBackgroundMessage(atchaBackgroundMessage);
      return true;
    } on Object {
      return false;
    }
  }();

  Future<void> resetToken() async {
    if (!await _init()) return;
    try {
      await FirebaseMessaging.instance.deleteToken();
    } on Object {
      /* Retried by registration on next sign-in. */
    }
  }

  static PushPermission _map(AuthorizationStatus s) => switch (s) {
    AuthorizationStatus.authorized ||
    AuthorizationStatus.provisional => PushPermission.granted,
    AuthorizationStatus.denied ||
    AuthorizationStatus.deniedPermanently => PushPermission.denied,
    AuthorizationStatus.notDetermined => PushPermission.notDetermined,
  };

  @override
  Future<PushPermission> permission() async {
    if (!await _init()) return PushPermission.unavailable;
    final settings = await FirebaseMessaging.instance.getNotificationSettings();
    return _map(settings.authorizationStatus);
  }

  @override
  Future<PushPermission> requestPermission() async {
    if (!await _init()) return PushPermission.unavailable;
    final settings = await FirebaseMessaging.instance.requestPermission();
    return _map(settings.authorizationStatus);
  }

  @override
  Future<String?> token() async {
    if (!await _init()) return null;
    try {
      return await FirebaseMessaging.instance.getToken();
    } on Object {
      return null;
    }
  }

  @override
  Stream<String> get tokenRefresh => Stream.fromFuture(_init()).asyncExpand(
    (ok) =>
        ok ? FirebaseMessaging.instance.onTokenRefresh : const Stream.empty(),
  );

  @override
  Stream<PushTap> get taps => Stream.fromFuture(_init()).asyncExpand(
    (ok) => ok
        ? FirebaseMessaging.onMessageOpenedApp.map(
            (m) => PushTap.fromData(m.data.cast<String, Object?>()),
          )
        : const Stream.empty(),
  );

  @override
  Future<PushTap?> initialTap() async {
    if (!await _init()) return null;
    final m = await FirebaseMessaging.instance.getInitialMessage();
    return m == null ? null : PushTap.fromData(m.data.cast<String, Object?>());
  }

  @override
  String get platform => kIsWeb
      ? 'web'
      : Platform.isIOS || Platform.isMacOS
      ? 'ios'
      : 'android';
}

/// Firebase options from the build's defines, or null (all four needed) to
/// let Firebase read the platform config files instead.
FirebaseOptions? firebaseOptionsFrom({
  required String apiKey,
  required String appId,
  required String senderId,
  required String projectId,
}) {
  if ([apiKey, appId, senderId, projectId].any((v) => v.isEmpty)) return null;
  return FirebaseOptions(
    apiKey: apiKey,
    appId: appId,
    messagingSenderId: senderId,
    projectId: projectId,
  );
}

final pushServiceProvider = Provider<PushService>((ref) {
  if (!kIsWeb && Platform.isIOS && !(Env.iosRemotePush && Env.pushEnabled)) {
    final local = IosLocalNotifications();
    ref.onDispose(local.dispose);
    return local;
  }
  return Env.pushEnabled
      ? FirebasePushService()
      : const UnavailablePushService();
});

@pragma('vm:entry-point')
Future<void> atchaBackgroundMessage(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: firebaseOptionsFrom(
      apiKey: Env.firebaseApiKey,
      appId: Env.firebaseAppId,
      senderId: Env.firebaseSenderId,
      projectId: Env.firebaseProjectId,
    ),
  );
  await updateWidgetFromPush(message.data.cast<String, Object?>());
}
