import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design/art/art.dart';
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
                action: AtchaButton.secondary(
                  label: l10n.settingsOpenSystemSettings,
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
        const NotificationPreferencesPanel(showPermission: false),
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
