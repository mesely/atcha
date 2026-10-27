import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/supabase/failure.dart';
import '../../../../design/design.dart';
import '../../../notifications/data/ios_local_notifications.dart';
import '../../../notifications/data/push_service.dart';
import '../../../notifications/presentation/push_coordinator.dart';
import '../../domain/notification_prefs.dart';
import '../settings_providers.dart';
import 'toggle_row.dart';

/// The same account preferences in Settings and the permission detail page.
/// Reading this panel never writes defaults over an existing opt-out.
class NotificationPreferencesPanel extends ConsumerStatefulWidget {
  const NotificationPreferencesPanel({super.key, this.showPermission = true});

  /// The permission row (allow / turned off). Off on the permission page,
  /// which has its own permission card (it showed twice before 1.0.7).
  final bool showPermission;
  @override
  ConsumerState<NotificationPreferencesPanel> createState() => _PanelState();
}

class _PanelState extends ConsumerState<NotificationPreferencesPanel> {
  String? _notice;
  bool _saving = false;
  bool _authorizing = false;
  Future<void> _allow() async {
    if (_authorizing) return;
    setState(() => _authorizing = true);
    try {
      await ref.read(pushCoordinatorProvider).requestAndRegister();
    } on Object catch (e) {
      if (mounted) setState(() => _notice = mapError(e).message(context.l10n));
    } finally {
      if (mounted) {
        ref.invalidate(pushPermissionProvider);
        setState(() => _authorizing = false);
      }
    }
  }

  Future<void> _save(NotificationPrefs next) async {
    if (_saving) return;
    setState(() {
      _notice = null;
      _saving = true;
    });
    try {
      await ref.read(notificationPrefsProvider.notifier).save(next);
    } on Object catch (e) {
      if (mounted) setState(() => _notice = mapError(e).message(context.l10n));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final prefs = ref.watch(notificationPrefsProvider);
    final p = prefs.value;
    final permission = ref.watch(pushPermissionProvider).value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showPermission && permission == PushPermission.notDetermined)
          Padding(
            // Breathing room before the group heading below.
            padding: const EdgeInsets.only(bottom: 18),
            child: AtButton(
              label: l10n.settingsPushAllow,
              kind: AtButtonKind.canvas,
              small: true,
              expand: false,
              onPressed: _authorizing ? null : _allow,
            ),
          ),
        if (widget.showPermission && permission == PushPermission.denied)
          AtRow(
            hue: AtHue.lav,
            icon: AtIcons.bell,
            title: l10n.settingsPushDenied,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.settingsOpenSystemSettings,
                  style: AtType.small.copyWith(color: at.ivory2),
                ),
                const SizedBox(width: 4),
                AtIcon(AtIcons.chevR, size: 20, color: at.ivory3),
              ],
            ),
            onPressed: () async {
              final service = ref.read(pushServiceProvider);
              if (service is IosLocalNotifications) {
                await service.openSettings();
              } else {
                Toast.show(context, context.l10n.settingsPushDeniedDetail);
              }
            },
          ),
        if (p != null) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: AtEyebrow(l10n.settingsSectionNotifications),
          ),
          ToggleRow(
            icon: AtIcons.bell,
            title: l10n.settingsNotifEnabled,
            value: p.enabled,
            onChanged: (v) => _save(p.copyWith(enabled: v)),
          ),
          ToggleRow(
            icon: AtIcons.heart,
            hue: AtHue.nar,
            title: l10n.settingsNotifActivities,
            value: p.partnerActivity,
            onChanged: (v) => _save(p.copyWith(partnerActivity: v)),
          ),
          ToggleRow(
            icon: AtIcons.talk,
            hue: AtHue.rose,
            title: l10n.settingsNotifMessages,
            value: p.messages,
            onChanged: (v) => _save(p.copyWith(messages: v)),
          ),
          ToggleRow(
            icon: AtIcons.image,
            hue: AtHue.kraft,
            title: l10n.settingsNotifMemories,
            value: p.memories,
            onChanged: (v) => _save(p.copyWith(memories: v)),
          ),
          ToggleRow(
            icon: AtIcons.smile,
            hue: AtHue.coral,
            title: l10n.settingsNotifReactions,
            value: p.reactions,
            onChanged: (v) => _save(p.copyWith(reactions: v)),
          ),
          ToggleRow(
            icon: AtIcons.calendar,
            hue: AtHue.cini,
            title: l10n.settingsNotifPlans,
            value: p.milestones && p.datePlans,
            onChanged: (v) => _save(p.copyWith(milestones: v, datePlans: v)),
          ),
          ToggleRow(
            icon: AtIcons.moon,
            hue: AtHue.lav,
            title: l10n.settingsNotifReminder,
            value: p.dailyQuestion && p.gentleReminder,
            onChanged: (v) =>
                _save(p.copyWith(dailyQuestion: v, gentleReminder: v)),
          ),
        ] else if (prefs.hasError)
          ErrorState(
            compact: true,
            message: mapError(prefs.error!).message(l10n),
            onRetry: () => ref.invalidate(notificationPrefsProvider),
          )
        else
          Skeleton(child: SkeletonBox.lines(4, height: 18)),
        if (p != null && p.dailyQuestion && p.gentleReminder) ...[
          const SizedBox(height: 22),
          Semantics(
            header: true,
            child: AtEyebrow(l10n.settingsNotifReminderHour),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AtChip(
                l10n.settingsReminderAuto,
                key: const ValueKey('reminder-auto'),
                on: p.reminderAuto,
                hue: AtHue.lav,
                onPressed: () => _save(p.copyWith(reminderAuto: true)),
              ),
              for (final h in NotificationPrefs.reminderHours)
                AtChip(
                  l10n.settingsNotifReminderAt(h.toString().padLeft(2, '0')),
                  on: !p.reminderAuto && p.reminderHour == h,
                  hue: AtHue.lav,
                  onPressed: () =>
                      _save(p.copyWith(reminderHour: h, reminderAuto: false)),
                ),
            ],
          ),
          if (p.reminderAuto) ...[
            const SizedBox(height: 10),
            Text(
              l10n.settingsReminderAutoHint,
              style: AtType.cap.copyWith(color: at.ivory2),
            ),
          ],
        ],
        if (_notice case final notice?) ...[
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: Text(notice, style: AtType.cap.copyWith(color: at.ivory2)),
          ),
        ],
      ],
    );
  }
}
