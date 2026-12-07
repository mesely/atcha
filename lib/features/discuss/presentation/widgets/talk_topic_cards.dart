import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/analytics/analytics.dart';
import '../../../../core/supabase/failure.dart';
import '../../../../core/time/clock.dart';
import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../session/presentation/session_controller.dart';
import '../../../together/data/together_repository.dart';
import '../../../together/domain/talk_clock.dart';
import '../../../together/domain/together.dart';
import '../../../together/presentation/talk_labels.dart';
import '../../../together/presentation/talk_topic_sheet.dart';
import 'konus_row.dart';

/// What you saved to talk about, at the top of Konuş: one taped paper each
/// (at most three), with its day in plain words, what it is about and one
/// quiet "Konuştuk". Nothing here ever goes red or counts overdue; a card
/// simply waits until one of you closes it. Nothing at all when empty.
///
/// The first paper has the two of you standing on its corner (the board's
/// "Bu akşam" paper).
class TalkTopicsSection extends ConsumerWidget {
  const TalkTopicsSection({super.key});

  /// Open topics, as Konuş's pins hold them; at most three show.
  static List<TalkTopic> openOf(KonusPins? pins) => [
    for (final t in pins?.tonight ?? const <TalkTopic>[])
      if (t.open) t,
  ].take(3).toList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final open = openOf(ref.watch(konusPinsProvider).value);
    if (open.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, t) in open.indexed) ...[
          if (i > 0) const SizedBox(height: 26),
          TalkTopicCard(
            key: ValueKey('talk-card-${t.id}'),
            topic: t,
            withPair: i == 0,
            tapeOnRight: i.isOdd,
          ),
        ],
        const SizedBox(height: 6),
      ],
    );
  }
}

/// One saved conversation: when (or what kind of keeping), what about, who
/// saved it, and "Konuştuk".
class TalkTopicCard extends ConsumerStatefulWidget {
  const TalkTopicCard({
    super.key,
    required this.topic,
    this.withPair = false,
    this.tapeOnRight = false,
  });

  final TalkTopic topic;

  /// The two of you stand on the paper's corner (the first paper only).
  final bool withPair;
  final bool tapeOnRight;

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
      builder: (sheet) => AtRow(
        title: l10n.talkRemove,
        icon: AtIcons.trash,
        hue: AtHue.nar,
        divider: false,
        trailing: const SizedBox(width: 4),
        onPressed: () => Navigator.of(sheet).pop(true),
      ),
    );
    if (remove == true && mounted) await _finish(done: false);
  }

  /// "21.00'de konuşalım mı?" with the clock itself in the serif italic.
  static TextSpan _question(String sentence, String clock, TextStyle style) {
    final i = sentence.indexOf(clock);
    if (i < 0) return TextSpan(text: sentence, style: style);
    return TextSpan(
      style: style,
      children: [
        TextSpan(text: sentence.substring(0, i)),
        TextSpan(
          text: clock,
          style: style.copyWith(fontStyle: FontStyle.italic),
        ),
        TextSpan(text: sentence.substring(i + clock.length)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final t = widget.topic;
    final now = ref.watch(clockProvider)();
    final lang = Localizations.localeOf(context).languageCode;
    final partner = ref.watch(
      sessionProvider.select((s) => s.value?.partner?.firstName),
    );
    final partnerName = partner == null || partner.isEmpty
        ? l10n.partnerFallbackName
        : partner;

    final time = t.atTime;
    final origin =
        t.prompt?.resolve(lang) ??
        t.title?.resolve(lang) ??
        t.packTitle?.resolve(lang);
    // The question particle stays with the word before it ("konuşalım mı?").
    final question = time == null
        ? null
        : l10n
              .talkAtQuestion(talkClockAt(time))
              .replaceFirstMapped(RegExp(r' (\S+)$'), (m) => '\u00A0${m[1]}');
    // The headline is what it is about; a time alone asks the question.
    final headline = t.topicText ?? question ?? origin ?? l10n.talkCardBackTo;
    // Under it: the time (when there are words above it) and where it came
    // from (when there are words of your own).
    final sub = <String>[
      if (t.topicText != null && question != null) question,
      if (t.topicText != null && t.hasContext && origin != null) origin,
    ];
    final byline = time != null
        ? (t.createdByMe
              ? l10n.konusPickedByMe
              : l10n.konusPickedByPartner(partnerName))
        : (t.createdByMe
              ? l10n.talkTonightByMe
              : l10n.talkTonightByPartner(partnerName));
    final eyebrow = talkEyebrow(context, t, now);

    final width = MediaQuery.sizeOf(context).width;
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    // The pair yields where it would reach the line above or the words:
    // smaller on a narrow phone or at large text.
    final compact = width < 372 || scale > 1.15;
    final sceneHeight = compact ? 80.0 : 96.0;
    final headlineStyle = AtType.h3.copyWith(
      fontSize: 22,
      height: 27 / 22,
      color: at.ink,
    );

    Widget words(Widget child) => withPairSpace(child);

    return AtPaper(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 4),
      onPressed: t.hasContext
          ? () => unawaited(context.push(Routes.discussion(t.activityId!)))
          : null,
      semanticLabel: [eyebrow, headline, ...sub, byline].join(', '),
      tapes: [
        if (widget.tapeOnRight)
          const AtTapeSpec(AtHue.rose, right: 22, tilt: 4)
        else
          const AtTapeSpec(AtHue.rose, left: 22),
      ],
      over: [
        if (widget.withPair)
          Positioned(
            right: 10,
            top: compact ? -44 : -56,
            child: AtSticker(
              child: ExcludeSemantics(
                child: Image.asset(
                  AtchaLove.whisper.asset,
                  height: sceneHeight,
                  gaplessPlayback: true,
                ),
              ),
            ),
          ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          words(AtEyebrow(eyebrow, onPaper: true)),
          const SizedBox(height: 6),
          words(
            Text.rich(
              t.topicText == null && question != null
                  ? _question(headline, talkClock(time!), headlineStyle)
                  : TextSpan(text: headline, style: headlineStyle),
              key: const ValueKey('talk-card-headline'),
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          for (final line in sub)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: words(
                Text(
                  line,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AtType.cap.copyWith(color: at.ink2),
                ),
              ),
            ),
          const SizedBox(height: 10),
          // Who set it on the left; on the right "Konuştuk" as a small pill
          // and the quiet "···" a step away from it. At large text the two
          // drop under the line instead of cutting it.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 4,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Text(byline, style: AtType.cap.copyWith(color: at.ink2)),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Opacity(
                    opacity: _busy ? .5 : 1,
                    child: AtChip(
                      l10n.talkDone,
                      key: const ValueKey('talk-done'),
                      icon: AtIcons.check,
                      onPaper: true,
                      onPressed: _busy
                          ? null
                          : () => unawaited(_finish(done: true)),
                    ),
                  ),
                  const SizedBox(width: 6),
                  AtchaPressable(
                    key: const ValueKey('talk-more'),
                    onPressed: _busy ? null : () => unawaited(_more()),
                    semanticLabel: l10n.talkMoreSemantics,
                    excludeChildSemantics: true,
                    borderRadius: BorderRadius.circular(22),
                    builder: (context, state) => SizedBox(
                      width: 40,
                      height: 48,
                      child: Center(
                        child: AtIcon(AtIcons.more, size: 20, color: at.ink2),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }

  /// The words keep clear of the pair standing on the corner: the board's
  /// 210 px measure (the text never runs under the figure).
  Widget withPairSpace(Widget child) => widget.withPair
      ? Align(
          alignment: Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 214),
            child: child,
          ),
        )
      : child;
}
