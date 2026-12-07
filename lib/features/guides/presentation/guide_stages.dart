import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../play/presentation/play_format.dart';
import '../../question/domain/activity_item.dart';
import '../../question/presentation/answer_controller.dart';
import '../../question/presentation/answer_text.dart';
import '../../question/presentation/widgets/hearts_rank.dart';
import '../../question/presentation/widgets/queued_pill.dart';
import '../../question/presentation/widgets/session_faces.dart';
import '../domain/guide.dart';
import 'journey_bits.dart';

// The stages of a spoken journey, in the order the pair meets them: the
// setup card, the part said out loud, your thoughts on what the other said,
// the wait for theirs, and the two side by side.

/// You and the other one in the journey's colours: warm saffron and cool
/// çini, two tones that read apart without leaning on either's gender.
const _meHue = AtHue.saffron;
const _partnerHue = AtHue.cini;

/// The dark that reads on a hue fill, in both looks.
const _onHue = Color(0xFF2B0B17);

/// The setup (a read step): the scene on a taped card, the pair looking over
/// its edge and the journey's object stuck on its corner.
class SetupCard extends StatelessWidget {
  const SetupCard({
    super.key,
    required this.step,
    required this.hue,
    required this.object,
  });

  final ReadStep step;
  final AtHue hue;
  final String object;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Room for the two heads over the card's top edge.
        const SizedBox(height: 56),
        AtPaper(
          padding: const EdgeInsets.fromLTRB(24, 26, 24, 32),
          tilt: -.8,
          tapes: [AtTapeSpec(hue, right: 34, top: -11, tilt: 4, width: 76)],
          under: const [AtPeek(size: 80, left: 26, top: -52)],
          over: [
            Positioned(
              right: -10,
              bottom: -18,
              child: AtSticker(tilt: 6, child: AtObject(object, hue)),
            ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AtEyebrow(context.l10n.guideReadEyebrow, onPaper: true),
              const SizedBox(height: 12),
              if (step.title case final t?) ...[
                Text(
                  localized(context, t),
                  style: AtType.h3.copyWith(color: at.ink),
                  textScaler: AtchaType.displayScaler(context),
                ),
                const SizedBox(height: 10),
              ],
              Text(
                localized(context, step.body),
                style: AtType.lead.copyWith(color: at.ink),
                textScaler: AtchaType.displayScaler(context),
              ),
            ],
          ),
        ).atchaEntrance(),
      ],
    );
  }
}

/// The part said out loud (a together step): the phone goes down. The two
/// faces show whose turn it is to talk, one tap hands it over, and the
/// step's own words say who tells what and in which order.
class TalkStage extends StatefulWidget {
  const TalkStage({
    super.key,
    required this.step,
    required this.hue,
    required this.myName,
    required this.partnerName,
  });

  final TogetherStep step;
  final AtHue hue;
  final String myName;
  final String partnerName;

  @override
  State<TalkStage> createState() => _TalkStageState();
}

class _TalkStageState extends State<TalkStage> {
  /// The other one opens: you hand them the floor.
  bool _partnerTalks = true;

  void _give({required bool partner}) {
    if (_partnerTalks == partner) return;
    unawaited(AtchaHaptics.selection());
    setState(() => _partnerTalks = partner);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final speaker = _partnerTalks ? widget.partnerName : widget.myName;
    final listener = _partnerTalks ? widget.myName : widget.partnerName;
    final title = widget.step.title;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: AtEyebrow(
            l10n.guideTogetherEyebrow,
            color: at.hue(widget.hue).deep,
          ),
        ),
        const SizedBox(height: 8),
        _StageTitle(
          title == null ? l10n.guideStepTogether : localized(context, title),
        ),
        const SizedBox(height: 8),
        _StageLead(l10n.guideTalkHint),
        const SizedBox(height: 22),
        AtFelt(
          radius: 28,
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 14),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _Speaker(
                    partner: false,
                    name: widget.myName,
                    talking: !_partnerTalks,
                    hue: widget.hue,
                    onPressed: () => _give(partner: false),
                  ),
                  const SizedBox(width: 10),
                  _Speaker(
                    partner: true,
                    name: widget.partnerName,
                    talking: _partnerTalks,
                    hue: widget.hue,
                    onPressed: () => _give(partner: true),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Semantics(
                liveRegion: true,
                child: AnimatedSwitcher(
                  duration: context.motion.base,
                  child: Text(
                    l10n.guideTurn(turkishCase(speaker, TurkishCase.locative)),
                    key: ValueKey(speaker),
                    textAlign: TextAlign.center,
                    style: AtType.h3.copyWith(color: at.ivory),
                    textScaler: AtchaType.displayScaler(context),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              AtButton(
                label: l10n.guideTurnPass(
                  turkishCase(listener, TurkishCase.dative),
                ),
                kind: AtButtonKind.ghost,
                icon: AtIcons.forward,
                small: true,
                expand: false,
                onPressed: () => _give(partner: !_partnerTalks),
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        AtPaper(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
          tapes: [
            AtTapeSpec(widget.hue, left: 26, top: -11, tilt: -4, width: 72),
          ],
          child: Text(
            localized(context, widget.step.body),
            style: AtType.lead.copyWith(color: at.ink),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
      ],
    );
  }
}

/// One of the two on the talk stage: large, ringed in the journey's colour
/// and with a speech bubble while it is their turn; small and quiet while
/// they listen. A tap gives them the turn.
class _Speaker extends StatelessWidget {
  const _Speaker({
    required this.partner,
    required this.name,
    required this.talking,
    required this.hue,
    required this.onPressed,
  });

  final bool partner;
  final String name;
  final bool talking;
  final AtHue hue;
  final VoidCallback onPressed;

  static const _size = 112.0;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final tone = at.hue(hue);
    final motion = context.motion;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: name,
      selected: talking,
      borderRadius: BorderRadius.circular(_size),
      // The size itself moves (not a scale), so the pair stays centred
      // together whoever talks.
      builder: (context, _) => AnimatedContainer(
        duration: motion.base,
        curve: motion.curve,
        width: talking ? _size : _size * .74,
        height: talking ? _size : _size * .74,
        child: AnimatedOpacity(
          duration: motion.base,
          opacity: talking ? 1 : .85,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: FittedBox(
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: talking ? tone.ink : Colors.transparent,
                        width: 3,
                      ),
                    ),
                    child: SessionFace(partner: partner, size: _size - 14),
                  ),
                ),
              ),
              if (talking)
                Positioned(
                  right: -2,
                  top: 2,
                  child: Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: tone.ink,
                      border: Border.all(color: at.felt, width: 3),
                    ),
                    child: const AtIcon(AtIcons.talk, size: 18, color: _onHue),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Your thoughts on what the other one said (an answer step): the prompt
/// and the composer its format asks for. When the other one has already
/// written theirs, one quiet line says so.
class ReflectionStage extends StatelessWidget {
  const ReflectionStage({
    super.key,
    required this.prompt,
    required this.composer,
    required this.partnerName,
    this.partnerAnswered = false,
  });

  final String prompt;
  final Widget composer;
  final String partnerName;
  final bool partnerAnswered;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (partnerAnswered) ...[
          Semantics(
            liveRegion: true,
            child: Row(
              children: [
                const SessionFace(partner: true, size: 22),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    context.l10n.todayPartnerWaitingOnYou(partnerName),
                    style: AtType.cap.copyWith(color: at.ivory2),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
        ] else
          const SizedBox(height: 4),
        // Whose telling it is about: the other one's face and name beside
        // the question, so it reads as the rating of them.
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 64,
              child: Column(
                children: [
                  const SessionFace(partner: true, size: 56),
                  const SizedBox(height: 6),
                  Text(
                    partnerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: AtType.cap.copyWith(color: at.ivory2),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  prompt,
                  style: AtType.h3.copyWith(
                    color: at.ivory,
                    fontSize: 27,
                    height: 33 / 27,
                  ),
                  textScaler: AtchaType.displayScaler(context),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        composer,
      ],
    );
  }
}

/// Yours is in, theirs is not yet: the pair at rest in their arch and one
/// warm line about what comes when the other one writes.
class WaitingStage extends StatelessWidget {
  const WaitingStage({
    super.key,
    required this.partnerName,
    required this.hue,
    required this.pending,
    required this.online,
  });

  final String partnerName;
  final AtHue hue;

  /// An answer of yours is still on its way.
  final bool pending;
  final bool online;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StageTitle(l10n.guideWaitingTitle).atchaEntrance(),
        const SizedBox(height: 24),
        _PauseStage(love: AtchaLove.blanket, hue: hue),
        const SizedBox(height: 22),
        AtFelt(
          flat: true,
          radius: 18,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Row(
            children: [
              const SessionFace(partner: true, size: 38),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.guideWaitingLine(_withToo(partnerName)),
                  style: AtType.small.copyWith(color: at.ivory),
                ),
              ),
            ],
          ),
        ),
        if (pending) ...[
          const SizedBox(height: 16),
          Center(
            child: QueuedPill(
              label: online ? l10n.sessionSending : l10n.answerQueuedOffline,
              offline: !online,
            ),
          ),
        ],
      ],
    );
  }
}

/// Both wrote: each prompt with your thoughts and theirs side by side, a
/// face and a name over each.
class RevealStage extends StatelessWidget {
  const RevealStage({
    super.key,
    required this.answers,
    required this.myName,
    required this.partnerName,
  });

  /// The answer steps with their items, in order.
  final List<(AnswerStep, ActivityItem)> answers;
  final String myName;
  final String partnerName;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 6),
        _StageTitle(context.l10n.guideRevealTitle).atchaEntrance(),
        for (final (i, (step, item)) in answers.indexed) ...[
          SizedBox(height: i == 0 ? 28 : 40),
          _ReflectionPair(
            key: ValueKey('pair-${item.id}'),
            itemId: item.id,
            prompt: localized(context, step.prompt),
            myName: myName,
            partnerName: partnerName,
          ).atchaEntrance(index: i + 1),
        ],
        // Where the moment goes: it is kept, nothing to do for it.
        const SizedBox(height: 40),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AtIcon(AtIcons.bookmark, size: 18, color: context.at.ivory3),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                context.l10n.guideRevealKept,
                style: AtType.small.copyWith(color: context.at.ivory2),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// One prompt and the two answers to it. Seeing them here is opening them:
/// the opening is recorded once.
class _ReflectionPair extends ConsumerStatefulWidget {
  const _ReflectionPair({
    super.key,
    required this.itemId,
    required this.prompt,
    required this.myName,
    required this.partnerName,
  });

  final String itemId;
  final String prompt;
  final String myName;
  final String partnerName;

  @override
  ConsumerState<_ReflectionPair> createState() => _ReflectionPairState();
}

class _ReflectionPairState extends ConsumerState<_ReflectionPair> {
  bool _recorded = false;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final provider = answerControllerProvider(widget.itemId);
    final async = ref.watch(provider);
    final data = async.value;
    if (data == null) {
      return async.hasError
          ? ErrorState(
              compact: true,
              message: mapError(async.error!).message(context.l10n),
              onRetry: () => ref.invalidate(provider),
            )
          : const Center(child: AtchaSpinner());
    }
    final mine = data.mine;
    final theirs = data.partner;
    if (mine == null || theirs == null) {
      return const Center(child: AtchaSpinner());
    }
    if (!_recorded && !data.status.myOpened) {
      _recorded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(ref.read(provider.notifier).revealFinished());
      });
    }
    Widget card({required bool partner}) => _ReflectionCard(
      item: data.item,
      value: (partner ? theirs : mine).value,
      partner: partner,
      name: partner ? widget.partnerName : widget.myName,
      otherName: partner ? widget.myName : widget.partnerName,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BalancedText(
          widget.prompt,
          style: AtType.lead.copyWith(color: at.ivory2),
        ),
        const SizedBox(height: 18),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: card(partner: false)),
              const SizedBox(width: 12),
              Expanded(child: card(partner: true)),
            ],
          ),
        ),
      ],
    );
  }
}

/// One answer on a taped slip: the face and the name over the words (or the
/// hearts it gave).
class _ReflectionCard extends StatelessWidget {
  const _ReflectionCard({
    required this.item,
    required this.value,
    required this.partner,
    required this.name,
    required this.otherName,
  });

  final ActivityItem item;
  final AnswerValue value;
  final bool partner;
  final String name;
  final String otherName;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final hearts = switch (value) {
      ScaleAnswer(value: final v) when item.hearts => v,
      _ => null,
    };
    return AtPaper(
      tilt: partner ? 1.1 : -1.1,
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 20),
      tapes: [
        AtTapeSpec(
          partner ? _partnerHue : _meHue,
          left: partner ? null : 18,
          right: partner ? 18 : null,
          top: -11,
          tilt: partner ? 4 : -4,
          width: 56,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Every answer is one's view of the other: "Selman'a göre".
          Row(
            children: [
              SessionFace(partner: partner, onPaper: true),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  context.l10n.guideRevealBy(
                    turkishCase(name, TurkishCase.dative),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AtType.rowTitle.copyWith(color: at.ink, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (hearts != null)
            HeartsAnswer(value: hearts, size: 24)
          else
            Text(
              answerText(
                context,
                item,
                value,
                answererName: name,
                otherName: otherName,
              ),
              style: AtType.lead.copyWith(
                color: at.ink,
                fontSize: 17,
                height: 23 / 17,
              ),
              textScaler: AtchaType.displayScaler(context),
            ),
        ],
      ),
    );
  }
}

/// Hearts for one's view of the other, without a count in words: the two
/// ends of the scale sit under the first and the last heart, and once a
/// heart is picked one short word under them says what it means.
class HeartsPick extends StatelessWidget {
  const HeartsPick({
    super.key,
    required this.item,
    required this.value,
    required this.onChanged,
  });

  final ActivityItem item;
  final AnswerValue? value;
  final ValueChanged<AnswerValue> onChanged;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final lang = Localizations.localeOf(context).languageCode;
    final low = item.scaleMin?.resolve(lang) ?? '';
    final high = item.scaleMax?.resolve(lang) ?? '';
    final v = switch (value) {
      ScaleAnswer(value: final v) => v,
      _ => null,
    };
    final word = v == null
        ? null
        : heartsWord(context, v, low: low, high: high);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HeartsComposer(
          caption: false,
          value: v,
          minLabel: low,
          maxLabel: high,
          onChanged: (v) => onChanged(ScaleAnswer(v)),
        ),
        const SizedBox(height: 18),
        // Room kept for the word, so nothing moves when it appears.
        SizedBox(
          height: 30,
          child: Semantics(
            liveRegion: true,
            child: Text(
              word ?? '',
              key: const ValueKey('hearts-word'),
              textAlign: TextAlign.center,
              style: AtType.lead.copyWith(
                color: at.ivory,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// What one to five hearts mean in a word: the scale's own ends for one and
/// five, plain degrees between them.
String heartsWord(
  BuildContext context,
  int value, {
  String low = '',
  String high = '',
}) {
  final l10n = context.l10n;
  return switch (value) {
    <= 1 => low.isEmpty ? l10n.guideHeartsLow : low,
    2 => l10n.guideHeartsSome,
    3 => l10n.guideHeartsHalf,
    4 => l10n.guideHeartsMuch,
    _ => high.isEmpty ? l10n.guideHeartsFull : high,
  };
}

/// A name with "de / da" ("Hilal de", "Selman da") by its last vowel.
/// "Hilal de", "Selman da": the particle follows the name's own harmony,
/// palatal names included, and never hardens.
String _withToo(String name) {
  final locative = turkishCase(name, TurkishCase.locative);
  return '$name d${locative[locative.length - 1]}';
}

/// The pair's own place for a pause: an arch with the two of them in it and a
/// paper-cut object stuck on its shoulder (the board's `bab-wait`).
class _PauseStage extends StatelessWidget {
  const _PauseStage({required this.love, required this.hue});

  final AtchaLove love;
  final AtHue hue;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final h = math.min(280.0, MediaQuery.sizeOf(context).height * .36);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AtStage(
            arch: true,
            height: h,
            wall: at.felt,
            softFloor: true,
            sceneHeightFactor: love.rests ? .6 : .84,
            scene: SizedBox.expand(
              child: Image.asset(
                love.asset,
                fit: BoxFit.contain,
                gaplessPlayback: true,
                excludeFromSemantics: true,
              ),
            ),
          ),
          Positioned(
            right: 16,
            top: 22,
            child: AtSticker(tilt: 8, child: AtObject('letter', hue, size: 62)),
          ),
        ],
      ),
    );
  }
}

/// A stage's title in the serif, centred, its accent word in the italic
/// (`<i>…</i>`).
class _StageTitle extends StatelessWidget {
  const _StageTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text.rich(
      atRich(text, AtType.h2.copyWith(color: context.at.ivory)),
      textAlign: TextAlign.center,
      textScaler: AtchaType.displayScaler(context),
    ),
  );
}

/// A short line under a stage's title, centred and narrow.
class _StageLead extends StatelessWidget {
  const _StageLead(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 300),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AtType.small.copyWith(color: context.at.ivory2),
      ),
    ),
  );
}
