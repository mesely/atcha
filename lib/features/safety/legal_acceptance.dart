import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/supabase/failure.dart';
import '../../core/supabase/supabase_providers.dart';
import '../../design/design.dart';
import '../onboarding/presentation/widgets/flow_layout.dart';
import 'legal_links_row.dart';

const legalVersion = '2026-10-09';

/// The server record of the adult/terms/privacy acceptance.
abstract interface class LegalAcceptanceRepository {
  /// Whether the signed-in user accepted the current [version] of both texts.
  Future<bool> hasAccepted(String version);

  /// Stamps the acceptance on the server (`accept_legal`).
  Future<void> accept(String version);
}

class SupabaseLegalAcceptanceRepository implements LegalAcceptanceRepository {
  SupabaseLegalAcceptanceRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<bool> hasAccepted(String version) async {
    final user = _client.auth.currentUser?.id;
    if (user == null) {
      throw const AuthFailure(AuthFailureKind.sessionExpired);
    }
    try {
      final saved = await _client
          .from('legal_acceptances')
          .select('adult_confirmed,terms_version,privacy_version')
          .eq('user_id', user)
          .maybeSingle();
      return saved?['adult_confirmed'] == true &&
          saved?['terms_version'] == version &&
          saved?['privacy_version'] == version;
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<void> accept(String version) async {
    try {
      await _client.rpc(
        'accept_legal',
        params: {
          'p_adult': true,
          'p_terms_version': version,
          'p_privacy_version': version,
        },
      );
    } catch (e) {
      throw mapError(e);
    }
  }
}

final legalAcceptanceRepositoryProvider = Provider<LegalAcceptanceRepository>(
  (ref) => SupabaseLegalAcceptanceRepository(ref.watch(supabaseClientProvider)),
);

/// Asked once per legal version; a decline leaves onboarding unfinished.
/// The server stamps the acceptance and independently checks onboarding.
Future<bool> ensureLegalAcceptance(BuildContext context, WidgetRef ref) async {
  final legal = ref.read(legalAcceptanceRepositoryProvider);
  if (await legal.hasAccepted(legalVersion)) return true;
  if (!context.mounted) return false;
  final accepted = await showAtchaBottomSheet<bool>(
    context,
    title: context.l10n.legalAcceptanceTitle,
    builder: (sheet) => const LegalAcceptanceSheet(),
  );
  if (accepted != true) return false;
  await legal.accept(legalVersion);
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
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    return Material(
      type: MaterialType.transparency,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _CheckRow(
              label: l10n.legalAcceptanceAdult,
              value: adult,
              onChanged: (v) => setState(() => adult = v),
            ),
            _CheckRow(
              label: l10n.legalAcceptanceTerms,
              value: terms,
              onChanged: (v) => setState(() => terms = v),
            ),
            const AtLegalLinks(),
            const SizedBox(height: 4),
            Text(
              l10n.legalAcceptancePrivacy,
              textAlign: TextAlign.center,
              style: AtType.cap.copyWith(color: at.ivory3),
            ),
            const SizedBox(height: 20),
            FlowButton(
              kind: AtButtonKind.canvas,
              label: l10n.legalAcceptanceContinue,
              onPressed: adult && terms
                  ? () => Navigator.of(context).pop(true)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// A line to agree with: the board's rounded tick box and the sentence, the
/// whole row one 48 pt target.
class _CheckRow extends StatelessWidget {
  const _CheckRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final motion = context.motion;
    final fill = at.hue(AtHue.saffron).ink;
    return AtchaPressable(
      onPressed: () => onChanged(!value),
      semanticLabel: label,
      toggled: value,
      excludeChildSemantics: true,
      selectionHaptic: true,
      scaleOnPress: false,
      minSize: const Size(48, 56),
      builder: (context, state) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            AnimatedContainer(
              duration: motion.fast,
              curve: motion.curve,
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: value ? fill : Colors.transparent,
                borderRadius: BorderRadius.circular(9),
                border: value
                    ? null
                    : Border.all(
                        color: at.ivory.withValues(alpha: .5),
                        width: 1.6,
                      ),
              ),
              alignment: Alignment.center,
              child: value
                  ? const AtIcon(
                      AtIcons.check,
                      size: 18,
                      color: Color(0xFF2B0B17),
                    )
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label, style: AtType.body.copyWith(color: at.ivory)),
            ),
          ],
        ),
      ),
    );
  }
}
