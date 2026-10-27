import 'package:flutter/material.dart';

import '../../../../app/top_actions.dart';
import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../domain/milestones.dart';

/// The top row of Biz (the board's `spread`): "Biz" as an eyebrow on the
/// left, the round settings button on the right.
class BizTabHeader extends StatelessWidget {
  const BizTabHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Semantics(header: true, child: AtEyebrow(context.l10n.navUs)),
          const SettingsTopButton(),
        ],
      ),
    );
  }
}

/// The top of Biz: the two of you in the serif ("Defne & Kerem", the "&" in
/// italic), how long your story is as the page's one big numeral, and the
/// pair dancing in their arch. Without a partner it is your name alone, no
/// count and no pair: the invitation below stands in for them.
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
      names = Text(nick, textAlign: TextAlign.center, style: title);
    } else if (partner != null && partner.isNotEmpty && yourName.isNotEmpty) {
      names = Text.rich(
        atRich(l10n.bizCoupleNames(yourName, partner), title),
        textAlign: TextAlign.center,
        semanticsLabel: l10n.usCoupleNames(yourName, partner),
      );
    } else {
      names = Text(
        yourName.isEmpty ? l10n.navUs : yourName,
        textAlign: TextAlign.center,
        style: title,
      );
    }
    return Column(
      children: [
        const SizedBox(height: 4),
        Semantics(header: true, child: names),
        if (dayNumber != null) ...[
          const SizedBox(height: 6),
          _DayCount(days: dayNumber),
        ],
        if (partner != null) ...[
          const SizedBox(height: 12),
          const _DanceStage(),
        ],
      ],
    );
  }
}

/// "412  gündür birlikte": the numeral and its two quiet lines.
class _DayCount extends StatelessWidget {
  const _DayCount({required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    // At large text the two lines would break inside a word beside the
    // numeral: the label goes under it instead.
    final stacked = MediaQuery.textScalerOf(context).scale(14) / 14 > 1.35;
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
      textAlign: stacked ? TextAlign.center : TextAlign.start,
      style: AtType.small.copyWith(color: at.ivory2),
    );
    return Semantics(
      label: l10n.usDaysTogetherSemantics(days),
      excludeSemantics: true,
      child: stacked
          ? Column(
              key: const ValueKey('biz-day-count'),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [numeral],
                ),
                const SizedBox(height: 4),
                label,
              ],
            )
          : Row(
              key: const ValueKey('biz-day-count'),
              mainAxisAlignment: MainAxisAlignment.center,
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

/// The pair's own arch: a nar wall, a floor and Hilo & Selo dancing in it.
class _DanceStage extends StatelessWidget {
  const _DanceStage();

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final wide = MediaQuery.sizeOf(context).width;
    // 70 pt of air each side on a phone (the board); never wider than the
    // board's 202 pt arch.
    final width = (wide - 48 - 140).clamp(150.0, 202.0);
    return Center(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: AtStage(
            arch: true,
            wall: at.hue(AtHue.nar).felt,
            floor: const Color(0x33000000),
            width: width,
            height: 190,
            sceneHeightFactor: 160 / 190,
            scene: Image.asset(
              AtchaLove.dance.asset,
              height: 160,
              excludeFromSemantics: true,
            ),
          ),
        ),
      ),
    );
  }
}
