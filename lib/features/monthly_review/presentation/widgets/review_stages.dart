import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../domain/review_items.dart';
import '../../domain/review_models.dart';
import '../../domain/review_reveal.dart';
import '../../domain/review_stage.dart';
import '../../domain/tr_month.dart';
import 'review_path.dart';
import 'stage_env.dart';
import 'step_composers.dart';
import 'why_sheet.dart';

/// A bottom action area: a primary button and, under it, a quiet one.
class _Actions extends StatelessWidget {
  const _Actions({required this.primary, this.secondary, this.hint});

  final Widget primary;
  final Widget? secondary;
  final String? hint;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      primary,
      if (hint != null) ...[
        const SizedBox(height: AtchaSpace.sm),
        Text(
          hint!,
          textAlign: TextAlign.center,
          style: context.type.footnote.copyWith(
            color: context.colors.textTertiary,
          ),
        ),
      ],
      if (secondary != null) ...[
        const SizedBox(height: AtchaSpace.xs),
        Center(child: secondary),
      ],
    ],
  );
}

Widget _serifTitle(BuildContext context, String text, {TextAlign? align}) =>
    Semantics(
      header: true,
      child: Text(
        text,
        textAlign: align,
        style: context.type.pageTitle.copyWith(
          color: context.colors.textPrimary,
        ),
        textScaler: AtchaType.displayScaler(context),
      ),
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
    final colors = context.colors;
    final type = context.type;
    return AtchaPage(
      exit: AtchaPageExit.close,
      onExit: env.onExit,
      notice: notice,
      bottom: _Actions(
        primary: AtchaButton.primary(
          key: const ValueKey('monthly-start'),
          label: l10n.monthlyIntroStart,
          loading: busy,
          haptic: AtchaHaptic.light,
          onPressed: busy ? null : onStart,
        ),
        secondary: AtchaButton.tertiary(
          key: const ValueKey('monthly-later'),
          label: l10n.monthlyIntroLater,
          onPressed: env.onExit,
        ),
      ),
      children: [
        const ReviewPath(stage: ReviewStage.intro),
        const SizedBox(height: AtchaSpace.xl),
        const Center(child: LoveFigure(AtchaLove.forehead, height: 210)),
        const SizedBox(height: AtchaSpace.xl),
        _serifTitle(
          context,
          l10n.monthlyIntroTitle(TrMonth.of1(month.month).name),
          align: TextAlign.center,
        ),
        const SizedBox(height: AtchaSpace.md),
        Text(
          l10n.monthlyIntroBody,
          textAlign: TextAlign.center,
          style: type.body.copyWith(color: colors.textSecondary),
        ),
        if (openUntil != null) ...[
          const SizedBox(height: AtchaSpace.md),
          Text(
            l10n.monthlyIntroOpenUntil(TrMonth.dayTo(openUntil!)),
            textAlign: TextAlign.center,
            style: type.footnote.copyWith(color: colors.textTertiary),
          ),
        ],
        const SizedBox(height: AtchaSpace.lg),
        Center(
          child: AtchaButton.tertiary(
            key: const ValueKey('monthly-why'),
            label: l10n.monthlyIntroWhy,
            icon: AtchaIcons.info,
            onPressed: () => unawaited(showReviewWhy(context)),
          ),
        ),
      ],
    );
  }
}

/// The private steps, one at a time. Owns the step it is on so the path
/// above stays in place and only the question changes.
class StepStage extends StatefulWidget {
  const StepStage({
    super.key,
    required this.items,
    required this.draft,
    required this.startIndex,
    required this.env,
    required this.onCommit,
    required this.onFinish,
  });

  final List<ReviewItem> items;
  final Map<String, ReviewAnswer> draft;
  final int startIndex;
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
    return AtchaPage(
      exit: _index == 0 ? AtchaPageExit.close : AtchaPageExit.back,
      onExit: _back,
      notice: _notice,
      bottom: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => _Actions(
          primary: AtchaButton.primary(
            key: const ValueKey('monthly-next'),
            label: _isLast ? l10n.monthlySend : l10n.monthlyNext,
            loading: _busy,
            haptic: AtchaHaptic.light,
            onPressed: _answered(item) && !_busy
                ? () => _advance(skip: false)
                : null,
          ),
          secondary: AtchaButton.tertiary(
            key: const ValueKey('monthly-skip'),
            label: l10n.monthlySkip,
            onPressed: _busy ? null : () => _advance(skip: true),
          ),
        ),
      ),
      children: [
        ReviewPath(
          stage: ReviewStage.answering,
          step: _index,
          steps: widget.items.length,
        ),
        const SizedBox(height: AtchaSpace.xl),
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
    final colors = context.colors;
    final type = context.type;
    final starters = [
      l10n.monthlyStarter1,
      l10n.monthlyStarter2,
      l10n.monthlyStarter3,
      l10n.monthlyStarter4,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Eyebrow(item.construct.label, color: colors.textSecondary),
        const SizedBox(height: AtchaSpace.sm),
        Semantics(
          header: true,
          child: Text(
            item.prompt,
            style: type.question.copyWith(color: colors.textPrimary),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        if (item.isHeart) ...[
          const SizedBox(height: AtchaSpace.sm),
          Text(
            l10n.monthlyHeartHint,
            style: type.subhead.copyWith(color: colors.textSecondary),
          ),
        ],
        const SizedBox(height: AtchaSpace.xl),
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
            hint: item.modality == ReviewModality.word
                ? l10n.monthlyWordHint
                : l10n.monthlyTextHint,
          ),
        },
        if (item.key == 'apr_03') ...[
          const SizedBox(height: AtchaSpace.lg),
          Text(
            l10n.monthlyStartersLabel,
            style: type.footnote.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: AtchaSpace.sm),
          Wrap(
            spacing: AtchaSpace.sm,
            runSpacing: AtchaSpace.sm,
            children: [
              for (final s in starters)
                AtchaChip(
                  label: s,
                  selected: false,
                  onPressed: () => onStarter(s),
                ),
            ],
          ),
        ],
        const SizedBox(height: AtchaSpace.xl),
        Wrap(
          spacing: AtchaSpace.sm,
          runSpacing: AtchaSpace.sm,
          children: [
            if (item.isPosition)
              AtchaChip(
                key: const ValueKey('monthly-star'),
                label: l10n.monthlyStarLabel,
                icon: AtchaIcons.star,
                selected: starred,
                onPressed: onStar,
              ),
            AtchaChip(
              key: const ValueKey('monthly-private'),
              label: l10n.monthlyPrivateLabel,
              icon: AtchaIcons.lock,
              selected: private,
              onPressed: onPrivate,
            ),
          ],
        ),
        if (private) ...[
          const SizedBox(height: AtchaSpace.sm),
          Text(
            l10n.monthlyPrivateHint,
            style: type.footnote.copyWith(color: colors.textTertiary),
          ),
        ],
        const SizedBox(height: AtchaSpace.md),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AtchaButton.tertiary(
            key: const ValueKey('monthly-step-why'),
            label: l10n.monthlyWhyTitle,
            icon: AtchaIcons.info,
            onPressed: () => unawaited(showReviewWhy(context, item: item)),
          ),
        ),
      ],
    );
  }
}

/// Sealed in an envelope until the partner has finished. Their progress is
/// information, a quiet breathing ring and a count of steps passed, never a
/// nudge: nothing here asks you to do anything.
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
    final colors = context.colors;
    final type = context.type;
    final partner = env.partnerOr(l10n.partnerFallbackName);
    final passed = partnerProgress ?? 0;
    return AtchaPage(
      exit: AtchaPageExit.close,
      onExit: env.onExit,
      onRefresh: onRefresh,
      bottom: AtchaButton.tertiary(
        key: const ValueKey('monthly-wait-later'),
        label: l10n.monthlyWaitLater,
        onPressed: env.onExit,
      ),
      children: [
        const ReviewPath(stage: ReviewStage.waiting),
        const SizedBox(height: AtchaSpace.x2l),
        const Center(child: LoveFigure(AtchaLove.backrest, height: 150)),
        const SizedBox(height: AtchaSpace.xl),
        _serifTitle(context, l10n.monthlyWaitTitle, align: TextAlign.center),
        const SizedBox(height: AtchaSpace.md),
        Text(
          l10n.monthlyWaitBody(partner),
          textAlign: TextAlign.center,
          style: type.body.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AtchaSpace.xl),
        GlassSurface(
          padding: const EdgeInsets.symmetric(
            horizontal: AtchaSpace.lg,
            vertical: AtchaSpace.md,
          ),
          child: Row(
            children: [
              Avatar(
                initial: env.partnerName,
                role: AvatarRole.partner,
                image: env.partnerImage,
                size: 36,
                waiting: passed == 0,
                breathe: passed == 0,
              ),
              const SizedBox(width: AtchaSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      passed > 0
                          ? l10n.monthlyWaitPartner(partner)
                          : l10n.monthlyWaitPrivate,
                      style: type.bodyStrong.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    if (passed > 0) ...[
                      const SizedBox(height: AtchaSpace.xxs),
                      Text(
                        l10n.monthlyWaitSteps(passed.clamp(0, total), total),
                        style: type.footnote.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                AtchaIcons.lock,
                size: AtchaIcons.scaled(context, 18),
                color: colors.textTertiary,
              ),
            ],
          ),
        ),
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
    final colors = context.colors;
    final type = context.type;
    final empty = widget.suggestions.isEmpty;
    return AtchaPage(
      onExit: widget.onBack,
      notice: _notice,
      bottom: _Actions(
        primary: empty
            ? AtchaButton.primary(
                key: const ValueKey('monthly-topic-continue'),
                label: l10n.monthlyTopicContinue,
                loading: _busy,
                onPressed: _busy ? null : () => _choose('none'),
              )
            : AtchaButton.primary(
                key: const ValueKey('monthly-topic-confirm'),
                label: l10n.monthlyTopicConfirm,
                loading: _busy,
                haptic: AtchaHaptic.light,
                onPressed: _selected == null || _busy
                    ? null
                    : () => _choose(_selected!),
              ),
        secondary: empty
            ? null
            : AtchaButton.tertiary(
                key: const ValueKey('monthly-topic-none'),
                label: l10n.monthlyTopicNone,
                onPressed: _busy ? null : () => _choose('none'),
              ),
      ),
      children: [
        const ReviewPath(stage: ReviewStage.topic),
        const SizedBox(height: AtchaSpace.xl),
        Eyebrow(l10n.monthlyTopicEyebrow, color: colors.textSecondary),
        const SizedBox(height: AtchaSpace.sm),
        Semantics(
          header: true,
          child: Text(
            l10n.monthlyTopicTitle,
            style: type.question.copyWith(color: colors.textPrimary),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        const SizedBox(height: AtchaSpace.sm),
        Text(
          empty ? l10n.monthlyTopicEmpty : l10n.monthlyTopicLead,
          style: type.subhead.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AtchaSpace.xl),
        for (final (i, s) in widget.suggestions.indexed) ...[
          if (i > 0) const SizedBox(height: AtchaSpace.md),
          _TopicOption(
            key: ValueKey('monthly-topic-${s.key}'),
            suggestion: s,
            reason: _reason(context, s.reason),
            selected: _selected == s.key,
            onPressed: () => setState(() => _selected = s.key),
          ),
        ],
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
    final colors = context.colors;
    final type = context.type;
    final item = suggestion.item;
    final (_, hue) = topicMedal(item.medal);
    final tone = colors.hue(hue);
    return Semantics(
      selected: selected,
      child: PaperCard(
        onPressed: onPressed,
        semanticLabel: '${item.topic}. $reason',
        padding: const EdgeInsets.all(AtchaSpace.lg),
        child: Builder(
          builder: (context) => Row(
            children: [
              TopicMedal(item.medal, size: 52),
              const SizedBox(width: AtchaSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.topic,
                      style: type.sectionTitle.copyWith(
                        color: context.ink,
                        fontSize: 19,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: AtchaSpace.xxs),
                    Text(
                      reason,
                      style: type.footnote.copyWith(
                        color: context.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AtchaSpace.sm),
              AnimatedContainer(
                duration: context.motion.durationSmall,
                curve: context.motion.curveExpressive,
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? tone.deepInk : Colors.transparent,
                  border: Border.all(
                    color: selected ? tone.deepInk : context.inkTertiary,
                    width: 1.6,
                  ),
                ),
                child: selected
                    ? Icon(AtchaIcons.check, size: 16, color: colors.paper)
                    : null,
              ),
            ],
          ),
        ),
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
    final colors = context.colors;
    final type = context.type;
    final motion = context.motion;
    final starters = [
      if (topic != null) topic!.followUp.text,
      l10n.monthlyStarterPraise,
      l10n.monthlyStarterWish,
    ];
    // The path fades away and the page settles: a transition out of the app.
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: motion.reduced ? 1 : 0, end: 1),
      duration: motion.durationMajor,
      curve: motion.curveShared,
      builder: (context, t, child) => Opacity(opacity: t, child: child),
      child: AtchaPage(
        exit: AtchaPageExit.close,
        onExit: env.onExit,
        notice: notice,
        backdrop: AtchaBackdropVariant.stage,
        bottom: _Actions(
          primary: AtchaButton.primary(
            key: const ValueKey('monthly-talked'),
            label: l10n.monthlyPauseDone,
            loading: busy,
            haptic: AtchaHaptic.light,
            onPressed: busy ? null : onDone,
          ),
          hint: l10n.monthlyPauseHint,
          secondary: AtchaButton.tertiary(
            key: const ValueKey('monthly-pause-later'),
            label: l10n.monthlyPauseLater,
            onPressed: env.onExit,
          ),
        ),
        children: [
          const SizedBox(height: AtchaSpace.md),
          const Center(child: LoveFigure(AtchaLove.earwhisper, height: 132)),
          const SizedBox(height: AtchaSpace.lg),
          Eyebrow(l10n.monthlyPauseEyebrow, color: colors.textSecondary),
          const SizedBox(height: AtchaSpace.sm),
          _serifTitle(context, l10n.monthlyPauseTitle),
          const SizedBox(height: AtchaSpace.md),
          Text(
            l10n.monthlyPauseLead,
            style: type.body.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: AtchaSpace.md),
          Text(
            topic == null
                ? l10n.monthlyPauseNoTopic
                : l10n.monthlyPauseTopic(topic!.topic),
            style: type.bodyStrong.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: AtchaSpace.xl),
          PaperCard(
            padding: const EdgeInsets.fromLTRB(
              AtchaSpace.xl,
              AtchaSpace.lg,
              AtchaSpace.xl,
              AtchaSpace.sm,
            ),
            child: Builder(
              builder: (context) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Eyebrow(
                    l10n.monthlyPauseStarters,
                    color: context.inkSecondary,
                  ),
                  const SizedBox(height: AtchaSpace.sm),
                  for (final (i, s) in starters.indexed)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: AtchaSpace.md,
                      ),
                      decoration: BoxDecoration(
                        border: i == starters.length - 1
                            ? null
                            : Border(
                                bottom: BorderSide(
                                  color: context.ink.withValues(alpha: 0.12),
                                ),
                              ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Icon(
                              AtchaIcons.quote,
                              size: AtchaIcons.scaled(context, 16),
                              color: context.inkSecondary,
                            ),
                          ),
                          const SizedBox(width: AtchaSpace.md),
                          Expanded(
                            child: Text(
                              s,
                              style: type.questionCompact.copyWith(
                                color: context.ink,
                                fontSize: 17,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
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
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        label,
        style: context.type.subhead.copyWith(
          color: context.colors.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: AtchaSpace.sm),
      PaperCard(
        padding: const EdgeInsets.symmetric(
          horizontal: AtchaSpace.xl,
          vertical: AtchaSpace.md,
        ),
        child: Builder(
          builder: (context) => TextField(
            key: fieldKey,
            controller: controller,
            minLines: 2,
            maxLines: 4,
            maxLength: maxChars,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            cursorColor: context.colors.roseDeep,
            style: context.type.questionCompact.copyWith(
              color: context.ink,
              fontSize: 18,
              height: 1.4,
            ),
            decoration: atchaBareInputDecoration(context, hint: hint).copyWith(
              hintStyle: context.type.questionCompact.copyWith(
                color: context.inkTertiary,
                fontSize: 17,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    return AtchaPage(
      exit: AtchaPageExit.close,
      onExit: widget.env.onExit,
      notice: _notice,
      bottom: _Actions(
        primary: AtchaButton.primary(
          key: const ValueKey('monthly-after-continue'),
          label: l10n.monthlyAfterContinue,
          loading: _busy,
          haptic: AtchaHaptic.light,
          onPressed: _busy ? null : () => _continue(write: true),
        ),
      ),
      children: [
        const ReviewPath(stage: ReviewStage.afterTalk),
        const SizedBox(height: AtchaSpace.xl),
        _serifTitle(context, l10n.monthlyAfterTitle),
        const SizedBox(height: AtchaSpace.sm),
        Text(
          l10n.monthlyAfterLead,
          style: type.body.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AtchaSpace.xl),
        _field(
          context,
          fieldKey: const ValueKey('monthly-wish'),
          label: l10n.monthlyAfterWish,
          hint: l10n.monthlyAfterWishHint,
          controller: _wish,
          maxChars: 160,
        ),
        const SizedBox(height: AtchaSpace.xl),
        _field(
          context,
          fieldKey: const ValueKey('monthly-offer'),
          label: l10n.monthlyAfterOffer,
          hint: l10n.monthlyAfterOfferHint,
          controller: _offer,
          maxChars: 160,
        ),
        const SizedBox(height: AtchaSpace.xl),
        AtchaSwitchTile(
          key: const ValueKey('monthly-share'),
          title: l10n.monthlyAfterShare,
          subtitle: l10n.monthlyAfterShareHint,
          value: _shared,
          onChanged: (v) => setState(() => _shared = v),
        ),
      ],
    );
  }
}
