import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/supabase/failure.dart';
import '../../../../design/design.dart';
import '../../../home_widget/widget_sync.dart';
import '../../domain/notification_prefs.dart';
import '../settings_providers.dart';

/// The same account preferences in Settings and the permission detail page.
/// Reading this panel never writes defaults over an existing opt-out.
class NotificationPreferencesPanel extends ConsumerStatefulWidget {
  const NotificationPreferencesPanel({super.key});
  @override
  ConsumerState<NotificationPreferencesPanel> createState() => _PanelState();
}

class _PanelState extends ConsumerState<NotificationPreferencesPanel> {
  String? _notice;
  bool _saving = false;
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
                subtitle: l10n.settingsNotifPartnerDetail,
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
                subtitle: l10n.settingsNotifReminderDetail,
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
              for (final h in NotificationPrefs.reminderHours)
                AtchaChip(
                  label: l10n.settingsNotifReminderAt(
                    h.toString().padLeft(2, '0'),
                  ),
                  selected: p.reminderHour == h,
                  onPressed: () => _save(p.copyWith(reminderHour: h)),
                ),
            ],
          ),
        ],

        AtchaSwitchTile(
          leading: AtchaIcons.privacy,
          title: l10n.settingsWidgetNames,
          value: ref.watch(widgetShowNamesProvider),
          onChanged: ref.read(widgetShowNamesProvider.notifier).set,
        ),
        if (_notice case final notice?)
          Text(
            notice,
            style: type.footnote.copyWith(color: colors.textSecondary),
          ),
      ],
    );
  }
}
