@Tags(['golden'])
library;

import 'dart:async';
import 'dart:convert';

import 'package:atcha/core/offline/outbox.dart';
import 'package:atcha/features/question/data/answer_draft_store.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:atcha/features/question/domain/item_outcome.dart';
import 'package:atcha/features/question/presentation/answer_screen.dart';
import 'package:atcha/features/question/presentation/open_items_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/activity_fixtures.dart';
import '../../fakes/daily_ritual_harness.dart';
import '../../fakes/fake_answer_repository.dart';
import '../../fakes/fake_outbox.dart';
import '../../fakes/fake_session_repository.dart';
import '../../helpers/pump.dart';

/// The answer flow and open questions, rendered with real fonts.
/// Output: test/features/question/goldens/*.png
void main() {
  const s = Fixtures.status;
  const me = TestSessions.me;
  const partnerId = TestSessions.partnerId;

  Map<String, Object> draft(String itemId, AnswerValue value) => {
    AnswerDraftStore.key(me, itemId): jsonEncode({
      'value': value.toJson(),
      'prediction': null,
    }),
  };

  FakeAnswerRepository repo(
    ActivityItem item, {
    List<AnswerRecord> answers = const [],
    List<ReactionRecord> reactions = const [],
    ItemOutcome? outcome,
  }) => FakeAnswerRepository(
    items: {item.id: item},
    answers: [...answers],
    reactions: [...reactions],
    outcomes: {item.id: ?outcome},
  );

  final revealedOpened = s(
    my: true,
    partner: true,
    revealed: true,
    myOpened: true,
  );

  // name → (env, itemId, prefs)
  final scenarios =
      <String, (RitualEnv Function(), String, Map<String, Object>)>{
        'compose_text_empty': (
          () => RitualEnv(answers: repo(Fixtures.text())),
          'item-1',
          const {},
        ),
        'compose_text_filled': (
          () => RitualEnv(answers: repo(Fixtures.text())),
          'item-1',
          draft('item-1', const TextAnswer(Fixtures.myText)),
        ),
        'compose_choice': (
          () => RitualEnv(answers: repo(Fixtures.choice())),
          'item-choice',
          draft('item-choice', const ChoiceAnswer('a')),
        ),
        'compose_binary': (
          () => RitualEnv(answers: repo(Fixtures.binary())),
          'item-binary',
          const {},
        ),
        'compose_scale': (
          () => RitualEnv(answers: repo(Fixtures.scale())),
          'item-scale',
          draft('item-scale', const ScaleAnswer(4)),
        ),
        'compose_who': (
          () => RitualEnv(answers: repo(Fixtures.who())),
          'item-who',
          draft('item-who', const WhoAnswer(WhoPick.partner)),
        ),
        'locked_sending': (
          () {
            final env = RitualEnv(
              answers: repo(Fixtures.text()),
              store: MemoryOutboxStore([queuedAnswer()]),
            );
            env.server.gate = Completer<void>();
            return env;
          },
          'item-1',
          const {},
        ),
        'locked_partner_waiting': (
          () => RitualEnv(
            online: false,
            answers: repo(Fixtures.text(status: s(partner: true))),
            store: MemoryOutboxStore([queuedAnswer()]),
          ),
          'item-1',
          const {},
        ),
        'locked_failed': (
          () => RitualEnv(
            answers: repo(Fixtures.text()),
            store: MemoryOutboxStore([
              queuedAnswer(
                status: OutboxStatus.failed,
                failure: 'invalid_answer',
              ),
            ]),
          ),
          'item-1',
          const {},
        ),
        'locked_sent': (
          () => RitualEnv(
            answers: repo(
              Fixtures.text(status: s(my: true)),
              answers: [Fixtures.myText1(guess: true)],
            ),
          ),
          'item-1',
          const {},
        ),
        'reveal_ready': (
          () => RitualEnv(
            answers: repo(
              Fixtures.text(status: s(my: true, partner: true, revealed: true)),
              answers: [Fixtures.myText1(), Fixtures.partnerText1()],
            ),
          ),
          'item-1',
          const {},
        ),
        'revealed_text': (
          () => RitualEnv(
            answers: repo(
              Fixtures.text(status: revealedOpened),
              answers: [Fixtures.myText1(), Fixtures.partnerText1()],
            ),
          ),
          'item-1',
          const {},
        ),
        'revealed_choice': (
          () => RitualEnv(
            answers: repo(
              Fixtures.choice(status: revealedOpened),
              answers: [
                Fixtures.answer(
                  'item-choice',
                  me,
                  const ChoiceAnswer('a'),
                  prediction: const ChoiceAnswer('b'),
                ),
                Fixtures.answer(
                  'item-choice',
                  partnerId,
                  const ChoiceAnswer('b'),
                  prediction: const ChoiceAnswer('a'),
                ),
              ],
              outcome: const ItemOutcome(
                same: false,
                myPrediction: PredictionResult.hit,
                partnerPrediction: PredictionResult.hit,
              ),
            ),
          ),
          'item-choice',
          const {},
        ),
        'revealed_predictions': (
          () => RitualEnv(
            answers: repo(
              Fixtures.text(status: revealedOpened),
              answers: [
                Fixtures.myText1(guess: true),
                Fixtures.answer(
                  'item-1',
                  partnerId,
                  const TextAnswer(Fixtures.partnerText),
                  prediction: const TextAnswer(Fixtures.partnerGuess),
                ),
              ],
              outcome: const ItemOutcome(
                myPrediction: PredictionResult.pending,
                partnerPrediction: PredictionResult.pending,
                myPredictionSimilarity: 0.41,
              ),
            ),
          ),
          'item-1',
          const {},
        ),
        'revealed_scale_surprise': (
          () => RitualEnv(
            answers: repo(
              Fixtures.scale(status: revealedOpened),
              answers: [
                Fixtures.answer(
                  'item-scale',
                  me,
                  const ScaleAnswer(2),
                  prediction: const ScaleAnswer(5),
                ),
                Fixtures.answer('item-scale', partnerId, const ScaleAnswer(4)),
              ],
              outcome: const ItemOutcome(
                same: false,
                myPrediction: PredictionResult.miss,
              ),
            ),
          ),
          'item-scale',
          const {},
        ),
        'reacted': (
          () => RitualEnv(
            answers: repo(
              Fixtures.text(status: revealedOpened),
              answers: [Fixtures.myText1(), Fixtures.partnerText1()],
              reactions: const [
                ReactionRecord(
                  itemId: 'item-1',
                  userId: me,
                  kind: ReactionKind.didntKnow,
                ),
                ReactionRecord(
                  itemId: 'item-1',
                  userId: partnerId,
                  kind: ReactionKind.meToo,
                  note: 'O kitapçıya bu hafta yine gidelim mi?',
                ),
              ],
            ),
          ),
          'item-1',
          const {},
        ),
      };

  Future<void> render(
    WidgetTester tester,
    String name, {
    AtchaDevice device = AtchaDevice.standard,
    Brightness brightness = Brightness.light,
    double textScale = 1,
    String? goldenName,
    Future<void> Function()? act,
  }) async {
    final (build, itemId, prefs) = scenarios[name]!;
    final env = build();
    await env.init(prefs);
    await pumpScreen(
      tester,
      env.scope(AnswerScreen(itemId: itemId)),
      device: device,
      brightness: brightness,
      textScale: textScale,
      forGolden: true,
    );
    if (act != null) await act();
    expect(tester.takeException(), isNull);
    await expectRitualGolden(goldenName ?? name, device);
  }

  for (final name in scenarios.keys) {
    testWidgets('Answer $name', (tester) => render(tester, name));
  }

  testWidgets('Answer prediction composer', (tester) async {
    await render(
      tester,
      'locked_sending',
      goldenName: 'prediction_composer',
      act: () async {
        await tester.tap(find.text('Hilal ne yazdı, tahmin et'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
      },
    );
  });

  testWidgets('Answer reveal, mid-animation', (tester) async {
    await render(
      tester,
      'reveal_ready',
      goldenName: 'reveal_mid',
      act: () async {
        await tester.tap(find.text('Cevapları aç'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 420));
      },
    );
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('Answer reveal, final frame', (tester) async {
    await render(
      tester,
      'reveal_ready',
      goldenName: 'reveal_final',
      act: () async {
        await tester.tap(find.text('Cevapları aç'));
        await tester.pump();
        await tester.pump(const Duration(seconds: 2));
      },
    );
  });

  testWidgets('Answer note sheet', (tester) async {
    await render(
      tester,
      'revealed_text',
      goldenName: 'note_sheet',
      act: () async {
        // The reactions follow the answers inline: scroll to them first.
        await tester.ensureVisible(find.text('Not ekle'));
        await tester.pump();
        await tester.tap(find.text('Not ekle'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        await tester.enterText(
          find.byType(EditableText),
          'Bu akşam o kitapçıya gidelim mi?',
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      },
    );
  });

  for (final device in [AtchaDevice.small, AtchaDevice.large]) {
    testWidgets('Answer compose text on ${device.name}', (tester) async {
      await render(tester, 'compose_text_filled', device: device);
    });
  }

  for (final name in ['compose_text_filled', 'reveal_ready', 'reacted']) {
    testWidgets('Answer $name dark', (tester) async {
      await render(
        tester,
        name,
        brightness: Brightness.dark,
        goldenName: '${name}_dark',
      );
    });
  }

  for (final name in [
    'revealed_predictions',
    'revealed_scale_surprise',
    'reacted',
  ]) {
    testWidgets('Answer $name, full length', (tester) async {
      await render(
        tester,
        name,
        device: AtchaDevice.standard.withHeight(1400, name: 'tall'),
      );
    });
  }

  for (final name in ['compose_text_filled', 'revealed_text']) {
    testWidgets('Answer $name at 2.0× text', (tester) async {
      await render(
        tester,
        name,
        device: AtchaDevice.standard.withHeight(1500, name: 'text2x'),
        textScale: 2,
      );
    });
  }

  group('open items', () {
    Future<void> renderOpen(
      WidgetTester tester,
      String name,
      List<ActivityItem> items,
    ) async {
      final env = RitualEnv(answers: FakeAnswerRepository(open: items));
      await env.init();
      await pumpScreen(
        tester,
        env.scope(const OpenItemsScreen()),
        forGolden: true,
      );
      expect(tester.takeException(), isNull);
      await expectRitualGolden(name, AtchaDevice.standard);
    }

    testWidgets('list', (tester) async {
      await renderOpen(tester, 'open_list', [
        ActivityItem.fromJson(
          Fixtures.itemJson(
            id: 'o1',
            day: '2026-09-30',
            prompt: 'Çocukken en çok hangi bayramı beklerdin, neden?',
            status: s(partner: true),
          ),
        ),
        ActivityItem.fromJson(
          Fixtures.itemJson(
            id: 'o2',
            day: '2026-09-27',
            tone: 'light',
            prompt: 'Hesabı kim öder sorusuna aramızdaki cevap ne?',
            status: s(my: true),
          ),
        ),
        ActivityItem.fromJson(
          Fixtures.itemJson(
            id: 'o3',
            day: '2026-09-21',
            prompt: 'Aileyle sınır koymak sana en zor ne zaman geldi?',
          ),
        ),
      ]);
    });

    testWidgets('empty', (tester) async {
      await renderOpen(tester, 'open_empty', const []);
    });
  });
}
