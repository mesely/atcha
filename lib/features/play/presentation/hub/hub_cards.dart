import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../../guides/domain/guide.dart';
import '../../../guides/presentation/journey_meta.dart';
import '../../../premium/presentation/widgets/atcha_plus_pill.dart';
import '../play_format.dart';
import 'atolye_looks.dart';
import 'play_visuals.dart';

/// A journey as a paper of the board (`kesfet-dates`): what it is about as
/// the eyebrow (TEŞEKKÜR, RİTÜEL), its name in the serif, a paper-cut object
/// stuck on its corner, and its two facts in the same two slots on every card
/// whatever the words: how long (a chip with a clock) and how many steps.
/// Where the couple is stays apart, under them, and only when there is
/// something to say.
class GuideCard extends StatelessWidget {
  const GuideCard({
    super.key,
    required this.guide,
    required this.onPressed,
    this.progress,
  });

  final GuideSummary guide;
  final VoidCallback onPressed;

  /// Where the couple is while a session of this journey is open.
  final JourneyProgress? progress;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final title = localized(context, guide.title);
    final category = guideCategoryLabel(l10n, guide.category);
    final active = guide.activeSessionId != null;
    final open = progress ?? const JourneyProgress(done: 0, total: 0);
    final done = !active && guide.completedCount > 0;
    final locked = guide.locked && !active;
    final state = JourneyMeta.stateLabel(
      l10n,
      progress: active ? open : null,
      done: done,
      locked: locked,
    );
    final (object, hue) = journeyLook(guide.category);
    return AtPaper(
      onPressed: onPressed,
      semanticLabel: [
        category,
        title,
        l10n.guideMinutes(guide.minutes),
        l10n.guideStepCount(guide.stepCount),
        ?state,
      ].join(', '),
      padding: const EdgeInsets.all(18),
      over: [
        Positioned(
          right: -6,
          top: -18,
          child: AtSticker(tilt: 4, child: AtObject(object, hue, size: 62)),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 44),
            child: AtEyebrow(category, onPaper: true),
          ),
          const SizedBox(height: 8),
          // Two lines are always kept for the name, so a short name ("Beş yıl
          // sonra biz") does not make a smaller card than a long one.
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: AtchaType.displayScaler(context).scale(26) * 2,
            ),
            child: Text(
              title,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: AtType.lead.copyWith(
                fontSize: 21,
                height: 26 / 21,
                color: at.ink,
              ),
              textScaler: AtchaType.displayScaler(context),
            ),
          ),
          const SizedBox(height: 12),
          JourneyChips(minutes: guide.minutes, steps: guide.stepCount),
          // The state's line keeps its place whether or not there is anything
          // to say, so every card is the same height.
          const SizedBox(height: 10),
          SizedBox(
            height: 20,
            child: locked || active || done
                ? _JourneyState(
                    progress: active ? open : null,
                    done: done,
                    locked: locked,
                    hue: hue,
                  )
                : null,
          ),
        ],
      ),
    );
  }
}

/// Two facts of a journey as chips in fixed slots: how long (with the clock)
/// and how many steps. Each slot is as wide as its widest plausible words
/// ("88 dk", "88 adım"), so the second begins at the same place on every card;
/// when large text leaves too little room the slots go under one another.
class JourneyChips extends StatelessWidget {
  const JourneyChips({super.key, required this.minutes, required this.steps});

  final int minutes;
  final int steps;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      children: [
        _FactChip(
          icon: AtIcons.clock,
          text: l10n.guideMinutes(minutes),
          sample: l10n.guideMinutes(88),
        ),
        _FactChip(
          text: l10n.guideStepCount(steps),
          sample: l10n.guideStepCount(88),
        ),
      ],
    );
  }
}

class _FactChip extends StatelessWidget {
  const _FactChip({required this.text, required this.sample, this.icon});

  final String text;
  final String sample;
  final String? icon;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final style = AtType.cap.copyWith(
      color: at.ink,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    double measure(String s) {
      final p = TextPainter(
        text: TextSpan(text: s, style: style),
        textDirection: TextDirection.ltr,
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      final w = p.width;
      p.dispose();
      return w;
    }

    final inner =
        (icon == null ? 0 : 22) + math.max(measure(sample), measure(text));
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: Container(
        height: 30,
        width: inner + (icon == null ? 28 : 24),
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          color: at.ink.withValues(alpha: .06),
          shape: StadiumBorder(
            side: BorderSide(color: at.ink.withValues(alpha: .2), width: 1.2),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              AtIcon(icon!, size: 16, color: at.ink2),
              const SizedBox(width: 6),
            ],
            Text(text, maxLines: 1, softWrap: false, style: style),
          ],
        ),
      ),
    );
  }
}

/// Where the couple is in a journey: a dot in its hue and the words, a check
/// when it was finished, the Atcha+ pill when it is locked.
class _JourneyState extends StatelessWidget {
  const _JourneyState({
    required this.done,
    required this.locked,
    required this.hue,
    this.progress,
  });

  final JourneyProgress? progress;
  final bool done;
  final bool locked;
  final AtHue hue;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    if (locked) return const AtchaPlusPill(dense: true, onPaper: true);
    final style = AtType.cap.copyWith(color: at.ink2);
    final p = progress;
    if (p != null) {
      final counts = p.known ? l10n.journeyProgress(p.done, p.total) : null;
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: at.hue(hue).deep,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              [l10n.guideInProgressBadge, ?counts].join(' '),
              style: style.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AtIcon(AtIcons.check, size: 16, color: at.ink2),
        const SizedBox(width: 6),
        Text(l10n.guideCompletedBadge, style: style),
      ],
    );
  }
}

/// What every Keşfet tile wears: a flat tonal block (a functional surface),
/// no gradient, no hairline.
BoxDecoration exploreTileDecoration(
  AtchaFamilyWorld world, {
  required bool highlighted,
}) => BoxDecoration(
  borderRadius: AtchaRadius.mdAll,
  color: Color.lerp(world.deep, world.ink, highlighted ? 0.14 : 0.04),
);

/// Kept so call sites stay valid: tiles carry no sheen any more.
class ExploreTileSheen extends StatelessWidget {
  const ExploreTileSheen({super.key, required this.world});

  final AtchaFamilyWorld world;

  @override
  Widget build(BuildContext context) => const Positioned(
    left: 0,
    top: 0,
    width: 0,
    height: 0,
    child: SizedBox.shrink(),
  );
}
