import 'package:flutter/widgets.dart' show Offset, ValueKey;

import 'support/screens.dart';

/// A round of every game family in the seed, each in its own grammar: the
/// game intro, answering (each step of a prediction), a selected state,
/// your partner already done, waiting for your partner, and the results
/// deck (sealed, opened, judged, reacted, the summary).
void main() {
  const predictionFamilies = {'predict', 'what_would_you_do', 'guess'};

  String at(String family) => Routes.session(Showcase.roundId(family));

  ScreenWorld roundWorld(
    String family, {
    int mine = 0,
    int partner = 0,
    bool revealed = false,
  }) {
    final world = ScreenWorld.couple();
    final round = Showcase.round(
      family,
      mine: mine,
      partner: partner,
      revealed: revealed,
    );
    world.play
      ..sessions[round.id] = round
      ..answers = Showcase.roundAnswers(
        family,
        mineOnly: revealed ? null : mine,
      );
    if (revealed) {
      // Reactions are read per item once revealed; Emre loved the first.
      for (final item in round.items) {
        world.answers.put(item);
      }
      world.answers.reactions.add(
        ReactionRecord(
          itemId: round.items.first.id,
          userId: Showcase.partnerId,
          kind: ReactionKind.heart,
        ),
      );
    }
    return world;
  }

  /// Swipes the results deck forward [pages] cards (sealed or not).
  Future<void> swipe(ShotContext s, int pages) async {
    for (var i = 0; i < pages; i++) {
      await s.tester.fling(
        find.byKey(const ValueKey('round-deck')),
        const Offset(-300, 0),
        800,
      );
      await s.pump(const Duration(milliseconds: 1200));
    }
    await s.settle(max: const Duration(milliseconds: 1200));
  }

  /// What to tap to pick something on a fresh round of [family].
  Future<void> pickFirst(ShotContext s, String family, {bool settle = true}) =>
      family == 'who_more'
      ? s.tapText('Emre', last: true, settle: settle)
      : s.tapText(Showcase.firstOptionLabel(family), settle: settle);

  surface('rounds', () {
    for (final family in Showcase.gameFamilies) {
      final size = Showcase.round(family).items.length;
      final predicts = predictionFamilies.contains(family);

      shot(
        '${family}_intro',
        note: '$family: the game intro (how it works, topic, start).',
        world: ScreenWorld.couple,
        at: Routes.game(family),
      );

      shot(
        '${family}_answer',
        note: '$family: answering item 2 of $size, nothing picked yet.',
        world: () => roundWorld(family, mine: 1),
        at: at(family),
      );

      shot(
        '${family}_selected',
        note: family == 'this_or_that'
            ? '$family: a half tapped, a beat before it moves on.'
            : '$family: item 1, first step picked.',
        world: () => roundWorld(family),
        at: at(family),
        act: (s) => pickFirst(s, family, settle: family != 'this_or_that'),
      );

      if (predicts) {
        shot(
          '${family}_second_step',
          note: family == 'guess'
              ? '$family: guess sealed, now your own answer.'
              : '$family: your answer sealed, now guessing Emre.',
          world: () => roundWorld(family),
          at: at(family),
          act: (s) async {
            await pickFirst(s, family);
            await s.tapText(s.t.sessionNext);
          },
        );
      }

      shot(
        '${family}_partner_done',
        note: '$family: Emre already finished; your turn on item 2.',
        world: () => roundWorld(family, mine: 1, partner: size),
        at: at(family),
      );

      shot(
        '${family}_waiting',
        note: '$family: you finished; Emre answered 2 of $size.',
        world: () => roundWorld(family, mine: size, partner: 2),
        at: at(family),
      );

      shot(
        '${family}_results',
        note: '$family: results deck, first card sealed.',
        world: () => roundWorld(family, revealed: true),
        at: at(family),
      );

      shot(
        '${family}_results_open',
        note: '$family: first card flipped open (Emre left a heart).',
        world: () => roundWorld(family, revealed: true),
        at: at(family),
        act: (s) => s.tapText(s.t.deckOpen),
      );

      shot(
        '${family}_results_summary',
        note: '$family: the summary card (what you found out).',
        world: () => roundWorld(family, revealed: true),
        at: at(family),
        act: (s) => swipe(s, size + 1),
        fullPage: true,
        devices: {'iphone15'},
      );
    }

    shot(
      'predict_results_judge',
      note: 'predict: card 3, Emre guessed you in words: your verdict.',
      world: () => roundWorld('predict', revealed: true),
      at: at('predict'),
      act: (s) async {
        for (var i = 0; i < 2; i++) {
          await s.tapText(s.t.deckOpen);
          await s.tapText(s.t.deckNext);
        }
        await s.tapText(s.t.deckOpen);
      },
    );

    shot(
      'predict_results_judged',
      note: 'predict: card 3 judged "Çok yakın" (half a point).',
      world: () => roundWorld('predict', revealed: true),
      at: at('predict'),
      act: (s) async {
        for (var i = 0; i < 2; i++) {
          await s.tapText(s.t.deckOpen);
          await s.tapText(s.t.deckNext);
        }
        await s.tapText(s.t.deckOpen);
        await s.tapText(s.t.deckJudgeClose, last: true);
      },
    );

    shot(
      'who_more_results_reacted',
      note: 'who_more: card 1 open, you answered Emre\'s heart with "Ben de".',
      world: () => roundWorld('who_more', revealed: true),
      at: at('who_more'),
      act: (s) async {
        await s.tapText(s.t.deckOpen);
        await s.tapText(s.t.reactionMeToo);
      },
    );

    shot(
      'predict_text',
      note: 'predict: a free-text item (your answer on paper).',
      world: () => roundWorld('predict', mine: 2),
      at: at('predict'),
    );

    shot(
      'guess_text',
      note: 'guess: a free-text guess on the index card.',
      world: () => roundWorld('guess', mine: 2),
      at: at('guess'),
    );

    shot(
      'guess_meter_set',
      note: 'guess: the meter with a guess of 4.',
      world: () => roundWorld('guess', mine: 1),
      at: at('guess'),
      act: (s) => s.tapText('4'),
    );

    shot(
      'loading',
      note: 'A round loading.',
      world: () =>
          roundWorld('predict', mine: 1)..play.gate = Completer<void>(),
      at: at('predict'),
    );

    shot(
      'not_found',
      note: 'A link to a round that no longer exists.',
      world: ScreenWorld.couple,
      at: Routes.session('act-missing'),
    );

    shot(
      'waiting_offline',
      note: 'Last answer queued offline while waiting.',
      world: () {
        final size = Showcase.round('who_more').items.length;
        final world = roundWorld('who_more', mine: size - 1, partner: 2)
          ..online = false;
        return world..queueAnswer(
          '${Showcase.roundId('who_more')}-${size - 1}',
          {'who': 'partner'},
        );
      },
      at: at('who_more'),
    );
  });
}
