import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/legal_links.dart';
import '../../core/supabase/supabase_providers.dart';
import '../../design/design.dart';

const legalVersion = '2026-10-09';

/// Asked once per legal version; a decline leaves onboarding unfinished.
/// The server stamps the acceptance and independently checks onboarding.
Future<bool> ensureLegalAcceptance(BuildContext context, WidgetRef ref) async {
  final client = ref.read(supabaseClientProvider);
  final user = client.auth.currentUser?.id;
  if (user == null) return false;
  final saved = await client
      .from('legal_acceptances')
      .select('adult_confirmed,terms_version,privacy_version')
      .eq('user_id', user)
      .maybeSingle();
  if (saved?['adult_confirmed'] == true &&
      saved?['terms_version'] == legalVersion &&
      saved?['privacy_version'] == legalVersion) {
    return true;
  }
  if (!context.mounted) return false;
  final accepted = await showAtchaBottomSheet<bool>(
    context,
    title: context.l10n.legalAcceptanceTitle,
    builder: (sheet) => const LegalAcceptanceSheet(),
  );
  if (accepted != true) return false;
  await client.rpc(
    'accept_legal',
    params: {
      'p_adult': true,
      'p_terms_version': legalVersion,
      'p_privacy_version': legalVersion,
    },
  );
  return true;
}

class LegalAcceptanceSheet extends StatefulWidget {
  const LegalAcceptanceSheet({super.key});
  @override
  State<LegalAcceptanceSheet> createState() => LegalAcceptanceSheetState();
}

class LegalAcceptanceSheetState extends State<LegalAcceptanceSheet> {
  bool adult = false, terms = false;
  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CheckboxListTile(
            title: Text(context.l10n.legalAcceptanceAdult),
            value: adult,
            onChanged: (v) => setState(() => adult = v == true),
          ),
          CheckboxListTile(
            title: Text(context.l10n.legalAcceptanceTerms),
            value: terms,
            onChanged: (v) => setState(() => terms = v == true),
          ),
          const LegalLinks(),
          const SizedBox(height: AtchaSpace.md),
          Text(
            context.l10n.legalAcceptancePrivacy,
            style: context.type.footnote,
          ),
          const SizedBox(height: AtchaSpace.lg),
          AtchaButton.primary(
            label: context.l10n.legalAcceptanceContinue,
            onPressed: adult && terms
                ? () => Navigator.of(context).pop(true)
                : null,
          ),
        ],
      ),
    ),
  );
}
