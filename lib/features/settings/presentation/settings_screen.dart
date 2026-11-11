import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/legal_links.dart';
import '../../../app/router.dart';
import '../../../app/theme_choice.dart';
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
import '../../session/presentation/avatar_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../../together/data/presence.dart';
import '../data/export_sharer.dart';
import '../data/intimate_repository.dart';
import '../data/settings_repository.dart';
import '../domain/notification_prefs.dart';
import 'settings_providers.dart';
import 'widgets/settings_parts.dart';
import 'widgets/toggle_row.dart';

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

  /// The row's value for the reminders: what the phone will do tonight.
  String _reminderValue(NotificationPrefs? p) {
    final l10n = context.l10n;
    if (p == null) return '';
    if (!p.enabled) return l10n.settingsStateOff;
    if (!(p.dailyQuestion && p.gentleReminder)) return l10n.settingsStateOn;
    if (p.reminderAuto) return l10n.settingsReminderAuto;
    final h = p.reminderHour;
    final part = h < 12
        ? l10n.settingsDayMorning
        : h < 18
        ? l10n.settingsDayAfternoon
        : l10n.settingsDayEvening;
    return l10n.settingsReminderValue(
      part,
      l10n.settingsNotifReminderAt(h.toString().padLeft(2, '0')),
    );
  }

  /// "Buradayken göster": a sheet with the switch and what it does.
  Future<void> _presenceSheet() {
    final l10n = context.l10n;
    return showAtchaBottomSheet<void>(
      context,
      title: l10n.settingsPresenceTitle,
      builder: (sheet) => UncontrolledProviderScope(
        container: ProviderScope.containerOf(context),
        child: Consumer(
          builder: (context, ref, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.settingsPresenceBody,
                style: AtType.body.copyWith(color: sheet.at.ink2),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.settingsPresenceTitle,
                      style: AtType.rowTitle.copyWith(color: sheet.at.ink),
                    ),
                  ),
                  AtSwitch(
                    key: const ValueKey('settings-presence-switch'),
                    value: ref.watch(presenceSharingProvider),
                    semanticLabel: l10n.settingsPresenceTitle,
                    onChanged: (v) => unawaited(
                      ref.read(presenceSharingProvider.notifier).set(v),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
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
      return AtPage(
        title: l10n.settingsTitle,
        children: [
          const SizedBox(height: 6),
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
    final prefs = ref.watch(notificationPrefsProvider).value;
    final presence = ref.watch(presenceSharingProvider);
    final startText = start == null
        ? l10n.settingsStartDateEmpty
        : DateFormat.yMMMd(locale).format(start);
    final mine = ref.watch(myAvatarImageProvider);
    final theirs = connected ? ref.watch(partnerAvatarImageProvider) : null;

    return AtPage(
      title: l10n.settingsTitle,
      notice: _notice,
      children: [
        const SizedBox(height: 6),
        // The two of you on a taped paper; it opens your profile.
        _ProfilePaper(
          yourName: session.me.firstName,
          partnerName: connected ? partner : null,
          line: !connected
              ? l10n.settingsHeaderEdit
              : start == null
              ? l10n.settingsConnectedWith(partner)
              : l10n.usDaysTogetherSemantics(daysTogether(start, today)),
          mine: mine,
          theirs: theirs,
          onPressed: () => context.push(Routes.profile),
        ),
        SettingsGroup(
          title: l10n.settingsGroupForYou,
          top: 24,
          children: [
            SettingsRow(
              key: const ValueKey('settings-notifications'),
              title: l10n.settingsSectionNotifications,
              icon: AtIcons.bell,
              hue: AtHue.saffron,
              value: _reminderValue(prefs),
              onPressed: () => context.push(Routes.notificationSettings),
            ),
            if (couple != null)
              SettingsRow(
                key: const ValueKey('settings-presence'),
                title: l10n.settingsPresenceTitle,
                icon: AtIcons.eye,
                hue: AtHue.sage,
                value: presence ? l10n.settingsStateOn : l10n.settingsStateOff,
                onPressed: _presenceSheet,
              ),
            SettingsRow(
              key: const ValueKey('settings-topics'),
              title: l10n.settingsTopicsPreferences,
              icon: AtIcons.bulb,
              hue: AtHue.lav,
              onPressed: () => context.push(Routes.personalization),
            ),
          ],
        ),
        SettingsGroup(
          title: l10n.settingsGroupData,
          children: [
            SettingsRow(
              key: const ValueKey('settings-export'),
              title: l10n.settingsExport,
              icon: AtIcons.share,
              hue: AtHue.kraft,
              trailing: _exporting
                  ? const AtchaSpinner(size: 16)
                  : AtIcon(AtIcons.chevR, size: 18, color: context.at.ivory3),
              onPressed: _busy ? null : _export,
            ),
            SettingsRow(
              key: const ValueKey('settings-delete'),
              title: l10n.settingsDeleteAccount,
              icon: AtIcons.trash,
              hue: AtHue.nar,
              onPressed: _busy ? null : _deleteAccount,
            ),
          ],
        ),
        SettingsGroup(
          title: l10n.settingsGroupHelp,
          children: [
            SettingsRow(
              key: const ValueKey('settings-support'),
              title: l10n.settingsHelpRow,
              icon: AtIcons.talk,
              hue: AtHue.rose,
              onPressed: () => showAtchaBottomSheet<void>(
                context,
                title: l10n.settingsHelpRow,
                builder: (c) => Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      c.l10n.settingsSupportReveal,
                      style: AtType.body.copyWith(color: c.at.ink2),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      c.l10n.settingsSupportControls,
                      style: AtType.body.copyWith(color: c.at.ink2),
                    ),
                  ],
                ),
              ),
            ),
            SettingsRow(
              key: const ValueKey('settings-safety'),
              title: l10n.settingsSafetyRow,
              icon: AtIcons.hand,
              hue: AtHue.coral,
              onPressed: () => context.push(Routes.safety),
            ),
          ],
        ),
        // What the board's frame does not show follows, in the same style.
        SettingsGroup(
          title: l10n.settingsGroupPrefs,
          children: [
            const ThemeChoice(),
            const SizedBox(height: 4),
            ToggleRow(
              key: const ValueKey('settings-scene-figures'),
              title: l10n.settingsSceneFigures,
              sub: l10n.settingsSceneFiguresDetail,
              icon: AtIcons.smile,
              hue: AtHue.rose,
              value: ref.watch(sceneFiguresProvider),
              onChanged: (v) => ref.read(sceneFiguresProvider.notifier).set(v),
            ),
            ToggleRow(
              key: const ValueKey('settings-flirty'),
              title: l10n.settingsFlirty,
              sub: l10n.settingsFlirtyExplain,
              icon: AtIcons.heart,
              hue: AtHue.nar,
              value: session.allowFlirty,
              onChanged: _flirtyBusy ? null : _setFlirty,
            ),
            if (ref.watch(intimateStateProvider).value case final st?)
              ToggleRow(
                key: const ValueKey('settings-intimate'),
                title: l10n.settingsIntimate,
                sub: st.mutual
                    ? l10n.settingsIntimateMutual
                    : st.mine
                    ? l10n.settingsIntimateWaiting
                    : l10n.settingsIntimateDetail,
                icon: AtIcons.moon,
                hue: AtHue.lav,
                value: st.mine,
                onChanged: _intimateBusy ? null : _setIntimate,
              ),
          ],
        ),
        if (couple != null)
          SettingsGroup(
            title: l10n.settingsSectionRelationship,
            children: [
              SettingsRow(
                key: const ValueKey('settings-start'),
                title: l10n.settingsStartDate,
                icon: AtIcons.calendar,
                hue: AtHue.cini,
                value: startText,
                onPressed: _busy ? null : () => _editStart(couple),
              ),
              ToggleRow(
                key: const ValueKey('settings-long-distance'),
                title: l10n.settingsLongDistance,
                sub: l10n.settingsLongDistanceDetail,
                icon: AtIcons.map,
                hue: AtHue.sage,
                value: couple.longDistance,
                onChanged: _busy ? null : (v) => _setLongDistance(couple, v),
              ),
            ],
          ),
        Padding(
          padding: const EdgeInsets.only(top: 20),
          child: SettingsRow(
            key: const ValueKey('settings-premium'),
            title: l10n.settingsPremium,
            icon: AtIcons.star,
            hue: AtHue.saffron,
            sub: premium
                ? l10n.settingsPremiumActiveDetail
                : l10n.settingsPremiumTeaser,
            value: premium ? l10n.settingsPremiumOn : null,
            onPressed: () => context.push(Routes.premium(source: 'settings')),
          ),
        ),
        SettingsGroup(
          title: l10n.settingsSectionLegal,
          children: [
            SettingsRow(
              title: l10n.legalPrivacy,
              icon: AtIcons.key,
              hue: AtHue.cini,
              trailing: AtIcon(
                AtIcons.link,
                size: 18,
                color: context.at.ivory3,
              ),
              onPressed: LegalPage.privacy.open,
            ),
            SettingsRow(
              title: l10n.legalTerms,
              icon: AtIcons.book,
              hue: AtHue.kraft,
              trailing: AtIcon(
                AtIcons.link,
                size: 18,
                color: context.at.ivory3,
              ),
              onPressed: LegalPage.terms.open,
            ),
            SettingsRow(
              title: l10n.settingsLicenses,
              icon: AtIcons.info,
              hue: AtHue.lav,
              onPressed: _openLicenses,
            ),
            SettingsRow(
              title: l10n.settingsThanks,
              icon: AtIcons.heart,
              hue: AtHue.rose,
              onPressed: () => showAtchaBottomSheet<void>(
                context,
                title: l10n.settingsThanks,
                builder: (c) => Text(
                  c.l10n.settingsThanksBody,
                  style: AtType.body.copyWith(color: c.at.ink),
                ),
              ),
            ),
          ],
        ),
        SettingsGroup(
          title: l10n.settingsSectionAccount,
          children: [
            SettingsRow(
              key: const ValueKey('settings-sign-out'),
              title: l10n.settingsSignOut,
              icon: AtIcons.user,
              hue: AtHue.coral,
              onPressed: _busy ? null : _signOut,
            ),
          ],
        ),
        const SizedBox(height: 8),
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

/// The couple on the taped paper at the top of Ayarlar: the two round
/// photos, the names in the serif and the day count. It opens the profile.
class _ProfilePaper extends StatelessWidget {
  const _ProfilePaper({
    required this.yourName,
    required this.partnerName,
    required this.line,
    required this.mine,
    required this.theirs,
    required this.onPressed,
  });

  final String yourName;

  /// Null while solo: the partner's place stays out.
  final String? partnerName;
  final String line;
  final ImageProvider? mine;
  final ImageProvider? theirs;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final partner = partnerName;
    final title = AtType.h3.copyWith(
      fontSize: 21,
      height: 25 / 21,
      color: at.ink,
    );
    return AtPaper(
      key: const ValueKey('settings-profile'),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      tapes: const [AtTapeSpec(AtHue.lav, right: 30, tilt: 3)],
      onPressed: onPressed,
      semanticLabel: partner == null
          ? '$yourName. $line'
          : '${l10n.usCoupleNames(yourName, partner)}. $line',
      child: Row(
        children: [
          if (partner == null)
            _Disc(image: mine ?? const AssetImage(_hilo))
          else
            AtAvPair(
              size: 48,
              onPaper: true,
              first: mine ?? const AssetImage(_hilo),
              second: theirs ?? const AssetImage(_selo),
            ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                partner == null
                    ? Text(yourName, style: title)
                    : Text.rich(
                        atRich(l10n.bizCoupleNames(yourName, partner), title),
                      ),
                const SizedBox(height: 2),
                Text(line, style: AtType.cap.copyWith(color: at.ink2)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

const _hilo = 'assets/atcha/cast/avatar_hilo.webp';
const _selo = 'assets/atcha/cast/avatar_selo.webp';

class _Disc extends StatelessWidget {
  const _Disc({required this.image});

  final ImageProvider image;

  @override
  Widget build(BuildContext context) => Container(
    width: 48,
    height: 48,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: context.at.felt,
      border: Border.all(color: context.at.paper, width: 2),
      image: DecorationImage(image: image, fit: BoxFit.cover),
    ),
  );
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
