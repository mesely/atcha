import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/legal_links.dart';
import '../../../app/router.dart';
import '../../../core/app_version.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/time/clock.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../couple/domain/connected_moment_rule.dart' show daysTogether;
import '../../notifications/presentation/push_coordinator.dart';
import '../../onboarding/presentation/widgets/date_field.dart'
    show earliestStartDate;
import '../../premium/data/entitlement_repository.dart';
import '../../session/data/session_repository.dart';
import '../../session/domain/session_snapshot.dart';
import '../../session/presentation/session_controller.dart';
import '../../together/data/presence.dart';
import '../data/export_sharer.dart';
import '../data/intimate_repository.dart';
import '../data/settings_repository.dart';
import 'profile_screen.dart';
import 'settings_providers.dart';
import 'widgets/language_tile.dart';
import 'widgets/notification_preferences_panel.dart';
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
    if (mounted) {
      unawaited(
        ref
            .read(pushCoordinatorProvider)
            .registerIfAllowed()
            .catchError((Object _) {}),
      );
    }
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

  var _intimateBusy = false;

  Future<void> _setIntimate(bool allow) async {
    setState(() => _intimateBusy = true);
    await _run(() => ref.read(intimateRepositoryProvider).set(allow: allow));
    ref.invalidate(intimateStateProvider);
    if (mounted) setState(() => _intimateBusy = false);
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = ref.watch(sessionProvider).value;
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
        // The couple the settings are for, beside the title.
        LoveBand(
          love: pickLove(LoveSpot.settings, loveClock()),
          height: 124,
          child: AtchaPageTitle(title: l10n.settingsTitle),
        ),
        const SizedBox(height: AtchaSpace.lg),
        const ProfileScreen(compact: true),
        if (connected) ...[
          const SizedBox(height: AtchaSpace.sm),
          Text(
            start == null
                ? l10n.settingsConnectedWith(partner)
                : l10n.settingsTogetherDays(
                    partner,
                    daysTogether(start, today),
                  ),
            style: context.type.footnote.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        ],
        gap(),
        const ThemeChoice(),
        const SizedBox(height: AtchaSpace.md),
        // In a group like every other setting (it sat bare in 1.0.7 drafts).
        const AtchaListGroup(children: [LanguageTile()]),
        gap(),
        AtchaListGroup(
          title: l10n.settingsSectionQuestions,
          children: [
            AtchaListTile(
              leading: AtchaIcons.sparkle,
              title: context.l10n.settingsTopicsPreferences,
              onPressed: () => context.push(Routes.personalization),
            ),
            AtchaSwitchTile(
              leading: AtchaIcons.flirty,
              title: l10n.settingsFlirty,
              value: session.allowFlirty,
              onChanged: _flirtyBusy ? null : _setFlirty,
            ),
            if (ref.watch(intimateStateProvider).value case final st?)
              AtchaSwitchTile(
                key: const ValueKey('settings-intimate'),
                leading: AtchaIcons.heart,
                title: l10n.settingsIntimate,
                subtitle: st.mutual
                    ? l10n.settingsIntimateMutual
                    : st.mine
                    ? l10n.settingsIntimateWaiting
                    : l10n.settingsIntimateDetail,
                value: st.mine,
                onChanged: _intimateBusy ? null : _setIntimate,
              ),
          ],
        ),
        gap(),
        const NotificationPreferencesPanel(),
        gap(),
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
              // Şu an buradayız: on this phone only, both ways.
              AtchaSwitchTile(
                key: const ValueKey('settings-presence'),
                leading: AtchaIcons.visible,
                title: l10n.settingsPresenceTitle,
                subtitle: l10n.settingsPresenceBody,
                value: ref.watch(presenceSharingProvider),
                onChanged: (v) => unawaited(
                  ref.read(presenceSharingProvider.notifier).set(v),
                ),
              ),
            ],
          ),
        ],
        const LoveInterlude(LoveSpot.settingsEnd),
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
              trailing: _exporting ? const AtchaSpinner(size: 16) : null,
              onPressed: _busy ? null : _export,
            ),
            AtchaListTile(
              leading: AtchaIcons.chat,
              title: context.l10n.settingsSupport,
              onPressed: () => showAtchaBottomSheet<void>(
                context,
                title: context.l10n.settingsSupport,
                builder: (c) => Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      c.l10n.settingsSupportReveal,
                      style: c.type.body.copyWith(color: c.inkSecondary),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      c.l10n.settingsSupportControls,
                      style: c.type.body.copyWith(color: c.inkSecondary),
                    ),
                  ],
                ),
              ),
            ),
            AtchaListTile(
              leading: AtchaIcons.handHeart,
              title: l10n.settingsSafety,
              onPressed: () => context.push(Routes.safety),
            ),
          ],
        ),
        gap(),
        AtchaListGroup(
          title: l10n.settingsSectionLegal,
          children: [
            AtchaListTile(
              leading: AtchaIcons.privacy,
              title: l10n.legalPrivacy,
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
              onPressed: _openLicenses,
            ),
            AtchaListTile(
              leading: AtchaIcons.heart,
              title: context.l10n.settingsThanks,
              onPressed: () => showAtchaBottomSheet<void>(
                context,
                title: context.l10n.settingsThanks,
                builder: (c) => Text(
                  c.l10n.settingsThanksBody,
                  style: c.type.body.copyWith(color: c.ink),
                ),
              ),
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
        gap(),
        _VersionFooter(
          text: l10n.settingsVersion(appVersionName),
          // Seven taps open the hidden preview of "Bizim yılımız" (for
          // checking the card outside 20 December – 15 January).
          onSecret: couple == null
              ? null
              : () => context.push('${Routes.year}?preview=1'),
        ),
      ],
    );
  }
}

/// "Atcha HS 1.0.8": and, seven quick taps in, the year preview.
class _VersionFooter extends StatefulWidget {
  const _VersionFooter({required this.text, required this.onSecret});

  final String text;
  final VoidCallback? onSecret;

  @override
  State<_VersionFooter> createState() => _VersionFooterState();
}

class _VersionFooterState extends State<_VersionFooter> {
  var _taps = 0;
  DateTime? _last;

  void _tap() {
    final now = DateTime.now();
    _taps = _last != null && now.difference(_last!) < const Duration(seconds: 2)
        ? _taps + 1
        : 1;
    _last = now;
    if (_taps >= 7) {
      _taps = 0;
      widget.onSecret?.call();
    }
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    key: const ValueKey('settings-version'),
    behavior: HitTestBehavior.opaque,
    onTap: _tap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: AtchaSpace.lg),
      child: Text(
        widget.text,
        textAlign: TextAlign.center,
        style: context.type.caption.copyWith(
          color: context.colors.textTertiary,
        ),
      ),
    ),
  );
}
