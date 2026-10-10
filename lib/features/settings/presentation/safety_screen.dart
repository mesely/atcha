import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/design.dart';
import '../../premium/data/entitlement_repository.dart';
import '../../session/domain/session_snapshot.dart';
import '../../session/presentation/session_controller.dart';
import '../data/export_sharer.dart';
import '../data/settings_repository.dart';

/// Ayarlar > Destek ve güvenlik (report 2 §Etik, report 4 §KVKK): what Atcha
/// is not, and where to turn when someone does not feel safe. Nothing here
/// is tracked or shown to the partner, and "Hızlı çık" leaves at once.
class SafetyScreen extends ConsumerWidget {
  const SafetyScreen({super.key});

  static final Uri call112 = Uri(scheme: 'tel', path: '112');
  static final Uri call183 = Uri(scheme: 'tel', path: '183');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final body = type.subhead.copyWith(color: colors.textSecondary);

    Widget callTrailing() => Text(
      l10n.safetyCall,
      style: type.subhead.copyWith(color: colors.textPrimary),
    );

    return AtchaPage(
      actions: [
        AtchaButton.tertiary(
          label: l10n.safetyQuickExit,
          compact: true,
          onPressed: () => context.go(Routes.today),
        ),
      ],
      children: [
        AtchaPageTitle(title: l10n.settingsSafety, lead: l10n.safetyLead),
        const SizedBox(height: AtchaSpace.xl),
        AtchaListTile(
          leading: AtchaIcons.privacy,
          title: l10n.reportTitle,
          subtitle: l10n.reportLead,
          onPressed: () => context.push(Routes.report()),
        ),
        const SizedBox(height: AtchaSpace.lg),
        Text(
          l10n.safetyHelpTitle,
          style: type.headline.copyWith(color: colors.textPrimary),
        ),
        const SizedBox(height: AtchaSpace.xs),
        Text(l10n.safetyHelpBody, style: body),
        const SizedBox(height: AtchaSpace.lg),
        AtchaListGroup(
          children: [
            AtchaListTile(
              title: l10n.safety112,
              subtitle: l10n.safety112Detail,
              trailing: callTrailing(),
              onPressed: () => unawaited(launchUrl(call112)),
            ),
            AtchaListTile(
              title: l10n.safetyAlo183,
              subtitle: l10n.safetyAlo183Detail,
              trailing: callTrailing(),
              onPressed: () => unawaited(launchUrl(call183)),
            ),
            AtchaListTile(
              title: l10n.safetyKades,
              subtitle: l10n.safetyKadesDetail,
              showChevron: false,
            ),
          ],
        ),
        const SizedBox(height: AtchaSpace.xl),
        Text(l10n.safetyProfessional, style: body),
        if (ref.watch(sessionProvider).value?.isConnected == true) ...[
          const SizedBox(height: AtchaSpace.xl),
          AtchaListTile(
            leading: AtchaIcons.unlink,
            title: l10n.settingsUnlinkPartner,
            onPressed: () =>
                _unlink(context, ref, ref.read(sessionProvider).value!),
          ),
        ],
      ],
    );
  }

  Future<void> _unlink(
    BuildContext context,
    WidgetRef ref,
    SessionSnapshot s,
  ) async {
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
                unawaited(_export(context, ref));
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
    if (proceed != true || !context.mounted) return;
    final confirmed = await showAtchaConfirm(
      context,
      title: l10n.settingsUnlinkConfirmTitle,
      message: l10n.settingsUnlinkConfirmBody,
      confirmLabel: l10n.settingsUnlink,
      destructive: true,
      typedConfirmation: l10n.settingsUnlinkWord,
    );
    if (!confirmed || !context.mounted) return;
    var ok = false;
    try {
      await ref.read(settingsRepositoryProvider).leaveCouple();
      ok = true;
    } on Object catch (e) {
      if (context.mounted) {
        Toast.show(context, mapError(e).message(context.l10n));
      }
    }
    if (ok) {
      await ref.read(sessionProvider.notifier).refresh();
      ref.invalidate(entitlementProvider);
    }
    if (!context.mounted) return;
    if (ok) {
      Toast.show(context, l10n.settingsUnlinked);
      GoRouter.maybeOf(context)?.go(Routes.today);
    }
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    try {
      final data = await ref.read(settingsRepositoryProvider).exportData();
      await ref.read(exportSharerProvider).shareJson('atcha-export.json', data);
    } on Object catch (e) {
      if (context.mounted) {
        Toast.show(context, mapError(e).message(context.l10n));
      }
    }
  }
}
