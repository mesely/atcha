import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/analytics/analytics.dart';
import '../../../../core/supabase/failure.dart';
import '../../../../design/design.dart';
import '../../../discuss/presentation/discussion_providers.dart';
import '../../data/question_trust_repository.dart';
import 'answer_frame.dart';

/// The small ⓘ on a revealed question: why it is here, what research it
/// leans on and what that research does not show (report 2, "Bu soru neden
/// burada?"). It never claims an expert review that did not happen.
class WhyThisQuestionButton extends ConsumerWidget {
  const WhyThisQuestionButton({super.key, required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AnswerBarButton(
      AtIcons.info,
      semanticLabel: l10n.whyTitle,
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
    final at = context.at;
    final ctx = ref.watch(questionContextProvider(itemId));
    final body = AtType.small.copyWith(color: at.ivory2);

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
            Text(l10n.whyConstructBody(construct), style: body),
            const SizedBox(height: AtchaSpace.md),
            if (evidence.isEmpty) Text(l10n.whyNoEvidence, style: body),
            for (final e in evidence.take(1))
              Text(e.citation, style: AtType.cap.copyWith(color: at.ivory3)),
            const SizedBox(height: AtchaSpace.lg),
          ],
        );
      },
    );
  }
}

/// Under a reveal: a few one-tap starters that turn the answers into a
/// conversation ("Neden bunu seçtin?"), as chips; each goes into the item's
/// conversation as a message.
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
    final at = context.at;
    // Two starters, no line telling you what to ask: the chips say it.
    final starters = [l10n.revealStarterWhy, l10n.microDidntKnow];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Each chip answers a 48 pt touch around its 30 pt pill: the rows
        // are drawn as close as the chips are side by side (8 pt of air).
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: -10,
          children: [
            for (final m in starters)
              AtChip(
                m,
                on: _sent == m,
                onPressed: _sent != null ? null : () => _send(m),
              ),
          ],
        ),
        if (_sent != null) ...[
          const SizedBox(height: 6),
          Text(
            l10n.microSent,
            textAlign: TextAlign.center,
            style: AtType.cap.copyWith(color: at.ivory3),
          ),
        ],
      ],
    );
  }
}
