import 'dart:typed_data';

import 'package:atcha/features/settings/domain/notification_prefs.dart';
import 'package:atcha/features/settings/presentation/notification_settings_screen.dart';
import 'package:atcha/features/settings/presentation/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump.dart';
import 'account_test.dart' show AccountKit, pumpAccount;

void main() {
  test('round-trip preserves every opt-out and the selected reminder hour', () {
    final before = NotificationPrefs.fromJson(const {
      'enabled': false,
      'messages': false,
      'partner_activity': false,
      'memories': false,
      'reactions': false,
      'milestones': false,
      'date_plans': false,
      'daily_question': false,
      'gentle_reminder': false,
      'reminder_hour': 13,
    });
    expect(NotificationPrefs.fromJson(before.toRow()), before);
    final enabled = before.copyWith(enabled: true);
    expect(enabled.messages, isFalse);
    expect(enabled.partnerActivity, isFalse);
    expect(enabled.reminderHour, 13);
    expect(enabled.datePlans, isFalse);
  });

  testWidgets(
    'Notifications opening never saves defaults; master preserves category '
    'opt-outs',
    (tester) async {
      final kit = AccountKit();
      kit.settings.prefs = const NotificationPrefs(
        messages: false,
        reactions: false,
        reminderHour: 13,
      );
      await pumpAccount(
        tester,
        kit,
        const NotificationSettingsScreen(),
        device: AtchaDevice.standard.withHeight(2000),
      );
      expect(kit.settings.prefs.messages, isFalse);
      expect(kit.settings.prefs.reminderHour, 13);
      await tester.tap(find.text('Bildirimleri al'));
      await tester.pumpAndSettle();
      expect(kit.settings.prefs.enabled, isFalse);
      await tester.tap(find.text('Bildirimleri al'));
      await tester.pumpAndSettle();
      expect(kit.settings.prefs.enabled, isTrue);
      expect(kit.settings.prefs.messages, isFalse);
      expect(kit.settings.prefs.reactions, isFalse);
    },
  );

  testWidgets(
    'photo viewer precedes explicit edit; name still saves at 360px / 2x',
    (tester) async {
      final kit = AccountKit();
      kit.picker.next = [Uint8List.fromList(List.filled(64, 7))];
      await pumpAccount(
        tester,
        kit,
        const ProfileScreen(),
        device: AtchaDevice.small,
        textScale: 2,
      );
      await tester.tap(find.byKey(const ValueKey('settings-edit-photo')));
      await tester.pumpAndSettle();
      expect(kit.avatars.uploaded, isEmpty);
      await tester.tap(find.text('Fotoğrafı değiştir'));
      await tester.pumpAndSettle();
      expect(kit.avatars.uploaded, hasLength(1));
      // The "photo updated" toast leaves before the next sheet opens.
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('settings-edit-name')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const ValueKey('settings-edit-name')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), 'Yeni ad');
      await tester.pump();
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(kit.settings.names, ['Yeni ad']);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'a character can be the profile picture: the portrait is uploaded '
    'like a photo',
    (tester) async {
      final kit = AccountKit();
      await pumpAccount(
        tester,
        kit,
        const ProfileScreen(),
        device: AtchaDevice.small,
      );
      // The pair are on the page itself, under the photo.
      expect(find.text('Ya da bir karakter seç'), findsOneWidget);
      expect(find.text('Hilo'), findsOneWidget);
      expect(find.text('Selo'), findsOneWidget);
      expect(kit.avatars.uploaded, isEmpty);
      await tester.tap(find.byKey(const ValueKey('profile-character-hilo')));
      await tester.pumpAndSettle();
      expect(kit.avatars.uploaded, hasLength(1));
      expect(tester.takeException(), isNull);
    },
  );
}
