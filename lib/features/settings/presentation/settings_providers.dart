import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../notifications/data/push_service.dart';
import '../../session/presentation/session_controller.dart';
import '../data/settings_repository.dart';
import '../domain/notification_prefs.dart';

final notificationPrefsProvider =
    AsyncNotifierProvider.autoDispose<
      NotificationPrefsController,
      NotificationPrefs
    >(NotificationPrefsController.new);

/// The caller's push preferences, changed optimistically: a failed save
/// puts the switch back and rethrows.
class NotificationPrefsController extends AsyncNotifier<NotificationPrefs> {
  @override
  Future<NotificationPrefs> build() {
    ref.watch(authUserIdProvider.select((v) => v.value));
    return ref.watch(settingsRepositoryProvider).fetchNotificationPrefs();
  }

  Future<void> save(NotificationPrefs next) async {
    final before = state.value;
    if (before == null) return;
    state = AsyncData(next);
    try {
      await ref.read(settingsRepositoryProvider).saveNotificationPrefs(next);
    } on Object {
      if (ref.mounted) state = AsyncData(before);
      rethrow;
    }
  }
}

/// Push permission on this device; re-read after asking or on resume.
final pushPermissionProvider = FutureProvider.autoDispose<PushPermission>(
  (ref) => ref.watch(pushServiceProvider).permission(),
);
