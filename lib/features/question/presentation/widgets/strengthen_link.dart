import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/supabase/failure.dart';
import '../../../../design/design.dart';
import '../../data/set_evidence_repository.dart';

/// "Bu, ilişkinizi nasıl güçlendirir?" — directly under a question. Opens
/// the verified research behind this question set: what it says, how this
/// set uses it, its limits, and the article itself. Shows before answering
/// and reveals nothing about the partner. Hidden when the set has no source.
class StrengthenLink extends ConsumerWidget {
  const StrengthenLink({super.key, required this.itemId, this.onPaper = false});

  final String itemId;

  /// Drawn on a paper card (ink colors) rather than on the world.
  final bool onPaper;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final evidence = ref.watch(setEvidenceProvider(itemId)).value;
    if (evidence == null) return const SizedBox.shrink();
    final colors = context.colors;
    final ink = onPaper ? colors.onPaperSecondary : colors.textSecondary;
    final label = context.l10n.strengthenTitle;
    final lang = Localizations.localeOf(context).languageCode;
    final explanation = conciseEvidence(evidence.pick(evidence.applies, lang));
    return Padding(
      key: ValueKey('strengthen-$itemId'),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(explanation, style: context.type.footnote.copyWith(color: ink)),
          const SizedBox(height: 6),
          AtchaPressable(
            semanticLabel: label,
            onPressed: () => unawaited(
              showAtchaBottomSheet<void>(
                context,
                title: label,
                builder: (_) => UncontrolledProviderScope(
                  container: ProviderScope.containerOf(context),
                  child: StrengthenSheet(itemId: itemId),
                ),
              ),
            ),
            builder: (c, state) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                evidence.citation,
                style: c.type.caption.copyWith(
                  color: ink,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class StrengthenSheet extends ConsumerWidget {
  const StrengthenSheet({super.key, required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final lang = Localizations.localeOf(context).languageCode;
    final body = type.subhead.copyWith(color: colors.textSecondary);
    return ref
        .watch(setEvidenceProvider(itemId))
        .when(
          loading: () => const Padding(
            padding: EdgeInsets.all(AtchaSpace.xl),
            child: Center(child: AtchaSpinner()),
          ),
          error: (e, _) => Text(mapError(e).message(l10n), style: body),
          data: (e) {
            if (e == null) return Text(l10n.whyNoEvidence, style: body);
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(conciseEvidence(e.pick(e.applies, lang)), style: body),
                  const SizedBox(height: AtchaSpace.md),
                  Text(
                    e.citation,
                    style: type.footnote.copyWith(
                      color: colors.textTertiary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  if (e.url != null) ...[
                    const SizedBox(height: AtchaSpace.md),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: AtchaButton.secondary(
                        label: l10n.strengthenOpen,
                        onPressed: () =>
                            unawaited(_openArticle(context, e.url!)),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
  }
}

Future<void> _openArticle(BuildContext context, String url) async {
  try {
    if (await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication)) {
      return;
    }
  } on Object {
    // Missing browser or platform refusal uses the same calm error.
  }
  if (context.mounted) {
    Toast.show(context, context.l10n.failureUnknown, kind: ToastKind.error);
  }
}

/// Two natural sentences at most; attribution remains separate.
String conciseEvidence(String text) =>
    text.trim().split(RegExp(r'(?<=[.!?])\s+')).take(2).join(' ');
