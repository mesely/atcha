import 'package:flutter/material.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../domain/milestones.dart';

/// The top of Biz, set from the left like the page's "Biz" above it: the
/// two of you in the serif ("Defne & Kerem", the "&" in italic) and how long
/// your story is as the page's one big numeral, with the pair dancing in
/// their arch beside them (under them at large text). Without a partner it is
/// your name alone, no count and no pair: the invitation below stands in for
/// them.
class BizHero extends StatelessWidget {
  const BizHero({
    super.key,
    required this.yourName,
    required this.clock,
    this.partnerName,
    this.nickname,
  });

  final String yourName;
  final String? partnerName;

  /// The couple's own name for themselves ("Bizim için"), when they chose
  /// one: it takes the place of the two names.
  final String? nickname;
  final CoupleClock clock;

  /// The arch beside the words.
  static const double _archWidth = 150;
  static const double _archHeight = 184;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final partner = partnerName;
    final dayNumber = clock.dayNumber;
    final title = AtType.h2.copyWith(color: at.ivory);
    final nick = nickname?.trim();
    final Widget names;
    if (nick != null && nick.isNotEmpty) {
      names = Text(nick, style: title);
    } else if (partner != null && partner.isNotEmpty && yourName.isNotEmpty) {
      names = Text.rich(
        atRich(l10n.bizCoupleNames(yourName, partner), title),
        semanticsLabel: l10n.usCoupleNames(yourName, partner),
      );
    } else {
      names = Text(yourName.isEmpty ? l10n.navUs : yourName, style: title);
    }
    final big = MediaQuery.textScalerOf(context).scale(14) / 14 > 1.35;
    return LayoutBuilder(
      builder: (context, c) {
        final beside = partner != null && !big && c.maxWidth >= 300;
        final words = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(header: true, child: names),
            if (dayNumber != null) ...[
              SizedBox(height: beside ? 10 : 6),
              _DayCount(days: dayNumber, stacked: beside || big),
            ],
          ],
        );
        if (beside) {
          // The big numeral stands on the arch's floor; without one (the
          // first day: two names and "İlk gününüz") the words hang from the
          // arch's top, right under "Biz", and leave no hole above them.
          final counted = dayNumber != null && dayNumber > 1;
          return Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              crossAxisAlignment: counted
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: counted
                        ? const EdgeInsets.only(bottom: 10)
                        : const EdgeInsets.only(top: 6),
                    child: words,
                  ),
                ),
                const SizedBox(width: 16),
                const _DanceStage(width: _archWidth, height: _archHeight),
              ],
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            words,
            if (partner != null) ...[
              const SizedBox(height: 14),
              _DanceStage(
                width: (c.maxWidth - 140).clamp(150.0, 202.0),
                height: 190,
              ),
            ],
          ],
        );
      },
    );
  }
}

/// "412  gündür birlikte": the numeral and its two quiet lines ("İlk
/// gününüz" alone on the first day).
class _DayCount extends StatelessWidget {
  const _DayCount({required this.days, this.stacked = false});

  final int days;

  /// The label under the numeral (beside the arch, or at large text, where
  /// the two lines would break inside a word beside it).
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    // The first day is words, not a count of one.
    if (days <= 1) {
      return Text(
        l10n.usFirstDay,
        key: const ValueKey('biz-day-count'),
        style: AtType.lead.copyWith(
          fontSize: 24,
          height: 30 / 24,
          color: at.ivory2,
        ),
        textScaler: AtchaType.displayScaler(context),
      );
    }
    final numeral = Flexible(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '$days',
          style: AtType.numXl.copyWith(
            fontSize: 64,
            height: 60 / 64,
            letterSpacing: -1.28,
            color: at.ivory,
          ),
          textScaler: AtchaType.heroNumeralScaler(context),
        ),
      ),
    );
    final label = Text(
      l10n.usDaysTogetherLabel(days),
      style: AtType.small.copyWith(color: at.ivory2),
    );
    return Semantics(
      label: l10n.usDaysTogetherSemantics(days),
      excludeSemantics: true,
      child: stacked
          ? Column(
              key: const ValueKey('biz-day-count'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [numeral]),
                const SizedBox(height: 2),
                label,
              ],
            )
          : Row(
              key: const ValueKey('biz-day-count'),
              children: [
                numeral,
                const SizedBox(width: 10),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 90),
                  child: label,
                ),
              ],
            ),
    );
  }
}

/// The pair's own arch: a nar wall, a soft shade under their feet and Hilo &
/// Selo in it, in a scene that is different every time.
class _DanceStage extends StatelessWidget {
  const _DanceStage({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final scene = height * 160 / 190;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: AtStage(
          arch: true,
          wall: at.hue(AtHue.nar).felt,
          floor: const Color(0x59000000),
          softFloor: true,
          width: width,
          height: height,
          sceneHeightFactor: scene / height,
          // Whichever scene the decorations rolled: they dance, or sit, or
          // walk, in their arch (and a wide one is shrunk to fit it).
          scene: LoveInStage(LoveSpot.us, height: scene, width: width - 24),
        ),
      ),
    );
  }
}
