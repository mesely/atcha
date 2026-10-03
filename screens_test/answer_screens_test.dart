import 'package:atcha/design/design.dart' show AnswerOptionTile;

import '../test/fakes/daily_faces_fixtures.dart';
import 'support/screens.dart';

/// The answer screen: the composer for every format, the prediction step,
/// the locked wait, the reveal and what comes after it.
void main() {
  const me = Showcase.me;
  const partner = Showcase.partnerId;

  /// A world with [questionId] on the answer screen in the given state.
  ScreenWorld answering(
    String questionId, {
    bool my = false,
    bool theirs = false,
    bool opened = false,
    List<AnswerRecord> answers = const [],
    List<ReactionRecord> reactions = const [],
    ItemOutcome? outcome,
  }) {
    final world = ScreenWorld.couple();
    final item = Showcase.item(
      questionId,
      my: my,
      partner: theirs,
      revealed: my && theirs,
      myOpened: opened,
    );
    world.answers
      ..put(item)
      ..answers.addAll(answers)
      ..reactions.addAll(reactions);
    if (outcome != null) world.answers.outcomes[item.id] = outcome;
    return world;
  }

  String at(String questionId) => Routes.answer('item-$questionId');

  const daily = Showcase.dailyQuestion;
  final dailyAnswers = [
    Showcase.answer('item-$daily', me, {'text': Showcase.myAnswer}),
    Showcase.answer('item-$daily', partner, {'text': Showcase.partnerAnswer}),
  ];

  /// A world with the [face] daily item on the answer screen.
  ScreenWorld faceAnswering(
    String face, {
    bool my = false,
    bool theirs = false,
    bool opened = false,
    bool reacted = false,
  }) {
    final world = ScreenWorld.couple();
    final item = DailyFaces.item(
      face,
      my: my,
      partner: theirs,
      revealed: my && theirs,
      myOpened: opened,
    );
    final id = item.id;
    world.answers.put(item);
    if (my) {
      world.answers.answers.add(
        AnswerRecord.fromJson(DailyFaces.myAnswerJson(face)),
      );
    }
    if (my && theirs) {
      world.answers.answers.add(
        AnswerRecord.fromJson(DailyFaces.partnerAnswerJson(face)),
      );
      final follow = DailyFaces.followUp(face);
      world.answers.outcomes[id] = ItemOutcome(
        same: face == DailyFaces.wouldYouRather
            ? true
            : face == DailyFaces.checkIn || face == DailyFaces.prediction
            ? false
            : null,
        myPrediction: face == DailyFaces.prediction
            ? PredictionResult.hit
            : null,
        partnerPrediction: face == DailyFaces.prediction
            ? PredictionResult.miss
            : null,
        followUp: follow,
      );
    }
    if (reacted) {
      world.answers.reactions.addAll([
        Showcase.reaction(id, me, kind: 'heart'),
        Showcase.reaction(id, partner, kind: 'me_too'),
      ]);
    }
    world.saved.savable.add(id);
    return world;
  }

  String faceAt(String face) => Routes.answer(DailyFaces.itemId(face));

  surface('answer', () {
    shot(
      'prediction_step1_mine',
      note: 'Prediction day, step 1 of 2: your own answer.',
      world: () =>
          faceAnswering(DailyFaces.prediction)
            ..draft(DailyFaces.itemId(DailyFaces.prediction), {'choice': 'b'}),
      at: faceAt(DailyFaces.prediction),
    );

    shot(
      'prediction_step2_guess',
      note: 'Prediction day, step 2 of 2: what Emre picked (rose).',
      world: () =>
          faceAnswering(DailyFaces.prediction)
            ..draft(DailyFaces.itemId(DailyFaces.prediction), {'choice': 'b'}),
      at: faceAt(DailyFaces.prediction),
      act: (s) async {
        await s.tapText(s.t.answerNextGuess);
        // At standard text, prove the option is on the initial fold. Large
        // text intentionally scrolls; use the real visible control there.
        if (double.parse(screenSetting('SCREENS_TEXT_SCALE', '1')) > 1.5) {
          await s.tester.ensureVisible(find.text('Her şeyi anlatmak'));
          await s.tester.pump();
        }
        await s.tester.tap(find.text('Her şeyi anlatmak'));
        await s.settle();
        expect(find.text(s.t.lockedYourCopy), findsOneWidget);
        expect(
          s.tester
              .widget<AnswerOptionTile>(
                find.widgetWithText(AnswerOptionTile, 'Her şeyi anlatmak'),
              )
              .selected,
          isTrue,
        );
      },
    );

    shot(
      'compose_wyr_daily',
      note: 'Would-you-rather day: the split, B chosen.',
      world: () => faceAnswering(DailyFaces.wouldYouRather)
        ..draft(DailyFaces.itemId(DailyFaces.wouldYouRather), {'choice': 'b'}),
      at: faceAt(DailyFaces.wouldYouRather),
    );

    shot(
      'compose_check_in',
      note: 'Check-in day: five coins, 4 chosen.',
      world: () =>
          faceAnswering(DailyFaces.checkIn)
            ..draft(DailyFaces.itemId(DailyFaces.checkIn), {'scale': 4}),
      at: faceAt(DailyFaces.checkIn),
    );

    shot(
      'compose_tiny_challenge',
      note: 'Tiny challenge: the task small, the reflection asked large.',
      world: () => faceAnswering(DailyFaces.tinyChallenge),
      at: faceAt(DailyFaces.tinyChallenge),
    );

    shot(
      'compose_memory',
      note: 'Memory prompt on letter paper, a line written.',
      world: () => faceAnswering(DailyFaces.memoryPrompt)
        ..draft(DailyFaces.itemId(DailyFaces.memoryPrompt), {
          'text': 'Ceketinin cebinden çıkan iki vapur jetonu.',
        }),
      at: faceAt(DailyFaces.memoryPrompt),
    );

    shot(
      'reveal_ceremony_midway',
      note: 'The ceremony, 1.1 s in: circles met, your answer unveiling.',
      world: () =>
          faceAnswering(DailyFaces.conversation, my: true, theirs: true),
      at: faceAt(DailyFaces.conversation),
      act: (s) async {
        await s.tapText(s.t.todayReveal, settle: false);
        await s.pump(const Duration(milliseconds: 700));
      },
    );

    shot(
      'reveal_ceremony_end',
      note: 'Right after the ceremony: both voices, reactions waiting.',
      world: () =>
          faceAnswering(DailyFaces.conversation, my: true, theirs: true),
      at: faceAt(DailyFaces.conversation),
      act: (s) async {
        await s.tapText(s.t.todayReveal, settle: false);
        await s.pump(const Duration(seconds: 3));
        await s.settle();
      },
    );

    for (final face in [
      DailyFaces.wouldYouRather,
      DailyFaces.checkIn,
      DailyFaces.prediction,
      DailyFaces.conversation,
    ]) {
      shot(
        'revealed_face_$face',
        note: 'Revealed ($face), reacted: voices, outcome, talk prompt.',
        world: () => faceAnswering(
          face,
          my: true,
          theirs: true,
          opened: true,
          reacted: true,
        ),
        at: faceAt(face),
        fullPage: true,
        devices: {'iphone15'},
      );
    }

    shot(
      'revealed_saved',
      note: 'Saved to your shared history: the bookmark confirms in place.',
      world: () => faceAnswering(
        DailyFaces.memoryPrompt,
        my: true,
        theirs: true,
        opened: true,
      ),
      at: faceAt(DailyFaces.memoryPrompt),
      act: (s) => s.tapLabel(s.t.revealSave),
    );

    shot(
      'compose_text_empty',
      note: 'Text answer, nothing typed.',
      world: () => answering(Showcase.composerText),
      at: at(Showcase.composerText),
    );

    shot(
      'compose_text_filled',
      note: 'Text answer with a draft restored.',
      world: () => answering(Showcase.composerText)
        ..draft('item-${Showcase.composerText}', {'text': Showcase.draftText}),
      at: at(Showcase.composerText),
    );

    shot(
      'compose_choice',
      note: 'Multiple choice, one picked.',
      world: () =>
          answering(Showcase.composerChoice)
            ..draft('item-${Showcase.composerChoice}', {'choice': 'b'}),
      at: at(Showcase.composerChoice),
    );

    shot(
      'compose_binary',
      note: 'Two options (would you rather), nothing picked.',
      world: () => answering(Showcase.composerBinary),
      at: at(Showcase.composerBinary),
    );

    shot(
      'compose_scale',
      note: 'Scale 1-5 with its end labels, 4 picked.',
      world: () =>
          answering(Showcase.composerScale)
            ..draft('item-${Showcase.composerScale}', {'scale': 4}),
      at: at(Showcase.composerScale),
    );

    shot(
      'compose_who',
      note: 'Who of us: Emre picked.',
      world: () =>
          answering(Showcase.composerWho)
            ..draft('item-${Showcase.composerWho}', {'who': 'partner'}),
      at: at(Showcase.composerWho),
    );

    shot(
      'locked_waiting',
      note: 'You answered; waiting for Emre, with the guess offer.',
      world: () => answering(daily, my: true, answers: [dailyAnswers.first]),
      at: at(daily),
    );

    shot(
      'prediction_step',
      note: 'Guessing what Emre wrote while waiting.',
      world: () => answering(daily, my: true, answers: [dailyAnswers.first]),
      at: at(daily),
      act: (s) async {
        await s.tapText(s.t.predictionCta(Showcase.partnerName));
        await s.type(Showcase.myGuess);
      },
    );

    shot(
      'locked_with_guess',
      note: 'Answer and guess sent; waiting for Emre.',
      world: () => answering(
        daily,
        my: true,
        answers: [
          Showcase.answer(
            'item-$daily',
            me,
            {'text': Showcase.myAnswer},
            prediction: {'text': Showcase.myGuess},
          ),
        ],
      ),
      at: at(daily),
    );

    shot(
      'reveal_ready',
      note: 'Both answered: open the answers.',
      world: () =>
          answering(daily, my: true, theirs: true, answers: dailyAnswers),
      at: at(daily),
    );

    shot(
      'revealed_text',
      note: 'The reveal, text answers.',
      world: () => answering(
        daily,
        my: true,
        theirs: true,
        opened: true,
        answers: dailyAnswers,
      ),
      at: at(daily),
    );

    shot(
      'revealed_predictions',
      note: 'Text answers with both guesses; yours waits for a verdict.',
      world: () => answering(
        daily,
        my: true,
        theirs: true,
        opened: true,
        answers: [
          Showcase.answer(
            'item-$daily',
            me,
            {'text': Showcase.myAnswer},
            prediction: {'text': Showcase.myGuess},
          ),
          Showcase.answer(
            'item-$daily',
            partner,
            {'text': Showcase.partnerAnswer},
            prediction: {'text': Showcase.partnerGuess},
          ),
        ],
        outcome: const ItemOutcome(
          myPrediction: PredictionResult.close,
          partnerPrediction: PredictionResult.pending,
          partnerPredictionSimilarity: 0.58,
        ),
      ),
      at: at(daily),
      fullPage: true,
      devices: {'iphone15'},
    );

    shot(
      'revealed_choice',
      note: 'Choice answers revealed: different picks, both guessed right.',
      world: () => answering(
        Showcase.composerChoice,
        my: true,
        theirs: true,
        opened: true,
        answers: [
          Showcase.answer(
            'item-${Showcase.composerChoice}',
            me,
            {'choice': 'a'},
            prediction: {'choice': 'b'},
          ),
          Showcase.answer(
            'item-${Showcase.composerChoice}',
            partner,
            {'choice': 'b'},
            prediction: {'choice': 'a'},
          ),
        ],
        outcome: const ItemOutcome(
          same: false,
          myPrediction: PredictionResult.hit,
          partnerPrediction: PredictionResult.hit,
        ),
      ),
      at: at(Showcase.composerChoice),
    );

    shot(
      'revealed_scale',
      note: 'Scale answers revealed, a surprise.',
      world: () => answering(
        Showcase.composerScale,
        my: true,
        theirs: true,
        opened: true,
        answers: [
          Showcase.answer(
            'item-${Showcase.composerScale}',
            me,
            {'scale': 2},
            prediction: {'scale': 5},
          ),
          Showcase.answer('item-${Showcase.composerScale}', partner, {
            'scale': 4,
          }),
        ],
        outcome: const ItemOutcome(
          same: false,
          myPrediction: PredictionResult.miss,
        ),
      ),
      at: at(Showcase.composerScale),
    );

    shot(
      'note_sheet',
      note: 'Adding a note after the reveal.',
      world: () => answering(
        daily,
        my: true,
        theirs: true,
        opened: true,
        answers: dailyAnswers,
      ),
      at: at(daily),
      act: (s) async {
        await s.tapText(s.t.revealAddNote);
        await s.type('Bu pazar vapura binelim mi?');
      },
    );

    shot(
      'reacted_with_note',
      note: 'Your reaction and Emre’s note.',
      world: () => answering(
        daily,
        my: true,
        theirs: true,
        opened: true,
        answers: dailyAnswers,
        reactions: [
          Showcase.reaction('item-$daily', me, kind: 'didnt_know'),
          Showcase.reaction(
            'item-$daily',
            partner,
            kind: 'me_too',
            note: Showcase.partnerNote,
          ),
        ],
      ),
      at: at(daily),
    );
  });
}
