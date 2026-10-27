import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/design.dart';
import '../../premium/data/entitlement_repository.dart';
import '../../session/domain/session_snapshot.dart';
import '../../session/presentation/session_controller.dart';
import '../data/export_sharer.dart';
import '../data/settings_repository.dart';

/// Ayarlar > Destek ve güvenlik: what Atcha is not, the way to report
/// something, and leaving the connection. 1.1 carries no helpline lists, no
/// KADES and no quick exit (product decision): nothing here is tracked or
/// shown to the partner.
class SafetyScreen extends ConsumerWidget {
  const SafetyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final at = context.at;

    return AtPage(
      title: l10n.settingsSafety,
      children: [
        Text(l10n.safetyLead, style: AtType.small.copyWith(color: at.ivory2)),
        const SizedBox(height: 22),
        AtRow(
          hue: AtHue.rose,
          icon: AtIcons.flag,
          title: l10n.reportTitle,
          sub: l10n.reportLead,
          onPressed: () => context.push(Routes.report()),
        ),
        const SizedBox(height: 26),
        AtPaper(
          padding: const EdgeInsets.fromLTRB(22, 20, 18, 20),
          tapes: const [AtTapeSpec(AtHue.sage, left: 26, tilt: -3)],
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.safetyProfessional,
                  style: AtType.lead.copyWith(
                    fontSize: 18,
                    height: 24 / 18,
                    color: at.ink,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const AtObject('mend', AtHue.sage, size: 48),
            ],
          ),
        ),
        if (ref.watch(sessionProvider).value?.isConnected == true) ...[
          const SizedBox(height: 26),
          AtRow(
            hue: AtHue.nar,
            icon: AtIcons.link,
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
              style: AtType.small.copyWith(color: sheet.at.ivory2),
            ),
            const SizedBox(height: AtchaSpace.xl),
            AtButton(
              label: l10n.settingsUnlinkExportFirst,
              kind: AtButtonKind.ghost,
              icon: AtIcons.share,
              onPressed: () {
                Navigator.of(sheet).pop(false);
                unawaited(_export(context, ref));
              },
            ),
            const SizedBox(height: 14),
            AtButton(
              label: l10n.settingsUnlink,
              kind: AtButtonKind.hue,
              hue: AtHue.nar,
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
