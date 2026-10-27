import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/analytics/analytics.dart';
import '../../../../core/supabase/failure.dart';
import '../../../../core/time/clock.dart';
import '../../../../design/design.dart';
import '../../../session/presentation/session_controller.dart';
import '../../../together/data/together_repository.dart';
import '../../../together/domain/talk_clock.dart';
import '../../../together/domain/together.dart';
import '../../../together/presentation/talk_labels.dart';
import '../../../together/presentation/talk_topic_sheet.dart';
import 'konus_row.dart';

/// What you saved to talk about, at the top of Konuş: one paper card each
/// (at most three), with its day in plain words, what it is about and one
/// quiet "Konuştuk". Nothing here ever goes red or counts overdue; a card
/// simply waits until one of you closes it. Nothing at all when empty.
class TalkTopicsSection extends ConsumerWidget {
  const TalkTopicsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tonight =
        ref.watch(konusPinsProvider).value?.tonight ?? const <TalkTopic>[];
    final open = [
      for (final t in tonight)
        if (t.open) t,
    ];
    if (open.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AtchaSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, t) in open.indexed) ...[
            if (i > 0) const SizedBox(height: AtchaSpace.md),
            TalkTopicCard(key: ValueKey('talk-card-${t.id}'), topic: t),
          ],
        ],
      ),
    );
  }
}

/// One saved conversation: when (or what kind of keeping), what about, who
/// saved it, and "Konuştuk".
class TalkTopicCard extends ConsumerStatefulWidget {
  const TalkTopicCard({super.key, required this.topic});

  final TalkTopic topic;

  @override
  ConsumerState<TalkTopicCard> createState() => _TalkTopicCardState();
}

class _TalkTopicCardState extends ConsumerState<TalkTopicCard> {
  bool _busy = false;

  Future<void> _finish({required bool done}) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(togetherRepositoryProvider)
          .finishTalkTopic(widget.topic.id, done: done);
      if (done) {
        unawaited(
          ref.read(analyticsProvider).track(AnalyticsEvent.talkTopicDone),
        );
      }
      if (!mounted) return;
      refreshTalkTopics(ref, activityId: widget.topic.activityId);
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      Toast.show(
        context,
        mapError(e).message(context.l10n),
        kind: ToastKind.error,
      );
    }
  }

  Future<void> _more() async {
    final l10n = context.l10n;
    final remove = await showAtchaBottomSheet<bool>(
      context,
      builder: (sheet) => AtchaListTile(
        title: l10n.talkRemove,
        leading: AtchaIcons.delete,
        destructive: true,
        divider: false,
        onPressed: () => Navigator.of(sheet).pop(true),
      ),
    );
    if (remove == true && mounted) await _finish(done: false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = context.type;
    final colors = context.colors;
    final t = widget.topic;
    final now = ref.watch(clockProvider)();
    final lang = Localizations.localeOf(context).languageCode;
    final partner = ref.watch(
      sessionProvider.select((s) => s.value?.partner?.firstName),
    );
    final partnerName = partner == null || partner.isEmpty
        ? l10n.partnerFallbackName
        : partner;

    final at = t.atTime;
    final origin =
        t.prompt?.resolve(lang) ??
        t.title?.resolve(lang) ??
        t.packTitle?.resolve(lang);
    // The headline is what it is about; a time alone asks the question.
    final headline =
        t.topicText ??
        (at != null
            ? l10n.talkAtQuestion(talkClockAt(at))
            : (origin ?? l10n.talkCardBackTo));
    // Under it: the time (when there are words above it) and where it came
    // from (when there are words of your own).
    final sub = <String>[
      if (t.topicText != null && at != null)
        l10n.talkAtQuestion(talkClockAt(at)),
      if (t.topicText != null && t.hasContext && origin != null) origin,
    ];
    final byline = t.createdByMe
        ? l10n.talkTonightByMe
        : l10n.talkTonightByPartner(partnerName);
    final eyebrow = talkEyebrow(context, t, now);
    final tone = colors.hue(AtchaHue.talk);

    return PaperCard(
      hue: AtchaHue.talk,
      padding: const EdgeInsets.fromLTRB(
        AtchaSpace.lg,
        AtchaSpace.lg,
        AtchaSpace.sm,
        AtchaSpace.sm,
      ),
      onPressed: t.hasContext
          ? () => unawaited(context.push(Routes.discussion(t.activityId!)))
          : null,
      semanticLabel: [eyebrow, headline, ...sub, byline].join(', '),
      // The paper's own context, so ink reads as ink on it.
      child: Builder(
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(right: AtchaSpace.md),
              child: Eyebrow(eyebrow, color: tone.deepInk),
            ),
            const SizedBox(height: AtchaSpace.xs),
            Padding(
              padding: const EdgeInsets.only(right: AtchaSpace.md),
              child: Text(
                headline,
                key: const ValueKey('talk-card-headline'),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: type.momentSmall.copyWith(color: context.ink),
              ),
            ),
            for (final line in sub)
              Padding(
                padding: const EdgeInsets.only(
                  top: AtchaSpace.xs,
                  right: AtchaSpace.md,
                ),
                child: Text(
                  line,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: type.footnote.copyWith(color: context.inkSecondary),
                ),
              ),
            const SizedBox(height: AtchaSpace.sm),
            // Who saved it on the left, the two actions on the right; at large
            // text the actions drop under the line instead of cutting it.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  byline,
                  style: type.caption.copyWith(color: context.inkTertiary),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AtchaButton.tertiary(
                      key: const ValueKey('talk-done'),
                      label: l10n.talkDone,
                      compact: true,
                      loading: _busy,
                      onPressed: () => unawaited(_finish(done: true)),
                    ),
                    AtchaIconButton(
                      icon: AtchaIcons.moreVertical,
                      semanticLabel: l10n.talkMoreSemantics,
                      size: 40,
                      onPressed: _busy ? null : () => unawaited(_more()),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
