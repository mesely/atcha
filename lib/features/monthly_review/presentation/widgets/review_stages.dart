import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../design/art/love.dart';
import '../../../../design/design.dart';
import '../../domain/review_accent.dart';
import '../../domain/review_items.dart';
import '../../domain/review_models.dart';
import '../../domain/review_reveal.dart';
import '../../domain/review_stage.dart';
import '../../domain/tr_month.dart';
import 'bab_frame.dart';
import 'construct_tile.dart';
import 'review_path.dart';
import 'stage_env.dart';
import 'step_composers.dart';
import 'why_sheet.dart';

/// A light tap, as the old buttons gave on submit.
VoidCallback _lightly(VoidCallback? run) => () {
  unawaited(AtchaHaptics.light());
  run?.call();
};

/// A page's headline in the board's serif, the accent word in italic.
Widget _headline(
  BuildContext context,
  String marked, {
  double size = 31,
  double line = 36,
  TextAlign? align,
  Key? key,
}) {
  final at = context.at;
  return Semantics(
    header: true,
    child: Text.rich(
      key: key,
      atRich(
        marked,
        AtType.h2.copyWith(
          color: at.ivory,
          fontSize: size,
          height: line / size,
        ),
      ),
      textAlign: align,
      textScaler: AtchaType.displayScaler(context),
    ),
  );
}

/// The round "why" button of the top bar.
Widget _whyButton(BuildContext context, {Key? key, ReviewItem? item}) =>
    AtIconButton(
      AtIcons.info,
      key: key,
      semanticLabel: context.l10n.monthlyWhyTitle,
      onPressed: () => unawaited(showReviewWhy(context, item: item)),
    );

/// What this is and the contract: your answers stay private until you have
/// both finished; then they open side by side; then, if you like, you talk.
class IntroStage extends StatelessWidget {
  const IntroStage({
    super.key,
    required this.month,
    required this.env,
    required this.onStart,
    this.openUntil,
    this.busy = false,
    this.notice,
  });

  final DateTime month;
  final StageEnv env;
  final VoidCallback onStart;
  final DateTime? openUntil;
  final bool busy;
  final String? notice;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final tr = TrMonth.of1(month.month);
    return BabFrame(
      close: true,
      onExit: env.onExit,
      title: l10n.monthlyTitle,
      linkBelow: true,
      fill: barFill(ReviewStage.intro),
      fillLabel: pathCaption(context, ReviewStage.intro),
      trailing: _whyButton(context, key: const ValueKey('monthly-why')),
      notice: notice,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AtButton(
            key: const ValueKey('monthly-start'),
            label: l10n.monthlyIntroStart,
            kind: AtButtonKind.canvas,
            onPressed: busy ? null : _lightly(onStart),
          ),
          AtLink(
            l10n.monthlyIntroLater,
            key: const ValueKey('monthly-later'),
            onPressed: env.onExit,
          ),
        ],
      ),
      children: [
        LayoutBuilder(
          builder: (context, box) {
            final tall = MediaQuery.sizeOf(context).height >= 700;
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: tall ? 70 : 90),
              child: AtStage(
                arch: true,
                height: tall ? 250 : 200,
                wall: at.hue(AtHue.nar).felt,
                floor: const Color(0x33000000),
                sceneHeightFactor: tall ? 218 / 250 : .88,
                scene: BabScene(AtchaLove.forehead, height: tall ? 218 : 176),
              ),
            );
          },
        ),
        const SizedBox(height: 24),
        _headline(
          context,
          l10n.monthlyIntroTitle(tr.name),
          align: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 290),
            child: Text(
              l10n.monthlyIntroBody,
              textAlign: TextAlign.center,
              style: AtType.small.copyWith(color: at.ivory2),
            ),
          ),
        ),
        if (openUntil != null) ...[
          const SizedBox(height: 14),
          Text(
            l10n.monthlyIntroOpenUntil(TrMonth.dayTo(openUntil!)),
            textAlign: TextAlign.center,
            style: AtType.cap.copyWith(color: at.ivory3),
          ),
        ],
      ],
    );
  }
}

/// The private steps, one at a time. Owns the step it is on so the bar above
/// stays in place and only the question changes.
class StepStage extends StatefulWidget {
  const StepStage({
    super.key,
    required this.items,
    required this.draft,
    required this.startIndex,
    required this.month,
    required this.env,
    required this.onCommit,
    required this.onFinish,
  });

  final List<ReviewItem> items;
  final Map<String, ReviewAnswer> draft;
  final int startIndex;

  /// The month under review (the word question names it).
  final DateTime month;
  final StageEnv env;

  /// Called with each step's answer as you leave it.
  final void Function(ReviewAnswer answer) onCommit;

  /// Called after the last step. Throws when it cannot.
  final Future<void> Function() onFinish;

  @override
  State<StepStage> createState() => _StepStageState();
}

class _StepStageState extends State<StepStage> {
  late int _index = widget.startIndex.clamp(0, widget.items.length - 1);
  // One text controller per step, kept until the stage goes (a step that is
  // fading out still uses its own).
  final _controllers = <String, TextEditingController>{};
  int? _heart;
  int? _choice;
  bool _starred = false;
  bool _private = false;
  bool _busy = false;
  String? _notice;

  ReviewItem get _item => widget.items[_index];
  bool get _isLast => _index == widget.items.length - 1;

  TextEditingController _controllerOf(ReviewItem item) =>
      _controllers.putIfAbsent(
        item.key,
        () => TextEditingController(text: widget.draft[item.key]?.body ?? ''),
      );

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  /// Reads the saved answer of the current step into the editing state.
  void _load() {
    final a = widget.draft[_item.key];
    _heart = a?.heart;
    _choice = a?.choice;
    _starred = a?.starred ?? false;
    _private = a != null && !a.skipped && !a.shared;
  }

  bool _answered(ReviewItem item) => switch (item.modality) {
    ReviewModality.heart => _heart != null,
    ReviewModality.choice => _choice != null,
    _ => _controllerOf(item).text.trim().isNotEmpty,
  };

  ReviewAnswer _toAnswer(ReviewItem item) => ReviewAnswer(
    key: item.key,
    heart: item.isHeart ? _heart : null,
    choice: item.isChoice ? _choice : null,
    body: item.isText ? _controllerOf(item).text.trim() : null,
    shared: !_private,
    starred: item.isPosition && _starred,
  );

  Future<void> _advance({required bool skip}) async {
    if (_busy) return;
    final item = _item;
    widget.onCommit(skip ? ReviewAnswer.skip(item.key) : _toAnswer(item));
    if (!_isLast) {
      setState(() {
        _index++;
        _notice = null;
        _load();
      });
      unawaited(AtchaHaptics.selection());
      return;
    }
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      await widget.onFinish();
    } on Object catch (e) {
      if (mounted) setState(() => _notice = reviewFailureMessage(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _back() {
    if (_index == 0) {
      widget.env.onExit?.call();
      return;
    }
    setState(() {
      _index--;
      _notice = null;
      _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final motion = context.motion;
    final item = _item;
    final controller = _controllerOf(item);
    return BabFrame(
      close: _index == 0,
      linkBelow: true,
      onExit: _back,
      title: l10n.monthlyTitle,
      fill: barFill(
        ReviewStage.answering,
        step: _index,
        steps: widget.items.length,
      ),
      fillLabel: pathCaption(
        context,
        ReviewStage.answering,
        step: _index,
        steps: widget.items.length,
      ),
      trailing: _whyButton(
        context,
        key: const ValueKey('monthly-step-why'),
        item: item,
      ),
      notice: _notice,
      bottom: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AtButton(
              key: const ValueKey('monthly-next'),
              label: _isLast ? l10n.monthlySend : l10n.monthlyNext,
              kind: AtButtonKind.canvas,
              onPressed: _answered(item) && !_busy
                  ? _lightly(() => unawaited(_advance(skip: false)))
                  : null,
            ),
            AtLink(
              l10n.monthlySkip,
              key: const ValueKey('monthly-skip'),
              onPressed: _busy ? null : () => unawaited(_advance(skip: true)),
            ),
          ],
        ),
      ),
      children: [
        AnimatedSwitcher(
          duration: motion.durationStandard,
          switchInCurve: motion.curveShared,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: Offset(0, motion.reduced ? 0 : 0.03),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.topCenter,
            children: [...previous, ?current],
          ),
          child: _StepBody(
            // Keyed by the step so a new composer starts clean.
            key: ValueKey('monthly-step-${item.key}'),
            item: item,
            month: widget.month,
            controller: controller,
            heart: _heart,
            choice: _choice,
            starred: _starred,
            private: _private,
            onHeart: (v) => setState(() => _heart = v),
            onChoice: (v) => setState(() => _choice = v),
            onStar: () => setState(() => _starred = !_starred),
            onPrivate: () => setState(() => _private = !_private),
            onStarter: (text) {
              TextComposer.insert(controller, text, maxChars: item.maxChars);
            },
          ),
        ),
      ],
    );
  }
}

/// One question and its composer.
class _StepBody extends StatelessWidget {
  const _StepBody({
    super.key,
    required this.item,
    required this.month,
    required this.controller,
    required this.heart,
    required this.choice,
    required this.starred,
    required this.private,
    required this.onHeart,
    required this.onChoice,
    required this.onStar,
    required this.onPrivate,
    required this.onStarter,
  });

  final ReviewItem item;
  final DateTime month;
  final TextEditingController controller;
  final int? heart;
  final int? choice;
  final bool starred;
  final bool private;
  final ValueChanged<int> onHeart;
  final ValueChanged<int> onChoice;
  final VoidCallback onStar;
  final VoidCallback onPrivate;
  final ValueChanged<String> onStarter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final isWord = item.modality == ReviewModality.word;
    final marked = isWord
        ? l10n.monthlyWordTitle(TrMonth.of1(month.month).acc)
        : markedPrompt(item);
    final starters = [
      l10n.monthlyStarter1,
      l10n.monthlyStarter2,
      l10n.monthlyStarter3,
      l10n.monthlyStarter4,
    ];
    final chosen = heart;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AtEyebrow(isWord ? l10n.monthlyEyebrowWord : item.construct.label),
        const SizedBox(height: 10),
        _headline(context, marked, size: 27, line: 33),
        if (item.isHeart) ...[
          const SizedBox(height: 10),
          Text(
            l10n.monthlyHeartHint,
            style: AtType.small.copyWith(color: at.ivory2),
          ),
        ],
        switch (item.modality) {
          ReviewModality.heart => HeartWordScale(
            value: heart,
            onChanged: onHeart,
          ),
          ReviewModality.choice => ChoiceList(
            options: item.options,
            value: choice,
            onChanged: onChoice,
          ),
          _ => TextComposer(
            item: item,
            controller: controller,
            hint: isWord ? l10n.monthlyWordHint : l10n.monthlyTextHint,
            bust: isWord ? AtPeekWho.both : AtPeekWho.selo,
          ),
        },
        if (item.isHeart) ...[
          const SizedBox(height: 34),
          AtPaper(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AtEyebrow(
                  chosen == null
                      ? l10n.monthlyScaleNone
                      : heartWords[chosen - 1],
                  onPaper: true,
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.monthlySealedNote,
                  style: AtType.small.copyWith(color: at.ink),
                ),
              ],
            ),
          ),
        ],
        if (isWord) ...[
          const SizedBox(height: 18),
          Text(
            l10n.monthlyWordNote,
            textAlign: TextAlign.center,
            style: AtType.small.copyWith(color: at.ivory2),
          ),
        ],
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          children: [
            if (item.isPosition)
              AtChip(
                l10n.monthlyStarLabel,
                key: const ValueKey('monthly-star'),
                icon: AtIcons.star,
                on: starred,
                hue: AtHue.nar,
                onPressed: onStar,
              ),
            AtChip(
              l10n.monthlyPrivateLabel,
              key: const ValueKey('monthly-private'),
              icon: AtIcons.key,
              on: private,
              hue: AtHue.nar,
              onPressed: onPrivate,
            ),
          ],
        ),
        if (private) ...[
          const SizedBox(height: 10),
          Text(
            l10n.monthlyPrivateHint,
            style: AtType.cap.copyWith(color: at.ivory3),
          ),
        ],
        if (item.key == 'apr_03') ...[
          const SizedBox(height: 14),
          Text(
            l10n.monthlyStartersLabel,
            style: AtType.small.copyWith(
              fontSize: 13,
              height: 18 / 13,
              color: at.ivory3,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            children: [
              for (final s in starters)
                AtChip(s, onPressed: () => onStarter(s)),
            ],
          ),
        ],
      ],
    );
  }
}

/// Sealed in an envelope until the partner has finished. Their progress is
/// information, a count of steps passed, never a nudge: nothing here asks
/// you to do anything.
class WaitingStage extends StatelessWidget {
  const WaitingStage({
    super.key,
    required this.env,
    required this.total,
    this.partnerProgress,
    this.onRefresh,
  });

  final StageEnv env;
  final int total;
  final int? partnerProgress;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final partner = env.partnerOr(l10n.partnerFallbackName);
    final passed = partnerProgress ?? 0;
    return BabFrame(
      close: true,
      onExit: env.onExit,
      title: l10n.monthlyTitle,
      fill: barFill(ReviewStage.waiting),
      fillLabel: pathCaption(context, ReviewStage.waiting),
      onRefresh: onRefresh,
      children: [
        _headline(context, l10n.monthlyWaitTitle, align: TextAlign.center),
        const SizedBox(height: 10),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: Text(
              l10n.monthlyWaitBody(partner),
              textAlign: TextAlign.center,
              style: AtType.small.copyWith(color: at.ivory2),
            ),
          ),
        ),
        const SizedBox(height: 26),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 64),
          child: Stack(
            children: [
              AtStage(
                arch: true,
                height: 260,
                floor: Color(0x33000000),
                sceneHeightFactor: 150 / 260,
                sceneBottomFactor: .08,
                scene: BabScene(AtchaLove.backrest, height: 150),
              ),
              Positioned(
                right: 20,
                top: 26,
                child: AtSticker(
                  tilt: 8,
                  child: AtObject('letter', AtHue.nar, size: 66),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        AtFelt(
          flat: true,
          radius: 18,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              env.disc(mine: false, size: 34),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      passed > 0
                          ? l10n.monthlyWaitPartner(partner)
                          : l10n.monthlyWaitPrivate,
                      style: AtType.rowTitle.copyWith(
                        fontSize: 14,
                        color: at.ivory,
                      ),
                    ),
                    if (passed > 0) ...[
                      const SizedBox(height: 2),
                      Text(
                        l10n.monthlyWaitSteps(passed.clamp(0, total), total),
                        style: AtType.cap.copyWith(color: at.ivory2),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              AtIcon(AtIcons.hourglass, size: 22, color: at.ivory3),
            ],
          ),
        ),
        const SizedBox(height: 18),
        BabLinkRow(label: l10n.monthlyWaitLater, onPressed: env.onExit),
      ],
    );
  }
}

/// Choosing what to talk about, from suggestions by a rule the couple can
/// see, or nothing at all.
class TopicStage extends StatefulWidget {
  const TopicStage({
    super.key,
    required this.suggestions,
    required this.env,
    required this.onChoose,
    this.initial,
    this.onBack,
  });

  final List<TopicSuggestion> suggestions;
  final StageEnv env;

  /// Called with an item key, or `none`.
  final Future<void> Function(String topic) onChoose;
  final String? initial;
  final VoidCallback? onBack;

  @override
  State<TopicStage> createState() => _TopicStageState();
}

class _TopicStageState extends State<TopicStage> {
  String? _selected;
  bool _busy = false;
  String? _notice;

  @override
  void initState() {
    super.initState();
    _selected = widget.suggestions.any((s) => s.key == widget.initial)
        ? widget.initial
        : null;
  }

  Future<void> _choose(String topic) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      await widget.onChoose(topic);
    } on Object catch (e) {
      if (mounted) setState(() => _notice = reviewFailureMessage(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _reason(BuildContext context, TopicReason r) {
    final l10n = context.l10n;
    return switch (r) {
      TopicReason.starred => l10n.monthlyReasonStarred,
      TopicReason.apart => l10n.monthlyReasonApart,
      TopicReason.together => l10n.monthlyReasonTogether,
      TopicReason.month => l10n.monthlyReasonMonth,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final empty = widget.suggestions.isEmpty;
    // The pair thinking fits when the page has the room; it yields first.
    final roomForPair =
        MediaQuery.sizeOf(context).height >= 780 &&
        MediaQuery.textScalerOf(context).scale(14) <= 17;
    return BabFrame(
      onExit: widget.onBack,
      title: l10n.monthlyTitle,
      linkBelow: !empty,
      notice: _notice,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (empty)
            AtButton(
              key: const ValueKey('monthly-topic-continue'),
              label: l10n.monthlyTopicContinue,
              kind: AtButtonKind.canvas,
              onPressed: _busy ? null : () => unawaited(_choose('none')),
            )
          else ...[
            AtButton(
              key: const ValueKey('monthly-topic-confirm'),
              label: l10n.monthlyTopicConfirm,
              kind: AtButtonKind.canvas,
              onPressed: _selected == null || _busy
                  ? null
                  : _lightly(() => unawaited(_choose(_selected!))),
            ),
            AtLink(
              l10n.monthlyTopicNone,
              key: const ValueKey('monthly-topic-none'),
              onPressed: _busy ? null : () => unawaited(_choose('none')),
            ),
          ],
        ],
      ),
      children: [
        AtEyebrow(l10n.monthlyTopicEyebrow),
        const SizedBox(height: 10),
        _headline(context, l10n.monthlyTopicTitle, size: 27, line: 33),
        const SizedBox(height: 10),
        Text(
          empty ? l10n.monthlyTopicEmpty : l10n.monthlyTopicLead,
          style: AtType.small.copyWith(color: at.ivory2),
        ),
        const SizedBox(height: 18),
        for (final (i, s) in widget.suggestions.indexed) ...[
          if (i > 0) const SizedBox(height: 12),
          _TopicOption(
            key: ValueKey('monthly-topic-${s.key}'),
            suggestion: s,
            reason: _reason(context, s.reason),
            selected: _selected == s.key,
            onPressed: () => setState(() => _selected = s.key),
          ),
        ],
        if (roomForPair && !empty)
          LayoutBuilder(
            builder: (context, box) => Padding(
              padding: EdgeInsets.only(
                top: 10,
                left: (box.maxWidth / 2 - 60).clamp(0, double.infinity),
              ),
              child: const Align(
                alignment: Alignment.topLeft,
                child: BabScene(AtchaLove.think, height: 140),
              ),
            ),
          ),
      ],
    );
  }
}

class _TopicOption extends StatelessWidget {
  const _TopicOption({
    super.key,
    required this.suggestion,
    required this.reason,
    required this.selected,
    required this.onPressed,
  });

  final TopicSuggestion suggestion;
  final String reason;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final item = suggestion.item;
    final style = constructTile(item.construct);
    final tone = at.hue(style.hue);
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AtPaper(
            stitched: false,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            onPressed: onPressed,
            semanticLabel: '${item.topic}. $reason',
            child: Row(
              children: [
                AtTile(hue: style.hue, icon: style.icon, size: 50, radius: 16),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.topic,
                        style: AtType.lead.copyWith(
                          fontSize: 20,
                          height: 24 / 20,
                          color: at.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(reason, style: AtType.cap.copyWith(color: at.ink2)),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                AtIcon(
                  selected ? AtIcons.check : AtIcons.plus,
                  size: selected ? 24 : 22,
                  color: selected ? tone.deep : at.ink3,
                ),
              ],
            ),
          ),
          if (selected)
            Positioned(
              left: -2.4,
              top: -2.4,
              right: -2.4,
              bottom: -2.4,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24.4),
                    border: Border.all(color: tone.ink, width: 2.4),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The app steps back. A quiet screen with an invitation to sit down and
/// talk, what you might talk about, and one button for afterwards, always
/// there, with no timer and no way for the app to know.
class PauseStage extends StatelessWidget {
  const PauseStage({
    super.key,
    required this.topic,
    required this.env,
    required this.onDone,
    this.busy = false,
    this.notice,
  });

  /// The chosen topic's item, or null for "none".
  final ReviewItem? topic;
  final StageEnv env;
  final VoidCallback onDone;
  final bool busy;
  final String? notice;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    // What you might say first: the topic's own question when there is a
    // topic, then questions that fit any month.
    final generic = [
      l10n.monthlyTalkStarter1,
      l10n.monthlyTalkStarter2,
      l10n.monthlyTalkStarter3,
    ];
    final starters = [
      if (topic != null) topic!.followUp.text,
      ...generic.take(topic != null ? 2 : 3),
    ];
    final motion = context.motion;
    // The page settles: a transition out of the app.
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: motion.reduced ? 1 : 0, end: 1),
      duration: motion.durationMajor,
      curve: motion.curveShared,
      builder: (context, t, child) => Opacity(opacity: t, child: child),
      child: BabFrame(
        close: true,
        linkBelow: true,
        onExit: env.onExit,
        title: l10n.monthlyTitle,
        notice: notice,
        bottom: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AtButton(
              key: const ValueKey('monthly-talked'),
              label: l10n.monthlyPauseDone,
              kind: AtButtonKind.canvas,
              onPressed: busy ? null : _lightly(onDone),
            ),
            AtLink(
              l10n.monthlyPauseLater,
              key: const ValueKey('monthly-pause-later'),
              onPressed: env.onExit,
            ),
          ],
        ),
        children: [
          const SizedBox(height: 28),
          AtPaper(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 16),
            tapes: const [AtTapeSpec(AtHue.nar, left: 24)],
            over: [
              // The pair stands over the paper's corner when the page has
              // the room for it (it would be cut at the top of the page
              // otherwise).
              if (babRoomForArt(context, minHeight: 780))
                const Positioned(
                  right: 16,
                  top: -110,
                  child: BabScene(AtchaLove.earwhisper, height: 130),
                ),
            ],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AtEyebrow(l10n.monthlyPauseEyebrow, onPaper: true),
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 230),
                  child: Semantics(
                    header: true,
                    child: Text.rich(
                      atRich(
                        l10n.monthlyPauseTitle,
                        AtType.h3.copyWith(
                          color: at.ink,
                          fontSize: 26,
                          height: 31 / 26,
                        ),
                      ),
                      textScaler: AtchaType.displayScaler(context),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.monthlyPauseLead,
                  style: AtType.small.copyWith(color: at.ink2),
                ),
                const SizedBox(height: 8),
                Text(
                  topic == null
                      ? l10n.monthlyPauseNoTopic
                      : l10n.monthlyPauseTopic(topic!.topic),
                  style: AtType.small.copyWith(
                    color: topic == null ? at.ink2 : at.ink,
                    fontWeight: topic == null
                        ? FontWeight.w400
                        : FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 14),
                AtEyebrow(l10n.monthlyPauseStarters, onPaper: true),
                for (final s in starters)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      border: BabDashedBorder(at.ink.withValues(alpha: .14)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: AtIcon(
                            AtIcons.quote,
                            size: 18,
                            color: at.ink2,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            s,
                            style: AtType.lead.copyWith(
                              fontSize: 18,
                              height: 23 / 18,
                              color: at.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// After "Konuştuk": a small wish and a small intention, both optional, with
/// one switch for whether they go on the postcard.
class AfterTalkStage extends StatefulWidget {
  const AfterTalkStage({
    super.key,
    required this.env,
    required this.onContinue,
    this.initial = const {},
  });

  final StageEnv env;

  /// Called with the two lines (by item key) and whether they are shared.
  /// Throws when it cannot.
  final Future<void> Function(Map<String, String> lines, {required bool shared})
  onContinue;
  final Map<String, String> initial;

  @override
  State<AfterTalkStage> createState() => _AfterTalkStageState();
}

class _AfterTalkStageState extends State<AfterTalkStage> {
  late final _wish = TextEditingController(text: widget.initial['opn_12']);
  late final _offer = TextEditingController(text: widget.initial['opn_13']);
  bool _shared = true;
  bool _busy = false;
  String? _notice;

  @override
  void dispose() {
    _wish.dispose();
    _offer.dispose();
    super.dispose();
  }

  Future<void> _continue({required bool write}) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      await widget.onContinue(
        write ? {'opn_12': _wish.text, 'opn_13': _offer.text} : const {},
        shared: _shared,
      );
    } on Object catch (e) {
      if (mounted) setState(() => _notice = reviewFailureMessage(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _field(
    BuildContext context, {
    required Key fieldKey,
    required String label,
    required String hint,
    required TextEditingController controller,
    required int maxChars,
    required AtHue tape,
  }) {
    final at = context.at;
    final style = TextStyle(
      fontFamily: 'Fraunces',
      fontWeight: FontWeight.w300,
      fontSize: 19,
      height: 28 / 19,
      color: at.ink,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AtEyebrow(label),
        const SizedBox(height: 10),
        AtPaper(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 14),
          tapes: [AtTapeSpec(tape, left: 22, width: 64)],
          child: TextField(
            key: fieldKey,
            controller: controller,
            minLines: 2,
            maxLines: 4,
            maxLength: maxChars,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            cursorColor: at.ink,
            style: style,
            decoration: InputDecoration(
              isDense: true,
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.zero,
              counterText: '',
              hintText: hint,
              hintStyle: style.copyWith(
                color: at.ink3,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    return BabFrame(
      close: true,
      onExit: widget.env.onExit,
      title: l10n.monthlyTitle,
      notice: _notice,
      bottom: AtButton(
        key: const ValueKey('monthly-after-continue'),
        label: l10n.monthlyAfterContinue,
        kind: AtButtonKind.canvas,
        onPressed: _busy
            ? null
            : _lightly(() => unawaited(_continue(write: true))),
      ),
      children: [
        _headline(context, l10n.monthlyAfterTitle, size: 27, line: 33),
        const SizedBox(height: 10),
        Text(
          l10n.monthlyAfterLead,
          style: AtType.small.copyWith(color: at.ivory2),
        ),
        const SizedBox(height: 28),
        _field(
          context,
          fieldKey: const ValueKey('monthly-wish'),
          label: l10n.monthlyAfterWish,
          hint: l10n.monthlyAfterWishHint,
          controller: _wish,
          maxChars: 160,
          tape: AtHue.rose,
        ),
        const SizedBox(height: 28),
        _field(
          context,
          fieldKey: const ValueKey('monthly-offer'),
          label: l10n.monthlyAfterOffer,
          hint: l10n.monthlyAfterOfferHint,
          controller: _offer,
          maxChars: 160,
          tape: AtHue.cini,
        ),
        const SizedBox(height: 24),
        AtFelt(
          flat: true,
          radius: 18,
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.monthlyAfterShare,
                      style: AtType.rowTitle.copyWith(
                        fontSize: 14,
                        color: at.ivory,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.monthlyAfterShareHint,
                      style: AtType.cap.copyWith(color: at.ivory2),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              AtSwitch(
                key: const ValueKey('monthly-share'),
                value: _shared,
                hue: AtHue.nar,
                semanticLabel: l10n.monthlyAfterShare,
                onChanged: (v) => setState(() => _shared = v),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
