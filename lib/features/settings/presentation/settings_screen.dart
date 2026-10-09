import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/legal_links.dart';
import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/time/clock.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../couple/domain/connected_moment_rule.dart' show daysTogether;
import '../../notifications/data/push_service.dart';
import '../../notifications/presentation/push_coordinator.dart';

import '../../onboarding/presentation/widgets/date_field.dart'
    show earliestStartDate;
import '../../premium/data/entitlement_repository.dart';
import '../../session/data/session_repository.dart';
import '../../session/domain/session_snapshot.dart';
import '../../session/presentation/avatar_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../data/export_sharer.dart';
import '../data/settings_repository.dart';
import 'settings_providers.dart';
import 'widgets/settings_parts.dart';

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
  bool _exporting = false;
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

  Future<void> _export() async {
    setState(() => _busy = _exporting = true);
    final ok = await _run(() async {
      final json = await _repo.exportData();
      final day = DateFormat('yyyy-MM-dd').format(ref.read(clockProvider)());
      await ref.read(exportSharerProvider).shareJson('atcha-$day.json', json);
    });
    if (!mounted) return;
    setState(() => _busy = _exporting = false);
    if (ok) {
      unawaited(AtchaHaptics.success());
      Toast.show(
        context,
        context.l10n.settingsExportReady,
        kind: ToastKind.success,
        bottomOffset: AtchaSpace.x3l,
      );
    }
  }

  Future<void> _unlink(SessionSnapshot s) async {
    final l10n = context.l10n;
    final proceed = await showAtchaBottomSheet<bool>(
      context,
      title: l10n.settingsUnlinkTitle,
      // Scrolls when large text makes it taller than the screen.
      builder: (sheet) => SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.settingsUnlinkBody,
              style: sheet.type.body.copyWith(
                color: sheet.colors.textSecondary,
              ),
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
    await ref.read(pushCoordinatorProvider).unregister();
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

  void _openLicenses() {
    final l10n = context.l10n;
    // The art credits (Fluent, Noto); idempotent, normally done at launch.
    registerArtLicenses();
    showLicensePage(
      context: context,
      applicationName: context.l10n.appName,
      applicationLegalese: l10n.settingsLicensesDetail,
      applicationIcon: const Padding(
        padding: EdgeInsets.all(AtchaSpace.lg),
        child: AtchaScene(AtchaIllustration.markIvory, width: 72),
      ),
    );
  }

  String _notificationSummary(PushPermission? permission) {
    final l10n = context.l10n;
    return switch (permission) {
      PushPermission.granted => l10n.settingsNotifSummaryOn,
      PushPermission.denied => l10n.settingsNotifSummaryDenied,
      PushPermission.unavailable => l10n.settingsNotifSummaryUnavailable,
      PushPermission.notDetermined => l10n.settingsNotifSummaryAsk,
      null => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = ref.watch(sessionProvider).value;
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
    final connected = session.isConnected;
    final partnerFirst = session.partner?.firstName ?? '';
    final partner = partnerFirst.isEmpty
        ? l10n.partnerFallbackName
        : partnerFirst;
    final flirtyNote = couple?.flirtyEnabled == true
        ? l10n.settingsFlirtyMutual
        : session.allowFlirty
        ? l10n.settingsFlirtyMine
        : l10n.settingsFlirtyOff;
    final start = couple?.relationshipStart;
    final today = ref.read(clockProvider)();

    Widget gap() => const SizedBox(height: AtchaSpace.xl);
    final largeText = MediaQuery.textScalerOf(context).scale(10) > 13;
    final startText = couple?.relationshipStart == null
        ? l10n.settingsStartDateEmpty
        : DateFormat.yMMMd(locale).format(couple!.relationshipStart!);

    return AtchaPage(
      notice: _notice,
      children: [
        AtchaPageTitle(title: l10n.settingsTitle),
        const SizedBox(height: AtchaSpace.lg),
        CoupleHeader(
          yourName: session.me.firstName,
          partnerName: connected ? partnerFirst : null,
          yourImage: ref.watch(myAvatarImageProvider),
          partnerImage: connected
              ? ref.watch(partnerAvatarImageProvider)
              : null,
          title: connected
              ? l10n.settingsCoupleNames(session.me.firstName, partner)
              : session.displayName,
          subtitle: connected
              ? start == null
                    ? l10n.settingsHeaderNoDate
                    : l10n.settingsHeaderDays(daysTogether(start, today))
              : couple == null
              ? l10n.settingsHeaderEdit
              : l10n.settingsHeaderSolo,
          onPressed: () => context.push(Routes.profile),
        ).atchaEntrance(),
        if (couple != null) ...[
          gap(),
          AtchaListGroup(
            title: l10n.settingsSectionRelationship,
            children: [
              AtchaListTile(
                leading: AtchaIcons.anniversary,
                title: l10n.settingsStartDate,
                // Large text: the value moves under the title, where it
                // has the row's full width.
                value: largeText ? null : startText,
                subtitle: largeText ? startText : null,
                onPressed: _busy ? null : () => _editStart(couple),
              ),
              AtchaSwitchTile(
                leading: AtchaIcons.longDistance,
                title: l10n.settingsLongDistance,
                subtitle: l10n.settingsLongDistanceDetail,
                value: couple.longDistance,
                onChanged: _busy ? null : (v) => _setLongDistance(couple, v),
              ),
            ],
          ),
        ],
        gap(),
        if (couple == null)
          // The shared space was closed (an unlink, by either of you).
          PartnerLeftCard(
            title: l10n.settingsPartnerLeftTitle,
            body: l10n.settingsPartnerLeftBody,
            actionLabel: l10n.settingsReconnect,
            onAction: () => context.push(Routes.connect),
          )
        else
          AtchaListGroup(
            title: l10n.settingsSectionPartner,
            children: [
              if (connected) ...[
                AtchaListTile(
                  leading: AtchaIcons.us,
                  title: l10n.settingsConnectedWith(partner),
                  subtitle: couple.connectedAt == null
                      ? null
                      : l10n.settingsConnectedSince(
                          DateFormat.yMMMMd(locale).format(couple.connectedAt!),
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
            ],
          ),
        gap(),
        AtchaListGroup(
          title: l10n.settingsSectionQuestions,
          children: [
            AtchaListTile(
              leading: AtchaIcons.sparkle,
              title: l10n.personalizationTitle,
              subtitle: l10n.personalizationOptional,
              onPressed: () => context.push(Routes.personalization),
            ),
            AtchaSwitchTile(
              leading: AtchaIcons.flirty,
              title: l10n.settingsFlirty,
              subtitle: flirtyNote,
              value: session.allowFlirty,
              onChanged: _flirtyBusy ? null : _setFlirty,
            ),
            if (connected)
              FlirtyConsentPanel(
                mine: session.allowFlirty,
                mutual: couple?.flirtyEnabled == true,
                partnerName: partner,
              ),
          ],
        ),
        gap(),
        AtchaListGroup(
          title: l10n.settingsSectionNotifications,
          children: [
            AtchaListTile(
              leading:
                  permission == PushPermission.denied ||
                      permission == PushPermission.unavailable
                  ? AtchaIcons.notificationsOff
                  : AtchaIcons.notifications,
              title: l10n.settingsSectionNotifications,
              value: largeText ? null : _notificationSummary(permission),
              subtitle: largeText ? _notificationSummary(permission) : null,
              onPressed: () async {
                await context.push(Routes.notificationSettings);
                ref.invalidate(pushPermissionProvider);
              },
            ),
          ],
        ),
        gap(),
        const ThemeChoice(),
        gap(),
        PremiumEntry(
          title: l10n.settingsPremium,
          subtitle: premium
              ? l10n.settingsPremiumActiveDetail
              : l10n.settingsPremiumTeaser,
          value: premium ? l10n.settingsPremiumOn : null,
          onPressed: () => context.push(Routes.premium(source: 'settings')),
        ),
        gap(),
        AtchaListGroup(
          title: l10n.settingsSectionData,
          children: [
            AtchaListTile(
              leading: AtchaIcons.export,
              title: l10n.settingsExport,
              subtitle: l10n.settingsExportDetail,
              trailing: _exporting ? const AtchaSpinner(size: 16) : null,
              onPressed: _busy ? null : _export,
            ),
            AtchaListTile(
              leading: AtchaIcons.handHeart,
              title: l10n.settingsSafety,
              subtitle: l10n.settingsSafetyDetail,
              onPressed: () => context.push(Routes.safety),
            ),
            AtchaListTile(
              leading: AtchaIcons.privacy,
              title: l10n.legalPrivacy,
              subtitle: l10n.settingsLegalDetail,
              trailing: Icon(
                AtchaIcons.external,
                size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
                color: context.colors.textTertiary,
              ),
              onPressed: LegalPage.privacy.open,
            ),
            AtchaListTile(
              leading: AtchaIcons.info,
              title: l10n.legalTerms,
              subtitle: l10n.settingsLegalDetail,
              trailing: Icon(
                AtchaIcons.external,
                size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
                color: context.colors.textTertiary,
              ),
              onPressed: LegalPage.terms.open,
            ),
            AtchaListTile(
              leading: AtchaIcons.info,
              title: l10n.settingsLicenses,
              subtitle: l10n.settingsLicensesDetail,
              onPressed: _openLicenses,
            ),
          ],
        ),
        gap(),
        AtchaListGroup(
          title: l10n.settingsSectionAccount,
          children: [
            AtchaListTile(
              leading: AtchaIcons.signOut,
              title: l10n.settingsSignOut,
              onPressed: _busy ? null : _signOut,
            ),
            AtchaListTile(
              leading: AtchaIcons.deleteAccount,
              title: l10n.settingsDeleteAccount,
              destructive: true,
              onPressed: _busy ? null : _deleteAccount,
            ),
          ],
        ),
      ],
    );
  }
}
