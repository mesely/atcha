import 'package:flutter/widgets.dart';

import '../../../../question/domain/activity_item.dart';
import 'hearts_rounds.dart';
import 'ladder_rounds.dart';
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
    // A ranking climbs the ladder, whatever the family. Hearts about the
    // other carry their face (Fark Ettim); any other hearts are answered on
    // paper.
    if (format == AnswerFormat.rank) return LadderComposer(turn: turn);
    if (format == AnswerFormat.scale && turn.item.hearts) {
      return turn.look.grammar == RoundGrammar.hearts
          ? HeartsGiftComposer(turn: turn)
          : PredictComposer(turn: turn);
    }
    // A family's grammar needs the content it was made for; anything else
    // (a newer server, an odd item, a written Merdiven or Fark Ettim card
    // from before 1.4 still in a round) falls back to rows on paper.
    final grammar = switch (turn.look.grammar) {
      RoundGrammar.wouldYouRather || RoundGrammar.thisOrThat
          when turn.item.options.length != 2 =>
        RoundGrammar.predict,
      RoundGrammar.flags
          when turn.item.options.length != 2 && turn.item.options.length != 3 =>
        RoundGrammar.predict,
      RoundGrammar.whoMore when format != AnswerFormat.who =>
        RoundGrammar.predict,
      RoundGrammar.scenario when turn.item.options.isEmpty =>
        RoundGrammar.predict,
      final g => g,
    };
    return switch (grammar) {
      RoundGrammar.wouldYouRather => WouldYouRatherComposer(turn: turn),
      RoundGrammar.thisOrThat => ThisOrThatComposer(turn: turn),
      RoundGrammar.predict ||
      RoundGrammar.ladder ||
      RoundGrammar.hearts => PredictComposer(turn: turn),
      RoundGrammar.whoMore => WhoMoreComposer(turn: turn),
      RoundGrammar.flags => FlagsComposer(turn: turn),
      RoundGrammar.scenario => ScenarioComposer(turn: turn),
      RoundGrammar.guess => GuessComposer(turn: turn),
    };
  }
}
