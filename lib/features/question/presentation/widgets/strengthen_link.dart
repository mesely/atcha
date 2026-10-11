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
    Widget section(String title, Widget child) => Padding(
      padding: const EdgeInsets.only(bottom: AtchaSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Eyebrow(title, color: colors.textTertiary),
          const SizedBox(height: AtchaSpace.xs),
          child,
        ],
      ),
    );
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
                  section(
                    l10n.strengthenBrief,
                    Text(conciseEvidence(e.pick(e.summary, lang)), style: body),
                  ),
                  section(
                    l10n.strengthenHelps,
                    Text(conciseEvidence(e.pick(e.applies, lang)), style: body),
                  ),
                  section(
                    l10n.strengthenSource,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.citation,
                          style: type.footnote.copyWith(
                            color: colors.textTertiary,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        if (e.url != null) ...[
                          const SizedBox(height: AtchaSpace.md),
                          AtchaButton.secondary(
                            label: l10n.strengthenOpen,
                            onPressed: () =>
                                unawaited(_openArticle(context, e.url!)),
                          ),
                        ],
                      ],
                    ),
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
