import 'package:flutter/widgets.dart';

import '../../../../../design/design.dart';
import '../../../../question/domain/activity_item.dart';
import '../../hub/atolye_looks.dart';

/// The interaction grammar a round uses. Each family has its own; an
/// unknown family (a newer server) falls back by mode and format.
enum RoundGrammar {
  /// Two opposed halves stacked around a "ya da" medallion.
  wouldYouRather,

  /// A quick-fire split screen: tap or swipe a half, it moves on.
  thisOrThat,

  /// Your answer about yourself on ivory paper (the self-answer quiz).
  predict,

  /// The two of you, avatar-led: pick a person.
  whoMore,

  /// A statement on paper, a red and a green flag.
  flags,

  /// A short story on a page, choices as paths you'd take.
  scenario,

  /// A meter, a grid, an index card: Bizim Quizimiz, and the retired 1.0.5
  /// family whose rounds stay readable in history.
  guess,

  /// Merdiven: the options climb your own ladder, the first one you tap on
  /// the top rung.
  ladder,

  /// Fark Ettim: hearts for what you noticed in the other, with their face
  /// on the question.
  hearts,
}

/// Everything a round screen needs to look like its family: the grammar and
/// the family's hue (its tile on Keşfet: the tape on the question, the fill of
/// the choice you made).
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
    final grammar = switch (gameTypeId) {
      // 1.4: the two warm-ups that were written are a ladder and hearts.
      'merdiven' => RoundGrammar.ladder,
      'fark_ettim' => RoundGrammar.hearts,
      _ => switch (family) {
        AtchaFamily.predict => RoundGrammar.predict,
        AtchaFamily.whoMore => RoundGrammar.whoMore,
        AtchaFamily.wouldYouRather => RoundGrammar.wouldYouRather,
        AtchaFamily.thisOrThat => RoundGrammar.thisOrThat,
        AtchaFamily.whatWouldYouDo => RoundGrammar.scenario,
        AtchaFamily.redGreen => RoundGrammar.flags,
        AtchaFamily.guess => RoundGrammar.guess,
        AtchaFamily.guides || null => switch ((mode, format)) {
          (CompareMode.who, _) || (_, AnswerFormat.who) => RoundGrammar.whoMore,
          (_, AnswerFormat.binary) => RoundGrammar.wouldYouRather,
          _ => RoundGrammar.scenario,
        },
      },
    };
    return RoundLook(
      grammar: grammar,
      family:
          family ??
          switch (grammar) {
            RoundGrammar.predict || RoundGrammar.hearts => AtchaFamily.predict,
            RoundGrammar.whoMore => AtchaFamily.whoMore,
            RoundGrammar.wouldYouRather => AtchaFamily.wouldYouRather,
            RoundGrammar.thisOrThat => AtchaFamily.thisOrThat,
            RoundGrammar.scenario => AtchaFamily.whatWouldYouDo,
            RoundGrammar.flags => AtchaFamily.redGreen,
            RoundGrammar.guess => AtchaFamily.guess,
            RoundGrammar.ladder => AtchaFamily.guides,
          },
      gameTypeId: gameTypeId,
    );
  }

  final RoundGrammar grammar;
  final AtchaFamily family;
  final String gameTypeId;

  /// The family's hue, the one its row wears on Keşfet.
  AtHue get hue => gameLook(gameTypeId).hue;

  /// Ink on a [hue]-coloured fill (a chosen answer, a tape's label): the
  /// board's dark wine, readable on every hue in both looks.
  static const Color onHue = Color(0xFF2B0B17);

  /// This or That moves on by itself once you pick.
  bool get quickFire => grammar == RoundGrammar.thisOrThat;
}
