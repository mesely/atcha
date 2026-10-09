import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/router.dart';
import '../../../design/design.dart';

/// Ayarlar > Destek ve güvenlik (report 2 §Etik, report 4 §KVKK): what Atcha
/// is not, and where to turn when someone does not feel safe. Nothing here
/// is tracked or shown to the partner, and "Hızlı çık" leaves at once.
class SafetyScreen extends StatelessWidget {
  const SafetyScreen({super.key});

  static final Uri call112 = Uri(scheme: 'tel', path: '112');
  static final Uri call183 = Uri(scheme: 'tel', path: '183');

  @override
  Widget build(BuildContext context) {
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
      ],
    );
  }
}
