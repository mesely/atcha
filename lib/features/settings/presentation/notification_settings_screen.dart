import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/failure.dart';
import '../../../design/design.dart';
import 'settings_providers.dart';

class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  ConsumerState<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends ConsumerState<NotificationSettingsScreen> {
  String? _notice;

  Future<void> _setPrefs(NotificationPrefs next) async {
    final prev = ref.read(notificationPrefsProvider).value;
    if (prev == next) return;
    try {
      await ref.read(settingsRepositoryProvider).updatePrefs(next);
      ref.invalidate(notificationPrefsProvider);
      setState(() => _notice = null);
    } catch (e) {
      if (!mounted) return;
      setState(() => _notice = mapError(e).message(context.l10n));
    }
  }

  Future<void> _askPush() async {
    await ref.read(settingsRepositoryProvider).askPushPermission();
    ref.invalidate(pushPermissionProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final prefs = ref.watch(notificationPrefsProvider);
    final permission = ref.watch(pushPermissionProvider).value;
    final p = prefs.value;

    return AtchaPage(
      title: 'Bildirimler', // fallback hardcode, replace with l10n.settingsSectionNotifications
      notice: _notice,
      children: [
        AtchaPageTitle(title: 'Bildirimler'),
        
        const SizedBox(height: AtchaSpace.lg),
        
        switch (permission) {
          PushPermission.notDetermined => AtchaListTile(
            leading: AtchaIcons.notifications,
            title: l10n.settingsPushAllow,
            subtitle: l10n.settingsPushAllowDetail,
            onPressed: _askPush,
          ),
          PushPermission.denied => AtchaListTile(
            leading: AtchaIcons.notificationsOff,
            title: l10n.settingsPushDenied,
            subtitle: l10n.settingsPushDeniedDetail,
          ),
          PushPermission.unavailable => AtchaListTile(
            leading: AtchaIcons.notificationsOff,
            title: l10n.settingsPushUnavailable,
            subtitle: l10n.settingsPushUnavailableDetail,
          ),
          PushPermission.granted || null => const SizedBox.shrink(),
        },
        
        if (p != null) ...[
          Padding(
            padding: const EdgeInsets.only(top: AtchaSpace.x2l, bottom: AtchaSpace.xs),
            child: SectionHeader(title: l10n.settingsNotifDaily), // Using as category
          ),
          AtchaSwitchTile(
            title: l10n.settingsNotifDaily,
            value: p.dailyQuestion,
            onChanged: (v) => _setPrefs(p.copyWith(dailyQuestion: v)),
          ),
          AtchaSwitchTile(
            title: l10n.settingsNotifReminder,
            subtitle: l10n.settingsNotifReminderDetail,
            value: p.gentleReminder,
            onChanged: (v) => _setPrefs(p.copyWith(gentleReminder: v)),
          ),
          
          Padding(
            padding: const EdgeInsets.only(top: AtchaSpace.x2l, bottom: AtchaSpace.xs),
            child: SectionHeader(title: 'Partner'), 
          ),
          AtchaSwitchTile(
            title: l10n.settingsNotifPartner,
            subtitle: l10n.settingsNotifPartnerDetail,
            value: p.partnerActivity,
            onChanged: (v) => _setPrefs(p.copyWith(partnerActivity: v)),
          ),
          
          Padding(
            padding: const EdgeInsets.only(top: AtchaSpace.x2l, bottom: AtchaSpace.xs),
            child: SectionHeader(title: 'Özel Günler'),
          ),
          AtchaSwitchTile(
            title: l10n.settingsNotifMilestones,
            value: p.milestones,
            onChanged: (v) => _setPrefs(p.copyWith(milestones: v)),
          ),
        ] else if (prefs.hasError)
          ErrorState(
            compact: true,
            message: mapError(prefs.error!).message(l10n),
            onRetry: () => ref.invalidate(notificationPrefsProvider),
          )
        else
          Skeleton(child: SkeletonBox.lines(4, height: 18)),
      ],
    );
  }
}
