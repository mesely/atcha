import 'dart:async';

import 'package:flutter/services.dart';

import '../../../l10n/locale_registry.dart';
import '../../settings/domain/notification_prefs.dart';
import '../domain/push_route.dart';
import 'push_service.dart';

/// Local authorization/reminders work without an APNs entitlement or Firebase.
class IosLocalNotifications implements PushService {
  IosLocalNotifications({MethodChannel? channel})
    : channel =
          channel ?? const MethodChannel('app.atcha/local_notifications') {
    this.channel.setMethodCallHandler((call) async {
      if (call.method == 'tap' && call.arguments is Map) {
        _taps.add(
          PushTap.fromData((call.arguments as Map).cast<String, Object?>()),
        );
      }
    });
  }
  final MethodChannel channel;
  final _taps = StreamController<PushTap>.broadcast();
  Future<void> _reminderQueue = Future<void>.value();
  Future<PushPermission> _read(String method) async {
    try {
      return switch (await channel.invokeMethod<String>(method)) {
        'granted' => PushPermission.granted,
        'denied' => PushPermission.denied,
        'notDetermined' => PushPermission.notDetermined,
        _ => PushPermission.unavailable,
      };
    } on PlatformException {
      return PushPermission.unavailable;
    } on MissingPluginException {
      return PushPermission.unavailable;
    }
  }

  @override
  Future<PushPermission> permission() => _read('permission');
  @override
  Future<PushPermission> requestPermission() => _read('request');
  Future<void> openSettings() => channel.invokeMethod<void>('settings');
  Future<void> sync(
    NotificationPrefs? prefs, {
    required String language,
    int? habitHour,
  }) async {
    final arguments = {
      'enabled':
          prefs != null &&
          prefs.enabled &&
          prefs.dailyQuestion &&
          prefs.gentleReminder,
      // 1.0.9: the hour you usually answer, unless you picked one.
      'hour': prefs != null && prefs.reminderAuto && habitHour != null
          ? habitHour
          : prefs?.reminderHour ?? NotificationPrefs.defaultReminderHour,
      'language': language,
      // The reminder speaks the app's language; the copy lives in the ARB files.
      'body': l10nForTag(language).localReminderBody,
    };
    // A pending native add must complete before a later opt-out cancels it.
    _reminderQueue = _reminderQueue
        .catchError((Object _) {})
        .then((_) => channel.invokeMethod<void>('reminder', arguments));
    await _reminderQueue;
  }

  /// One local reminder today at [hour] while a topic is saved for tonight
  /// (1.0.9). No remote push needed: the app plans it when it sees the
  /// topic, and cancels it when there is none.
  Future<void> planTonight({
    required bool enabled,
    required int hour,
    required String body,
  }) async {
    try {
      await channel.invokeMethod<void>('tonight', {
        'enabled': enabled,
        'hour': hour,
        'body': body,
      });
    } on PlatformException {
      // A refused notification is not worth an error on screen.
    } on MissingPluginException {
      // Older native build.
    }
  }

  /// What waits for you, on the app icon.
  Future<void> setBadge(int count) async {
    try {
      await channel.invokeMethod<void>('badge', {'count': count});
    } on PlatformException {
      // Badges off for Atcha: nothing to do.
    } on MissingPluginException {
      // Older native build.
    }
  }

  @override
  Future<String?> token() async => null;
  @override
  Stream<String> get tokenRefresh => const Stream.empty();
  @override
  Stream<PushTap> get taps => _taps.stream;
  @override
  Future<PushTap?> initialTap() async {
    final data = await channel.invokeMapMethod<String, Object?>('initialTap');
    return data == null ? null : PushTap.fromData(data);
  }

  @override
  String get platform => 'ios';
  void dispose() {
    channel.setMethodCallHandler(null);
    unawaited(_taps.close());
  }
}
