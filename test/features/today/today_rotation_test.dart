// Bugün 1.1 retouch: the open card is not always the day's question. On a day
// when nothing has started, the quiz or the game sometimes leads, by the day,
// and anything started, waiting or ready still comes first.
import 'package:atcha/design/design.dart';
import 'package:atcha/features/today/domain/today_payload.dart';
import 'package:atcha/features/today/presentation/today_screen.dart';
import 'package:atcha/features/today/presentation/widgets/today_hero.dart';
import 'package:atcha/features/today/presentation/widgets/today_loop.dart';
import 'package:atcha/features/together/presentation/couple_faces.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/activity_fixtures.dart';
import '../../fakes/daily_ritual_harness.dart';
import '../../fakes/fake_today_repository.dart';
import '../../helpers/pump.dart';
import 'today_menu_test.dart' show rounds;

TodayEntry _entry(
  TodaySlot slot, {
  bool partnerStarted = false,
  bool myStarted = false,
  bool ready = false,
  bool done = false,
  bool locked = false,
}) => TodayEntry(
  slot: slot,
  label: slot.name,
  title: slot.name,
  status: '',
  cta: '',
  you: FaceState.open,
  partner: FaceState.open,
  onOpen: () {},
  partnerStarted: partnerStarted,
  myStarted: myStarted,
  ready: ready,
  done: done,
  locked: locked,
);

List<TodaySlot> _order(List<TodayEntry> e, {TodaySlot? lead}) => [
  for (final x in todayOrder(e, lead: lead)) x.slot,
];

void main() {
  test('both of you look over every kind of open card, together', () {
    for (final slot in TodaySlot.values) {
      for (final kind in TodayHeroKind.values) {
        expect(
          peekFor(_entry(slot), kind).who,
          AtPeekWho.both,
          reason: '${slot.name} / ${kind.name}',
        );
      }
    }
  });

  group('who leads the day', () {
    test(
      'the question leads on most days, the quiz and the game now and then',
      () {
        final leads = [
          for (var d = 0; d < 8; d++) todayLead(DateTime(2026, 1, 1 + d)),
        ];
        expect(leads.where((s) => s == TodaySlot.question), hasLength(4));
        expect(leads.where((s) => s == TodaySlot.quiz), hasLength(2));
        expect(leads.where((s) => s == TodaySlot.game), hasLength(2));
      },
    );

    test('it is fixed by the day, the same on both phones', () {
      expect(
        todayLead(DateTime(2026, 10, 1, 8)),
        todayLead(DateTime(2026, 10, 1, 23, 59)),
      );
    });
  });

  group('the order of the day', () {
    final fresh = [
      _entry(TodaySlot.question),
      _entry(TodaySlot.quiz),
      _entry(TodaySlot.game),
    ];

    test('with no lead the question is first, as before', () {
      expect(_order(fresh), [
        TodaySlot.question,
        TodaySlot.quiz,
        TodaySlot.game,
      ]);
    });

    test(
      'a quiz or game whose turn it is takes the card when all are fresh',
      () {
        expect(_order(fresh, lead: TodaySlot.quiz).first, TodaySlot.quiz);
        expect(_order(fresh, lead: TodaySlot.game).first, TodaySlot.game);
        expect(
          _order(fresh, lead: TodaySlot.question).first,
          TodaySlot.question,
        );
      },
    );

    test('what is started, waiting or ready stays ahead of the lead', () {
      // Your partner already answered the question: it stays the card.
      expect(
        _order([
          _entry(TodaySlot.question, partnerStarted: true),
          _entry(TodaySlot.quiz),
          _entry(TodaySlot.game),
        ], lead: TodaySlot.game).first,
        TodaySlot.question,
      );
      // You left the game halfway: it is the card even on the quiz's turn.
      expect(
        _order([
          _entry(TodaySlot.question),
          _entry(TodaySlot.quiz),
          _entry(TodaySlot.game, myStarted: true),
        ], lead: TodaySlot.quiz).first,
        TodaySlot.game,
      );
      // Answers ready to open come first of all.
      expect(
        _order([
          _entry(TodaySlot.question, ready: true),
          _entry(TodaySlot.quiz),
          _entry(TodaySlot.game),
        ], lead: TodaySlot.quiz).first,
        TodaySlot.question,
      );
    });

    test('a lead that is locked or done never takes the card', () {
      expect(
        _order([
          _entry(TodaySlot.question),
          _entry(TodaySlot.quiz, locked: true),
          _entry(TodaySlot.game),
        ], lead: TodaySlot.quiz).first,
        TodaySlot.question,
      );
      expect(
        _order([
          _entry(TodaySlot.question),
          _entry(TodaySlot.quiz, done: true),
          _entry(TodaySlot.game),
        ], lead: TodaySlot.quiz).first,
        TodaySlot.question,
      );
    });
  });

  group('on the screen', () {
    testWidgets(
      'on the quiz\'s day the quiz is the open card and the question a row',
      (tester) async {
        TodayRotation.enabled = true;
        addTearDown(() => TodayRotation.enabled = false);
        // The fixtures' day (1 Oct 2026) is a quiz day.
        expect(todayLead(DateTime(2026, 10)), TodaySlot.quiz);
        final payload = Fixtures.todayPayload().toJson();
        final today = (payload['today'] as Map).cast<String, Object?>();
        today['rounds'] = rounds();
        final env = RitualEnv(
          today: FakeTodayRepository(
            payload: TodayPayload.fromJson({...payload, 'today': today}),
          ),
        );
        await env.init();
        await pumpScreen(
          tester,
          env.scope(const ShellFrame(child: TodayScreen())),
        );
        await tester.pump(const Duration(seconds: 1));
        expect(find.byKey(const ValueKey('today-focus-quiz')), findsOneWidget);
        expect(
          find.byKey(const ValueKey('today-row-question')),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('today-row-game')), findsOneWidget);
        // The rest of the day says what it is.
        expect(find.text('BUGÜNÜN DİĞER GÖREVLERİ'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
