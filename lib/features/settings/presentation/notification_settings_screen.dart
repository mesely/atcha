import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design/design.dart';
import '../../notifications/data/ios_local_notifications.dart';
import '../../notifications/data/push_service.dart';
import '../../notifications/presentation/push_coordinator.dart';
import 'settings_providers.dart';
import 'widgets/notification_preferences_panel.dart';

/// Notifications: this phone's permission (ask / on / off in the phone's
/// settings / not available), then which kinds the server may send. The
/// kinds are saved to the account even while the phone says no, so they
/// apply once it says yes.
class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  ConsumerState<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends ConsumerState<NotificationSettingsScreen> {
  bool _asking = false;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // The permission may have changed in the phone settings.
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.invalidate(pushPermissionProvider),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    setState(() => _asking = true);
    try {
      await ref.read(pushCoordinatorProvider).requestAndRegister();
    } finally {
      ref.invalidate(pushPermissionProvider);
      if (mounted) setState(() => _asking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final permission = ref.watch(pushPermissionProvider).value;
    final prefs = ref.watch(notificationPrefsProvider);
    final p = prefs.value;
    final off =
        permission == PushPermission.denied ||
        permission == PushPermission.unavailable;

    return AtPage(
      title: l10n.settingsSectionNotifications,
      children: [
        const SizedBox(height: 8),
        AnimatedSwitcher(
          duration: context.motion.base,
          child: KeyedSubtree(
            key: ValueKey(permission),
            child: switch (permission) {
              PushPermission.notDetermined => _PermissionPaper(
                object: 'bell',
                hue: AtHue.saffron,
                title: l10n.pushPromptTitle,
                body: l10n.settingsPushAllowDetail,
                action: AtButton(
                  label: l10n.settingsPushAllow,
                  small: true,
                  expand: false,
                  onPressed: _asking ? null : _ask,
                ),
              ),
              PushPermission.granted => _PermissionPaper(
                object: 'bell',
                hue: AtHue.sage,
                title: l10n.notifGrantedTitle,
              ),
              PushPermission.denied => _PermissionPaper(
                object: 'moon',
                hue: AtHue.lav,
                title: l10n.settingsPushDenied,
                body: l10n.settingsPushDeniedDetail,
                action: AtButton(
                  label: l10n.settingsOpenSystemSettings,
                  small: true,
                  expand: false,
                  onPressed: () async {
                    final service = ref.read(pushServiceProvider);
                    if (service is IosLocalNotifications) {
                      await service.openSettings();
                    } else {
                      Toast.show(
                        context,
                        context.l10n.settingsPushDeniedDetail,
                      );
                    }
                  },
                ),
              ),
              PushPermission.unavailable => _PermissionPaper(
                object: 'moon',
                hue: AtHue.kraft,
                title: l10n.settingsPushUnavailable,
                body: l10n.settingsPushUnavailableDetail,
              ),
              null => const SizedBox(height: 96),
            },
          ),
        ),
        const SizedBox(height: 28),
        const NotificationPreferencesPanel(showPermission: false),
        if (p != null && off) ...[
          const SizedBox(height: 14),
          Text(
            l10n.notifDeniedNote,
            style: AtType.cap.copyWith(color: at.ivory3),
          ),
        ],
      ],
    );
  }
}

/// This phone's permission, on one taped paper with its paper-cut object.
class _PermissionPaper extends StatelessWidget {
  const _PermissionPaper({
    required this.object,
    required this.hue,
    required this.title,
    this.body,
    this.action,
  });

  final String object;
  final AtHue hue;
  final String title;
  final String? body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Semantics(
      liveRegion: true,
      child: AtPaper(
        padding: const EdgeInsets.fromLTRB(22, 20, 18, 20),
        tapes: [AtTapeSpec(hue, right: 28, tilt: 3)],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AtType.lead.copyWith(
                          fontSize: 21,
                          height: 25 / 21,
                          color: at.ink,
                        ),
                      ),
                      if (body != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          body!,
                          style: AtType.small.copyWith(color: at.ink2),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                AtObject(object, hue, size: 48),
              ],
            ),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}
