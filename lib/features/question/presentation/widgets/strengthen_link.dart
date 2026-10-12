import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/supabase/failure.dart';
import '../../../../design/design.dart';
import '../../data/set_evidence_repository.dart';

/// "Bu etkinlik ilişkinizi güçlendirmeye nasıl yardım ediyor?" — one
/// compact box on the activity page only, above Dürt. The research stays
/// closed until tapped: a short explanation, how it helps, and the article.
/// Reveals nothing about the partner. Hidden when the set has no source.
class StrengthenLink extends ConsumerWidget {
  const StrengthenLink({super.key, required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final evidence = ref.watch(setEvidenceProvider(itemId)).value;
    if (evidence == null) return const SizedBox.shrink();
    final colors = context.colors;
    final label = context.l10n.strengthenTitle;
    return Padding(
      key: ValueKey('strengthen-$itemId'),
      padding: const EdgeInsets.symmetric(vertical: AtchaSpace.sm),
      child: AtchaPressable(
        semanticLabel: label,
        borderRadius: AtchaRadius.lgAll,
        pressScale: context.motion.pressScaleSubtle,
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
        builder: (c, state) => GlassSurface(
          padding: const EdgeInsets.symmetric(
            horizontal: AtchaSpace.md,
            vertical: AtchaSpace.md - 2,
          ),
          child: Row(
            children: [
              Icon(
                AtchaIcons.handHeart,
                size: AtchaIcons.scaled(c, 20),
                color: colors.rose,
              ),
              const SizedBox(width: AtchaSpace.sm + 2),
              Expanded(
                child: Text(
                  label,
                  style: c.type.subhead.copyWith(color: colors.textPrimary),
                ),
              ),
              const SizedBox(width: AtchaSpace.sm),
              Icon(
                AtchaIcons.chevron,
                size: AtchaIcons.scaled(c, 16),
                color: colors.textTertiary,
              ),
            ],
          ),
        ),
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
            final url = e.url;
            final citation = Text(
              e.citation,
              key: const ValueKey('strengthen-citation'),
              style: type.footnote.copyWith(
                color: colors.textTertiary,
                fontStyle: FontStyle.italic,
                decoration: url == null ? null : TextDecoration.underline,
                decorationColor: colors.textTertiary.withValues(alpha: 0.5),
              ),
            );
            // The explanation, how it helps, then the source as a quiet
            // italic line (it opens the article), and one way out.
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    conciseEvidence(e.pick(e.summary, lang)),
                    style: type.body.copyWith(color: colors.textPrimary),
                  ),
                  const SizedBox(height: AtchaSpace.md),
                  Text(conciseEvidence(e.pick(e.applies, lang)), style: body),
                  const SizedBox(height: AtchaSpace.lg),
                  if (url == null)
                    citation
                  else
                    AtchaPressable(
                      semanticLabel: e.citation,
                      onPressed: () => unawaited(_openArticle(context, url)),
                      builder: (context, _) => Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AtchaSpace.xs,
                        ),
                        child: citation,
                      ),
                    ),
                  const SizedBox(height: AtchaSpace.xl),
                  AtchaButton.primary(
                    key: const ValueKey('strengthen-done'),
                    label: l10n.strengthenDone,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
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
