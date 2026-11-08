import 'package:flutter/widgets.dart';

import '../../../../question/domain/activity_item.dart';
import 'person_rounds.dart';
import 'round_look.dart';
import 'round_turn.dart';
import 'split_rounds.dart';
import 'story_rounds.dart';

/// The composer of the round's family for one step of one item.
class RoundComposer extends StatelessWidget {
  const RoundComposer({super.key, required this.turn});

  final RoundTurn turn;

  @override
  Widget build(BuildContext context) {
    final format = turn.item.format;
    // A family's grammar needs the content it was made for; anything else
    // (a newer server, an odd item) falls back to rows on paper.
    // Rankings and hearts are answered on paper, whatever the family.
    if (format == AnswerFormat.rank ||
        (format == AnswerFormat.scale && turn.item.hearts)) {
      return PredictComposer(turn: turn);
    }
    final grammar = switch (turn.look.grammar) {
      RoundGrammar.wouldYouRather || RoundGrammar.thisOrThat
          when turn.item.options.length != 2 =>
        RoundGrammar.predict,
      RoundGrammar.flags
          when turn.item.options.length != 2 && turn.item.options.length != 3 =>
        RoundGrammar.predict,
      RoundGrammar.whoMore when format != AnswerFormat.who =>
        RoundGrammar.predict,
      final g => g,
    };
    return switch (grammar) {
      RoundGrammar.wouldYouRather => WouldYouRatherComposer(turn: turn),
      RoundGrammar.thisOrThat => ThisOrThatComposer(turn: turn),
      RoundGrammar.predict => PredictComposer(turn: turn),
      RoundGrammar.whoMore => WhoMoreComposer(turn: turn),
      RoundGrammar.flags => FlagsComposer(turn: turn),
      RoundGrammar.scenario =>
        turn.item.options.isEmpty
            ? PredictComposer(turn: turn)
            : ScenarioComposer(turn: turn),
      RoundGrammar.guess => GuessComposer(turn: turn),
    };
  }
}
