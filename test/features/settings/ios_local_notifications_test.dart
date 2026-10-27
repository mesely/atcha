import 'dart:async';

import 'package:atcha/features/notifications/data/ios_local_notifications.dart';
import 'package:atcha/features/notifications/data/push_service.dart';
import 'package:atcha/features/settings/domain/notification_prefs.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('test/atcha-local');
  test(
    'native authorization, denied state, reminder opt-out and no APNs token',
    () async {
      final calls = <MethodCall>[];
      var status = 'notDetermined';
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (c) async {
            calls.add(c);
            if (c.method == 'permission') return status;
            if (c.method == 'request') return status = 'granted';
            return null;
          });
      final service = IosLocalNotifications(channel: channel);
      addTearDown(service.dispose);
      expect(await service.permission(), PushPermission.notDetermined);
      expect(await service.requestPermission(), PushPermission.granted);
      expect(await service.token(), isNull);
      await service.sync(
        const NotificationPrefs(reminderHour: 13),
        language: 'tr',
      );
      expect(calls.last.arguments, {
        'enabled': true,
        'hour': 13,
        'language': 'tr',
        // The reminder's words come from the ARB files, in the app language.
        'body': 'Günün soruları için küçük bir zaman?',
      });
      await service.sync(
        const NotificationPrefs(reminderHour: 13),
        language: 'uk',
      );
      expect(
        (calls.last.arguments as Map)['body'],
        // 1.1 is Turkish only: a stored 'uk' still gets the Turkish words.
        'Günün soruları için küçük bir zaman?',
      );
      await service.sync(
        const NotificationPrefs(enabled: false),
        language: 'tr',
      );
      expect((calls.last.arguments as Map)['enabled'], false);
      status = 'denied';
      expect(await service.permission(), PushPermission.denied);
      await service.openSettings();
      expect(calls.last.method, 'settings');
      await service.sync(null, language: 'tr');
      expect((calls.last.arguments as Map)['enabled'], false);
    },
  );
  test(
    'a later opt-out runs after the pending native add, never before it',
    () async {
      final gate = Completer<void>();
      final enabled = <bool>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (c) async {
            if (c.method == 'reminder') {
              enabled.add((c.arguments as Map)['enabled'] as bool);
              if (enabled.length == 1) await gate.future;
            }
            return null;
          });
      final service = IosLocalNotifications(channel: channel);
      addTearDown(service.dispose);
      final on = service.sync(const NotificationPrefs(), language: 'tr');
      final off = service.sync(
        const NotificationPrefs(enabled: false),
        language: 'tr',
      );
      await Future<void>.delayed(Duration.zero);
      expect(enabled, [true]);
      gate.complete();
      await Future.wait([on, off]);
      expect(enabled, [true, false]);
    },
  );
}
