import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/supabase/failure.dart';
import '../../../../design/design.dart';
import '../../../notifications/data/ios_local_notifications.dart';
import '../../../notifications/data/push_service.dart';
import '../../../notifications/presentation/push_coordinator.dart';
import '../../domain/notification_prefs.dart';
import '../settings_providers.dart';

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
    final colors = context.colors;
    final type = context.type;
    final prefs = ref.watch(notificationPrefsProvider);
    final p = prefs.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showPermission &&
            ref.watch(pushPermissionProvider).value ==
                PushPermission.notDetermined)
          Padding(
            // Breathing room before the group heading below.
            padding: const EdgeInsets.only(bottom: AtchaSpace.lg),
            child: AtchaButton.secondary(
              label: l10n.settingsPushAllow,
              loading: _authorizing,
              onPressed: _allow,
            ),
          ),
        if (widget.showPermission &&
            ref.watch(pushPermissionProvider).value == PushPermission.denied)
          AtchaListTile(
            title: l10n.settingsPushDenied,
            value: l10n.settingsOpenSystemSettings,
            onPressed: () async {
              final service = ref.read(pushServiceProvider);
              if (service is IosLocalNotifications) {
                await service.openSettings();
              } else {
                Toast.show(context, context.l10n.settingsPushDeniedDetail);
              }
            },
          ),
        if (p != null)
          AtchaListGroup(
            title: l10n.settingsSectionNotifications,
            children: [
              AtchaSwitchTile(
                leading: AtchaIcons.notifications,
                title: l10n.settingsNotifEnabled,
                value: p.enabled,
                onChanged: (v) => _save(p.copyWith(enabled: v)),
              ),
              AtchaSwitchTile(
                leading: AtchaIcons.heart,
                title: l10n.settingsNotifActivities,
                value: p.partnerActivity,
                onChanged: (v) => _save(p.copyWith(partnerActivity: v)),
              ),
              AtchaSwitchTile(
                leading: AtchaIcons.chat,
                title: l10n.settingsNotifMessages,
                value: p.messages,
                onChanged: (v) => _save(p.copyWith(messages: v)),
              ),
              AtchaSwitchTile(
                leading: AtchaIcons.timeline,
                title: l10n.settingsNotifMemories,
                value: p.memories,
                onChanged: (v) => _save(p.copyWith(memories: v)),
              ),
              AtchaSwitchTile(
                leading: AtchaIcons.heart,
                title: l10n.settingsNotifReactions,
                value: p.reactions,
                onChanged: (v) => _save(p.copyWith(reactions: v)),
              ),
              AtchaSwitchTile(
                leading: AtchaIcons.anniversary,
                title: l10n.settingsNotifPlans,
                value: p.milestones && p.datePlans,
                onChanged: (v) =>
                    _save(p.copyWith(milestones: v, datePlans: v)),
              ),
              AtchaSwitchTile(
                leading: AtchaIcons.moon,
                title: l10n.settingsNotifReminder,
                value: p.dailyQuestion && p.gentleReminder,
                onChanged: (v) =>
                    _save(p.copyWith(dailyQuestion: v, gentleReminder: v)),
              ),
            ],
          )
        else if (prefs.hasError)
          ErrorState(
            compact: true,
            message: mapError(prefs.error!).message(l10n),
            onRetry: () => ref.invalidate(notificationPrefsProvider),
          )
        else
          Skeleton(child: SkeletonBox.lines(4, height: 18)),
        if (p != null && p.dailyQuestion && p.gentleReminder) ...[
          const SizedBox(height: AtchaSpace.lg),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.xs),
            child: Text(
              l10n.settingsNotifReminderHour,
              style: type.subhead.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: AtchaSpace.sm),
          Wrap(
            spacing: AtchaSpace.sm,
            runSpacing: AtchaSpace.sm,
            children: [
              AtchaChip(
                key: const ValueKey('reminder-auto'),
                label: l10n.settingsReminderAuto,
                selected: p.reminderAuto,
                onPressed: () => _save(p.copyWith(reminderAuto: true)),
              ),
              for (final h in NotificationPrefs.reminderHours)
                AtchaChip(
                  label: l10n.settingsNotifReminderAt(
                    h.toString().padLeft(2, '0'),
                  ),
                  selected: !p.reminderAuto && p.reminderHour == h,
                  onPressed: () =>
                      _save(p.copyWith(reminderHour: h, reminderAuto: false)),
                ),
            ],
          ),
          if (p.reminderAuto) ...[
            const SizedBox(height: AtchaSpace.sm),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.xs),
              child: Text(
                l10n.settingsReminderAutoHint,
                style: type.footnote.copyWith(color: colors.textSecondary),
              ),
            ),
          ],
        ],

        if (_notice case final notice?)
          Text(
            notice,
            style: type.footnote.copyWith(color: colors.textSecondary),
          ),
      ],
    );
  }
}
