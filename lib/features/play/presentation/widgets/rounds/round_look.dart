import 'package:flutter/widgets.dart';

import '../../../../../design/art/art.dart';
import '../../../../../design/design.dart';
import '../../../../question/domain/activity_item.dart';

/// The interaction grammar a round uses. Each family has its own; an
/// unknown family (a newer server) falls back by mode and format.
enum RoundGrammar {
  /// Two opposed halves stacked around a "ya da" medallion.
  wouldYouRather,

  /// A quick-fire split screen: tap or swipe a half, it moves on.
  thisOrThat,

  /// Your answer on ivory paper, then your guess of your partner's on rose.
  predict,

  /// The two of you, avatar-led: pick a person.
  whoMore,

  /// A statement on paper, a red and a green flag.
  flags,

  /// A short story on a page, choices as paths you'd take.
  scenario,

  /// Guess first (mist), then your own answer; a meter, a grid, an index card.
  guess,
}

/// Everything a round screen needs to look like its family: the grammar,
/// the family world's ink, its 3D object.
@immutable
class RoundLook {
  const RoundLook({
    required this.grammar,
    required this.family,
    required this.gameTypeId,
  });

  /// The look of [gameTypeId]; [mode] and [format] pick a grammar for a
  /// family this build doesn't know.
  factory RoundLook.of(
    String gameTypeId, {
    CompareMode mode = CompareMode.match,
    AnswerFormat? format,
  }) {
    final family = AtchaFamily.fromKey(gameTypeId);
    final grammar = switch (family) {
      AtchaFamily.predict => RoundGrammar.predict,
      AtchaFamily.whoMore => RoundGrammar.whoMore,
      AtchaFamily.wouldYouRather => RoundGrammar.wouldYouRather,
      AtchaFamily.thisOrThat => RoundGrammar.thisOrThat,
      AtchaFamily.whatWouldYouDo => RoundGrammar.scenario,
      AtchaFamily.redGreen => RoundGrammar.flags,
      AtchaFamily.guess => RoundGrammar.guess,
      AtchaFamily.guides || null => switch ((mode, format)) {
        (CompareMode.predict, _) => RoundGrammar.predict,
        (CompareMode.who, _) || (_, AnswerFormat.who) => RoundGrammar.whoMore,
        (_, AnswerFormat.binary) => RoundGrammar.wouldYouRather,
        _ => RoundGrammar.scenario,
      },
    };
    return RoundLook(
      grammar: grammar,
      family:
          family ??
          switch (grammar) {
            RoundGrammar.predict => AtchaFamily.predict,
            RoundGrammar.whoMore => AtchaFamily.whoMore,
            RoundGrammar.wouldYouRather => AtchaFamily.wouldYouRather,
            RoundGrammar.thisOrThat => AtchaFamily.thisOrThat,
            RoundGrammar.scenario => AtchaFamily.whatWouldYouDo,
            RoundGrammar.flags => AtchaFamily.redGreen,
            RoundGrammar.guess => AtchaFamily.guess,
          },
      gameTypeId: gameTypeId,
    );
  }

  final RoundGrammar grammar;
  final AtchaFamily family;
  final String gameTypeId;

  /// The family's 3D object (crystal ball, balance scale, compass…).
  AtchaObject get object => AtchaObject.forGameType(gameTypeId);

  /// The family world: ink for accents, deep for tiles.
  AtchaFamilyWorld world(BuildContext context) => context.colors.family(family);

  /// Guess plays your guess before your own answer.
  bool get guessFirst => grammar == RoundGrammar.guess;

  /// This or That moves on by itself once you pick.
  bool get quickFire => grammar == RoundGrammar.thisOrThat;
}

/// Which half of a prediction item is on screen.
enum RoundStep {
  /// Your own answer (ivory, you).
  answer,

  /// Your guess of your partner's answer (rose, them).
  guess,
}

/// The order of steps for [item] in a round that looks like [look].
List<RoundStep> roundSteps(RoundLook look, ActivityItem item) {
  if (item.mode != CompareMode.predict) return const [RoundStep.answer];
  return look.guessFirst
      ? const [RoundStep.guess, RoundStep.answer]
      : const [RoundStep.answer, RoundStep.guess];
}
