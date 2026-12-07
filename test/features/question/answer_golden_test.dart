@Tags(['golden'])
library;

import 'dart:async';
import 'dart:convert';

import 'package:atcha/core/offline/outbox.dart';
import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/discuss/domain/discussion.dart';
import 'package:atcha/features/question/data/answer_draft_store.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:atcha/features/question/domain/item_outcome.dart';
import 'package:atcha/features/question/presentation/answer_screen.dart';
import 'package:atcha/features/question/presentation/open_items_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/activity_fixtures.dart';
import '../../fakes/cast_faces.dart';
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
              answers: [Fixtures.myText1()],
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
                Fixtures.answer('item-choice', me, const ChoiceAnswer('a')),
                Fixtures.answer(
                  'item-choice',
                  partnerId,
                  const ChoiceAnswer('b'),
                ),
              ],
              outcome: const ItemOutcome(same: false),
            ),
          ),
          'item-choice',
          const {},
        ),
        'revealed_scale_surprise': (
          () => RitualEnv(
            answers: repo(
              Fixtures.scale(status: revealedOpened),
              answers: [
                Fixtures.answer('item-scale', me, const ScaleAnswer(2)),
                Fixtures.answer('item-scale', partnerId, const ScaleAnswer(4)),
              ],
              outcome: const ItemOutcome(same: false),
            ),
          ),
          'item-scale',
          const {},
        ),
        'reacted': (
          () {
            final env = RitualEnv(
              answers: repo(
                Fixtures.text(status: revealedOpened),
                answers: [Fixtures.myText1(), Fixtures.partnerText1()],
              ),
            );
            env.discussion.reactions = const [
              ReactionSummary(
                emoji: '❤️',
                count: 2,
                mine: true,
                userIds: [me, partnerId],
              ),
              ReactionSummary(
                emoji: '💡',
                count: 1,
                mine: false,
                userIds: [partnerId],
              ),
              ReactionSummary(emoji: '😂', count: 1, mine: true, userIds: [me]),
            ];
            return env;
          },
          'item-1',
          const {},
        ),
        'revealed_thread': (
          () {
            final env = RitualEnv(
              answers: repo(
                Fixtures.text(status: revealedOpened),
                answers: [Fixtures.myText1(), Fixtures.partnerText1()],
              ),
            );
            env.discussion.messages.addAll([
              DiscussionMessage(
                id: 'm1',
                activityId: 'act-item-1',
                userId: partnerId,
                body: 'O akşam çok güzeldi, değil mi?',
                clientId: 'c1',
                createdAt: DateTime(2026, 10, 1, 9, 12),
                mine: false,
              ),
              DiscussionMessage(
                id: 'm2',
                activityId: 'act-item-1',
                userId: me,
                body: 'Hâlâ aklımda. Bu hafta yine yapalım mı?',
                clientId: 'c2',
                createdAt: DateTime(2026, 10, 1, 9, 14),
                mine: true,
              ),
            ]);
            return env;
          },
          'item-1',
          const {},
        ),
      };

  Future<void> render(
    WidgetTester tester,
    String name, {
    AtchaDevice device = AtchaDevice.standard,
    AtchaThemeVariant variant = AtchaThemeVariant.red,
    double textScale = 1,
    String? goldenName,
    Future<void> Function()? act,
  }) async {
    final (build, itemId, prefs) = scenarios[name]!;
    final env = build();
    await env.init(prefs);
    await pumpScreen(
      tester,
      env.scope(AnswerScreen(itemId: itemId), more: castFaces()),
      device: device,
      variant: variant,
      textScale: textScale,
      forGolden: true,
    );
    // pumpScreen jumps a second in one frame, and the page under the loaded
    // item is first built in that frame: give its entrance (the options of
    // a pick fading up) the frames a phone would draw.
    await precacheCastFaces(tester);
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    if (act != null) await act();
    expect(tester.takeException(), isNull);
    await expectRitualGolden(goldenName ?? name, device);
  }

  for (final name in scenarios.keys) {
    testWidgets('Answer $name', (tester) => render(tester, name));
  }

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

  for (final device in [AtchaDevice.small, AtchaDevice.large]) {
    testWidgets('Answer compose text on ${device.name}', (tester) async {
      await render(tester, 'compose_text_filled', device: device);
    });
  }

  // The second theme, golden hour.
  for (final name in [
    'compose_text_filled',
    'compose_choice',
    'compose_scale',
    'locked_sent',
    'reveal_ready',
    'revealed_text',
    'reacted',
  ]) {
    testWidgets('Answer $name yellow', (tester) async {
      await render(
        tester,
        name,
        variant: AtchaThemeVariant.yellow,
        goldenName: '${name}_yellow',
      );
    });
  }

  for (final name in [
    'revealed_scale_surprise',
    'reacted',
    'revealed_thread',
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
