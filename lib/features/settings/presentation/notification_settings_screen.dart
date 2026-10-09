import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../notifications/data/push_service.dart';
import '../../notifications/presentation/push_coordinator.dart';
import '../domain/notification_prefs.dart';
import 'settings_providers.dart';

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
  String? _notice;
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

  Future<void> _save(NotificationPrefs next) async {
    setState(() => _notice = null);
    try {
      await ref.read(notificationPrefsProvider.notifier).save(next);
    } on Object catch (e) {
      if (mounted) setState(() => _notice = mapError(e).message(context.l10n));
    }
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
    final colors = context.colors;
    final type = context.type;
    final permission = ref.watch(pushPermissionProvider).value;
    final prefs = ref.watch(notificationPrefsProvider);
    final p = prefs.value;
    final off =
        permission == PushPermission.denied ||
        permission == PushPermission.unavailable;

    final ritual = AtchaArtwork.dailyRitual.isBuilt(colors.variant);
    return AtchaPage(
      notice: _notice,
      children: [
        // The daily ritual (#39/40) leads; the small object steps aside.
        if (ritual) ...[
          const AtchaHeroArt(
            AtchaArtwork.dailyRitual,
            heightFraction: 0.22,
            maxHeight: 170,
          ),
          const SizedBox(height: AtchaSpace.md),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: AtchaPageTitle(
                title: l10n.settingsSectionNotifications,
                lead: l10n.notifLead,
              ),
            ),
            if (!ritual) ...[
              const SizedBox(width: AtchaSpace.md),
              ArtObject(
                off ? AtchaObject.crescentMoon : AtchaObject.loveLetter,
                size: 84,
                tilt: 8,
              ).atchaPop(),
            ],
          ],
        ),
        const SizedBox(height: AtchaSpace.xl),
        AnimatedSwitcher(
          duration: context.motion.base,
          child: KeyedSubtree(
            key: ValueKey(permission),
            child: switch (permission) {
              PushPermission.notDetermined => _PermissionCard(
                icon: AtchaIcons.notifications,
                title: l10n.pushPromptTitle,
                body: l10n.settingsPushAllowDetail,
                action: AtchaButton.primary(
                  label: l10n.settingsPushAllow,
                  icon: AtchaIcons.notifications,
                  compact: true,
                  loading: _asking,
                  onPressed: _asking ? null : _ask,
                ),
              ),
              PushPermission.granted => _PermissionCard(
                icon: AtchaIcons.successFill,
                iconColor: colors.sage,
                title: l10n.notifGrantedTitle,
                body: l10n.notifGrantedDetail,
              ),
              PushPermission.denied => _PermissionCard(
                icon: AtchaIcons.notificationsOff,
                iconColor: colors.terracotta,
                title: l10n.settingsPushDenied,
                body: l10n.settingsPushDeniedDetail,
              ),
              PushPermission.unavailable => _PermissionCard(
                icon: AtchaIcons.notificationsOff,
                title: l10n.settingsPushUnavailable,
                body: l10n.settingsPushUnavailableDetail,
              ),
              null => const SizedBox(height: 96),
            },
          ),
        ),
        const SizedBox(height: AtchaSpace.x2l),
        if (p != null)
          AtchaListGroup(
            title: l10n.notifTypesTitle,
            children: [
              AtchaSwitchTile(
                leading: AtchaIcons.heart,
                title: l10n.settingsNotifPartner,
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
                title: l10n.settingsNotifMilestones,
                value: p.milestones,
                onChanged: (v) => _save(p.copyWith(milestones: v)),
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
        if (p != null && off) ...[
          const SizedBox(height: AtchaSpace.md),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.xs),
            child: Text(
              l10n.notifDeniedNote,
              style: type.footnote.copyWith(color: colors.textTertiary),
            ),
          ),
        ],
      ],
    );
  }
}

/// This phone's permission, in one glass card.
class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.icon,
    required this.title,
    required this.body,
    this.iconColor,
    this.action,
  });

  final IconData icon;
  final Color? iconColor;
  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return Semantics(
      liveRegion: true,
      child: GlassSurface(
        padding: const EdgeInsets.all(AtchaSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  icon,
                  size: AtchaIcons.scaled(context, 22),
                  color: iconColor ?? colors.textPrimary,
                ),
                const SizedBox(width: AtchaSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: type.headline.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AtchaSpace.xxs),
                      Text(
                        body,
                        style: type.subhead.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (action != null) ...[
              const SizedBox(height: AtchaSpace.lg),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
