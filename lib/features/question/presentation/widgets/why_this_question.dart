import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/analytics/analytics.dart';
import '../../../../core/supabase/failure.dart';
import '../../../../design/design.dart';
import '../../../discuss/presentation/discussion_providers.dart';
import '../../data/question_trust_repository.dart';

/// The small ⓘ on a revealed question: why it is here, what research it
/// leans on and what that research does not show (report 2, "Bu soru neden
/// burada?"). It never claims an expert review that did not happen.
class WhyThisQuestionButton extends ConsumerWidget {
  const WhyThisQuestionButton({super.key, required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AtchaIconButton(
      icon: AtchaIcons.info,
      semanticLabel: l10n.whyTitle,
      size: 40,
      onPressed: () {
        unawaited(
          ref
              .read(analyticsProvider)
              .track(AnalyticsEvent.whyThisQuestionOpened),
        );
        unawaited(
          showAtchaBottomSheet<void>(
            context,
            title: l10n.whyTitle,
            builder: (_) => WhyThisQuestionSheet(itemId: itemId),
          ),
        );
      },
    );
  }
}

class WhyThisQuestionSheet extends ConsumerWidget {
  const WhyThisQuestionSheet({super.key, required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final lang = Localizations.localeOf(context).languageCode;
    final ctx = ref.watch(questionContextProvider(itemId));
    final body = type.subhead.copyWith(color: colors.textSecondary);

    return ctx.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(AtchaSpace.xl),
        child: Center(child: AtchaSpinner()),
      ),
      error: (e, _) => Text(mapError(e).message(l10n), style: body),
      data: (c) {
        final construct = c?.construct ?? 'curiosity';
        final evidence = c?.evidence ?? const <EvidenceSource>[];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.whyConstructTitle(construct),
              style: type.headline.copyWith(color: colors.textPrimary),
            ),
            const SizedBox(height: AtchaSpace.xs),
            Text(l10n.whyConstructBody(construct), style: body),
            const SizedBox(height: AtchaSpace.lg),
            if (evidence.isEmpty)
              Text(l10n.whyNoEvidence, style: body)
            else ...[
              Eyebrow(l10n.whyEvidence),
              const SizedBox(height: AtchaSpace.sm),
              for (final e in evidence) ...[
                Text(
                  e.citation,
                  style: type.footnote.copyWith(color: colors.textPrimary),
                ),
                const SizedBox(height: AtchaSpace.xs),
                Text(
                  '${l10n.whyShows}: ${e.shows.resolve(lang)}',
                  style: type.footnote.copyWith(color: colors.textSecondary),
                ),
                Text(
                  '${l10n.whyLimits}: ${e.limits.resolve(lang)}',
                  style: type.footnote.copyWith(color: colors.textSecondary),
                ),
                const SizedBox(height: AtchaSpace.md),
              ],
            ],
            const SizedBox(height: AtchaSpace.sm),
            Text(l10n.whyNotClinical, style: body),
            const SizedBox(height: AtchaSpace.xs),
            Text(
              c?.reviewedBy == null
                  ? l10n.whyTeam
                  : l10n.whyReviewed(c!.reviewedBy!),
              style: type.footnote.copyWith(color: colors.textTertiary),
            ),
            const SizedBox(height: AtchaSpace.lg),
          ],
        );
      },
    );
  }
}

/// Under a reveal: one line that turns the answers into a conversation,
/// chosen by the question's follow-up kind, and four one-tap text
/// replies that go into the item's conversation as messages.
class RevealBridge extends ConsumerStatefulWidget {
  const RevealBridge({
    super.key,
    required this.itemId,
    required this.activityId,
  });

  final String itemId;
  final String activityId;

  @override
  ConsumerState<RevealBridge> createState() => _RevealBridgeState();
}

class _RevealBridgeState extends ConsumerState<RevealBridge> {
  String? _sent;

  void _send(String text) {
    setState(() => _sent = text);
    unawaited(
      ref.read(discussionProvider(widget.activityId).notifier).send(text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final followup = ref
        .watch(questionContextProvider(widget.itemId))
        .value
        ?.followupType;
    final bridge = followup == null ? '' : l10n.revealBridge(followup);
    final micro = [
      l10n.microUnderstood,
      l10n.microDidntKnow,
      l10n.microCurious,
      l10n.microFeelsGood,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (bridge.isNotEmpty) ...[
          Text(bridge, style: type.subhead.copyWith(color: colors.textPrimary)),
          const SizedBox(height: AtchaSpace.sm),
        ],
        Wrap(
          spacing: AtchaSpace.sm,
          runSpacing: AtchaSpace.sm,
          children: [
            for (final m in micro)
              AtchaChip(
                label: m,
                selected: _sent == m,
                onPressed: _sent != null ? null : () => _send(m),
              ),
          ],
        ),
        if (_sent != null) ...[
          const SizedBox(height: AtchaSpace.xs),
          Text(
            l10n.microSent,
            style: type.footnote.copyWith(color: colors.textTertiary),
          ),
        ],
      ],
    );
  }
}
