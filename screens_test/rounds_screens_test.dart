import 'support/screens.dart';

/// A round of every game family in the seed: answering, the guess step
/// (prediction families), waiting for the partner, and the results.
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
    return world;
  }

  surface('rounds', () {
    for (final family in Showcase.gameFamilies) {
      final size = Showcase.round(family).items.length;

      shot(
        '${family}_answer',
        note: '$family: answering item 2 of $size.',
        world: () => roundWorld(family, mine: 1),
        at: at(family),
      );

      if (predictionFamilies.contains(family)) {
        shot(
          '${family}_guess',
          note: '$family: your answer picked, now guessing Emre’s.',
          world: () => roundWorld(family),
          at: at(family),
          act: (s) async {
            await s.tapText(Showcase.firstOptionLabel(family));
            await s.tapText(s.t.sessionNext);
          },
        );
      }

      shot(
        '${family}_waiting',
        note: '$family: you finished; Emre answered 2 of $size.',
        world: () => roundWorld(family, mine: size, partner: 2),
        at: at(family),
      );

      shot(
        '${family}_results',
        note: '$family: results, first screen.',
        world: () => roundWorld(family, revealed: true),
        at: at(family),
      );

      shot(
        '${family}_results_full',
        note: '$family: results, whole page.',
        world: () => roundWorld(family, revealed: true),
        at: at(family),
        fullPage: true,
        devices: {'iphone15'},
      );
    }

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
