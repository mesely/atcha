import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/time/clock.dart';
import '../../../design/design.dart';
import '../../notifications/data/push_service.dart';
import '../../notifications/presentation/push_coordinator.dart';
import '../../onboarding/presentation/widgets/date_field.dart'
    show earliestStartDate;
import '../../premium/data/entitlement_repository.dart';
import '../../session/data/session_repository.dart';
import '../../session/domain/session_snapshot.dart';
import '../../session/presentation/session_controller.dart';
import '../data/export_sharer.dart';
import '../data/settings_repository.dart';
import '../domain/notification_prefs.dart';
import 'settings_providers.dart';

/// Profile, partner link, question tone, notifications, premium and the
/// privacy controls, grouped from most to least used. Every destructive
/// action explains itself and asks; unlinking and deleting need a typed
/// word.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String? _notice;
  bool _busy = false;
  bool _flirtyBusy = false;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      // The permission may have changed in the phone settings, and the
      // partner may have changed shared state (mutual consent, premium).
      onResume: _refreshShared,
    );
    // Settings shows shared state; read it fresh when opened.
    unawaited(Future.microtask(_refreshShared));
  }

  Future<void> _refreshShared() async {
    ref
      ..invalidate(pushPermissionProvider)
      ..invalidate(entitlementProvider);
    await ref.read(sessionProvider.notifier).refresh();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  SettingsRepository get _repo => ref.read(settingsRepositoryProvider);

  /// Runs [action]; failures become one quiet line in the bar.
  Future<bool> _run(Future<void> Function() action) async {
    setState(() => _notice = null);
    try {
      await action();
      return true;
    } on Object catch (e) {
      if (mounted) setState(() => _notice = mapError(e).message(context.l10n));
      return false;
    }
  }

  Future<void> _refreshSession() =>
      ref.read(sessionProvider.notifier).refresh();

  Future<void> _editName(SessionSnapshot s) async {
    final l10n = context.l10n;
    final controller = TextEditingController(text: s.displayName);
    final name = await showAtchaBottomSheet<String>(
      context,
      title: l10n.settingsNameSheet,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheet) {
          final valid =
              controller.text.trim().isNotEmpty &&
              controller.text.trim().length <= 40;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AtchaTextField(
                controller: controller,
                label: l10n.settingsName,
                maxLength: 40,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                onChanged: (_) => setSheet(() {}),
              ),
              const SizedBox(height: AtchaSpace.xl),
              AtchaButton.primary(
                label: l10n.commonSave,
                onPressed: valid
                    ? () => Navigator.of(context).pop(controller.text.trim())
                    : null,
              ),
            ],
          );
        },
      ),
    );
    controller.dispose();
    if (name == null || name == s.displayName) return;
    if (await _run(() => _repo.updateDisplayName(name))) {
      await _refreshSession();
    }
  }

  Future<void> _editStart(CoupleInfo couple) async {
    final picked = await showAtchaDatePicker(
      context,
      title: context.l10n.settingsStartDate,
      initial: couple.relationshipStart,
      first: earliestStartDate,
      last: ref.read(clockProvider)(),
    );
    if (picked == null) return;
    if (await _run(
      () => _repo.updateCouple(couple.id, relationshipStart: picked),
    )) {
      await _refreshSession();
    }
  }

  Future<void> _setLongDistance(CoupleInfo couple, bool value) async {
    if (await _run(() => _repo.updateCouple(couple.id, longDistance: value))) {
      await _refreshSession();
    }
  }

  Future<void> _setFlirty(bool allow) async {
    setState(() => _flirtyBusy = true);
    await _run(() => _repo.setFlirtyConsent(allow: allow));
    await _refreshSession();
    if (mounted) setState(() => _flirtyBusy = false);
  }

  Future<void> _setPrefs(NotificationPrefs next) =>
      _run(() => ref.read(notificationPrefsProvider.notifier).save(next));

  Future<void> _askPush() async {
    await ref.read(pushCoordinatorProvider).requestAndRegister();
    ref.invalidate(pushPermissionProvider);
  }

  Future<void> _export() async {
    setState(() => _busy = true);
    final ok = await _run(() async {
      final json = await _repo.exportData();
      final day = DateFormat('yyyy-MM-dd').format(ref.read(clockProvider)());
      await ref.read(exportSharerProvider).shareJson('atcha-$day.json', json);
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Toast.show(context, context.l10n.settingsExportReady);
  }

  Future<void> _unlink(SessionSnapshot s) async {
    final l10n = context.l10n;
    final proceed = await showAtchaBottomSheet<bool>(
      context,
      title: l10n.settingsUnlinkTitle,
      builder: (sheet) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.settingsUnlinkBody,
            style: sheet.type.body.copyWith(color: sheet.colors.textSecondary),
          ),
          const SizedBox(height: AtchaSpace.xl),
          AtchaButton.secondary(
            label: l10n.settingsUnlinkExportFirst,
            icon: AtchaIcons.export,
            onPressed: () {
              Navigator.of(sheet).pop(false);
              unawaited(_export());
            },
          ),
          const SizedBox(height: AtchaSpace.sm),
          AtchaButton.destructive(
            label: l10n.settingsUnlink,
            onPressed: () => Navigator.of(sheet).pop(true),
          ),
        ],
      ),
    );
    if (proceed != true || !mounted) return;
    final confirmed = await showAtchaConfirm(
      context,
      title: l10n.settingsUnlinkConfirmTitle,
      message: l10n.settingsUnlinkConfirmBody,
      confirmLabel: l10n.settingsUnlink,
      destructive: true,
      typedConfirmation: l10n.settingsUnlinkWord,
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy = true);
    final ok = await _run(_repo.leaveCouple);
    if (ok) {
      await _refreshSession();
      ref.invalidate(entitlementProvider);
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      Toast.show(context, l10n.settingsUnlinked);
      GoRouter.maybeOf(context)?.go(Routes.today);
    }
  }

  Future<void> _signOut() async {
    final l10n = context.l10n;
    final ok = await showAtchaConfirm(
      context,
      title: l10n.settingsSignOutTitle,
      message: l10n.settingsSignOutBody,
      confirmLabel: l10n.settingsSignOut,
    );
    if (!ok) return;
    await _run(ref.read(sessionRepositoryProvider).signOut);
  }

  Future<void> _deleteAccount() async {
    final l10n = context.l10n;
    final ok = await showAtchaConfirm(
      context,
      title: l10n.settingsDeleteTitle,
      message: l10n.settingsDeleteBody,
      confirmLabel: l10n.settingsDeleteConfirm,
      destructive: true,
      typedConfirmation: l10n.settingsDeleteWord,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    final deleted = await _run(_repo.deleteAccount);
    if (!deleted) {
      if (mounted) setState(() => _busy = false);
      return;
    }
    // The account is gone on the server; end the local session and clear
    // what this device kept for it.
    try {
      await ref.read(sessionRepositoryProvider).signOut();
    } on Object {
      // Already signed out by the deletion.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = ref.watch(sessionProvider).value;
    final prefs = ref.watch(notificationPrefsProvider);
    final permission = ref.watch(pushPermissionProvider).value;
    final premium = ref.watch(isPremiumProvider);
    final locale = Localizations.localeOf(context).toLanguageTag();

    if (session == null) {
      return AtchaPage(
        children: [
          AtchaPageTitle(title: l10n.settingsTitle),
          const SizedBox(height: AtchaSpace.x2l),
          Skeleton(child: SkeletonBox.lines(6, height: 18)),
        ],
      );
    }
    final couple = session.couple;
    final partner = session.partner?.firstName ?? '';
    final flirtyNote = couple?.flirtyEnabled == true
        ? l10n.settingsFlirtyMutual
        : session.allowFlirty
        ? l10n.settingsFlirtyMine
        : l10n.settingsFlirtyOff;
    final p = prefs.value;

    Widget section(String title) => Padding(
      padding: const EdgeInsets.only(
        top: AtchaSpace.x2l,
        bottom: AtchaSpace.xs,
      ),
      child: SectionHeader(title: title),
    );

    return AtchaPage(
      notice: _notice,
      children: [
        AtchaPageTitle(title: l10n.settingsTitle),
        section(l10n.settingsSectionYou),
        AtchaListTile(
          leading: AtchaIcons.profile,
          title: l10n.settingsName,
          value: session.displayName,
          onPressed: _busy ? null : () => _editName(session),
        ),
        if (couple != null) ...[
          AtchaListTile(
            leading: AtchaIcons.anniversary,
            title: l10n.settingsStartDate,
            value: couple.relationshipStart == null
                ? l10n.settingsStartDateEmpty
                : DateFormat.yMMMd(locale).format(couple.relationshipStart!),
            onPressed: _busy ? null : () => _editStart(couple),
          ),
          AtchaSwitchTile(
            title: l10n.settingsLongDistance,
            subtitle: l10n.settingsLongDistanceDetail,
            value: couple.longDistance,
            onChanged: _busy ? null : (v) => _setLongDistance(couple, v),
          ),
        ],
        section(l10n.settingsSectionPartner),
        if (session.isConnected) ...[
          AtchaListTile(
            leading: AtchaIcons.us,
            title: l10n.settingsConnectedWith(
              partner.isEmpty ? l10n.partnerFallbackName : partner,
            ),
            subtitle: couple?.connectedAt == null
                ? null
                : l10n.settingsConnectedSince(
                    DateFormat.yMMMMd(locale).format(couple!.connectedAt!),
                  ),
          ),
          AtchaListTile(
            leading: AtchaIcons.unlink,
            title: l10n.settingsUnlink,
            destructive: true,
            onPressed: _busy ? null : () => _unlink(session),
          ),
        ] else
          AtchaListTile(
            leading: AtchaIcons.link,
            title: l10n.settingsInvite,
            onPressed: () => context.push(Routes.connect),
          ),
        section(l10n.settingsSectionQuestions),
        AtchaSwitchTile(
          title: l10n.settingsFlirty,
          subtitle: flirtyNote,
          value: session.allowFlirty,
          onChanged: _flirtyBusy ? null : _setFlirty,
        ),
        section(l10n.settingsSectionNotifications),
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
          AtchaSwitchTile(
            title: l10n.settingsNotifDaily,
            value: p.dailyQuestion,
            onChanged: (v) => _setPrefs(p.copyWith(dailyQuestion: v)),
          ),
          AtchaSwitchTile(
            title: l10n.settingsNotifPartner,
            subtitle: l10n.settingsNotifPartnerDetail,
            value: p.partnerActivity,
            onChanged: (v) => _setPrefs(p.copyWith(partnerActivity: v)),
          ),
          AtchaSwitchTile(
            title: l10n.settingsNotifMilestones,
            value: p.milestones,
            onChanged: (v) => _setPrefs(p.copyWith(milestones: v)),
          ),
          AtchaSwitchTile(
            title: l10n.settingsNotifReminder,
            subtitle: l10n.settingsNotifReminderDetail,
            value: p.gentleReminder,
            onChanged: (v) => _setPrefs(p.copyWith(gentleReminder: v)),
          ),
        ] else if (prefs.hasError)
          ErrorState(
            compact: true,
            message: mapError(prefs.error!).message(l10n),
            onRetry: () => ref.invalidate(notificationPrefsProvider),
          )
        else
          Skeleton(child: SkeletonBox.lines(3, height: 18)),
        section(l10n.settingsSectionPremium),
        AtchaListTile(
          leading: AtchaIcons.premium,
          title: l10n.settingsPremium,
          value: premium ? l10n.settingsPremiumOn : null,
          onPressed: () => context.push(Routes.premium(source: 'settings')),
        ),
        section(l10n.settingsSectionData),
        AtchaListTile(
          leading: AtchaIcons.export,
          title: l10n.settingsExport,
          subtitle: l10n.settingsExportDetail,
          onPressed: _busy ? null : _export,
        ),
        AtchaListTile(
          leading: AtchaIcons.signOut,
          title: l10n.settingsSignOut,
          onPressed: _busy ? null : _signOut,
        ),
        AtchaListTile(
          leading: AtchaIcons.deleteAccount,
          title: l10n.settingsDeleteAccount,
          destructive: true,
          divider: false,
          onPressed: _busy ? null : _deleteAccount,
        ),
      ],
    );
  }
}
