import 'dart:async';

import 'package:atcha/core/realtime/broadcast_channels.dart';
import 'package:atcha/features/discuss/data/typing_channel.dart';
import 'package:atcha/features/duel/duel_data.dart';
import 'package:atcha/features/duel/duel_screen.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:atcha/features/question/domain/answer_rules.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

import '../../helpers/pump.dart';
import '../play/play_test_harness.dart';

Map<String, Object?> _t(String s) => {'tr': s, 'en': s};

Future<void> settle(WidgetTester tester, {int frames = 10}) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Two phones on one duel: [partnerPick] is what the server holds for the
/// partner; a round moves only when both sides agree (like duel_pick).
class TwoPhoneDuel implements DuelRepository {
  var state = DuelProgress.start(64, 'tatli');
  String? myPick;
  String? partnerPick;

  Map<String, Object?> _json() => {
    'week': '2026-10-12',
    'topic': {
      'id': 'tatli',
      'title': {'tr': 'En iyi tatlı?'},
      'tone': 'light',
      'options': [for (var i = 0; i < 64; i++) 'Tatlı ${i + 1}'],
    },
    'state': state.toJson(),
    'joined_me': true,
    'joined_partner': true,
    'my_pick': myPick,
    'partner_picked': partnerPick != null,
    'partner_pick': partnerPick,
    'conflict': myPick != null && partnerPick != null && myPick != partnerPick,
    'finished': state.finished,
  };

  void _settle() {
    if (myPick != null && myPick == partnerPick) {
      state = state.pick(leaderWins: myPick == 'leader');
      myPick = null;
      partnerPick = null;
    }
  }

  @override
  Future<DuelMatch> match() async => DuelMatch.fromJson(_json());
  @override
  Future<DuelMatch> join() async => DuelMatch.fromJson(_json());
  @override
  Future<DuelMatch> pick(int next, String side) async {
    myPick = side;
    _settle();
    return DuelMatch.fromJson(_json());
  }

  /// The partner taps on their phone.
  void partnerTaps(String side) {
    partnerPick = side;
    _settle();
  }

  @override
  Future<DateTime> invite() async => DateTime(2026);
}

/// A broadcast stand-in: counts listeners; [fire] is the other phone's ping.
class CountingSignal implements DuelSignal {
  final _out = StreamController<void>.broadcast();
  int listens = 0;
  int active = 0;

  @override
  Stream<void> changes(String coupleId) {
    listens++;
    active++;
    late StreamSubscription<void> sub;
    final c = StreamController<void>(
      onCancel: () {
        active--;
        unawaited(sub.cancel());
      },
    );
    sub = _out.stream.listen(c.add);
    return c.stream;
  }

  @override
  void ping(String coupleId) {}

  void fire() => _out.add(null);
}

void main() {
  group('Kaç Kalp?', () {
    final hearts = ActivityItem.fromJson({
      'id': 'h',
      'activity_id': 'a',
      'format': 'scale',
      'mode': 'match',
      'prompt': _t('Küçük sürprizler fark yaratır.'),
      'scale_labels': {
        'kind': 'hearts',
        'min': _t('Hiç katılmıyorum'),
        'max': _t('Tamamen katılıyorum'),
      },
    });

    test('1–5 only; a stored zero still reads', () {
      expect(AnswerRules.isValid(hearts, const ScaleAnswer(0)), isFalse);
      for (var v = 1; v <= 5; v++) {
        expect(AnswerRules.isValid(hearts, ScaleAnswer(v)), isTrue);
      }
      expect(AnswerRules.isValid(hearts, const ScaleAnswer(5)), isTrue);
      // Answers from before 1.0.6 can hold 0: they parse and display.
      expect(AnswerValue.fromJson(const {'scale': 0}), const ScaleAnswer(0));
    });
  });

  group('Haftanın Düellosu, live', () {
    Finder pickerOn(String side, String who) => find.descendant(
      of: find.byKey(ValueKey('duel-$side')),
      matching: find.byKey(ValueKey('duel-picker-$who')),
    );

    testWidgets('photos on picked sides; different picks wait; same moves', (
      tester,
    ) async {
      final duel = TwoPhoneDuel();
      final signal = CountingSignal();
      await pumpScreen(
        tester,
        ProviderScope(
          overrides: [
            ...await PlayKit().overrides(),
            duelRepositoryProvider.overrideWithValue(duel),
            duelSignalProvider.overrideWithValue(signal),
          ],
          child: const DuelScreen(),
        ),
      );
      await settle(tester, frames: 3);
      expect(find.text('1 / 63'), findsOneWidget);
      expect(find.byKey(const ValueKey('duel-pickers')), findsNothing);

      // The partner picks the challenger: their photo arrives with Realtime.
      duel.partnerTaps('challenger');
      signal.fire();
      await settle(tester, frames: 3);
      expect(pickerOn('challenger', 'partner'), findsOneWidget);
      expect(pickerOn('leader', 'partner'), findsNothing);

      // I pick the leader: mine shows; different sides do not move on.
      await tester.tap(find.byKey(const ValueKey('duel-leader')));
      await settle(tester, frames: 3);
      expect(pickerOn('leader', 'me'), findsOneWidget);
      expect(pickerOn('challenger', 'partner'), findsOneWidget);
      expect(find.text('1 / 63'), findsOneWidget);
      expect(find.textContaining('Farklı seçtiniz'), findsOneWidget);

      // I switch to the challenger: we agree. Both photos on it, then the
      // next round.
      await tester.tap(find.byKey(const ValueKey('duel-challenger')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(pickerOn('challenger', 'me'), findsOneWidget);
      expect(pickerOn('challenger', 'partner'), findsOneWidget);
      expect(find.text('Anlaştınız'), findsOneWidget);
      await settle(tester, frames: 12);
      expect(find.text('2 / 63'), findsOneWidget);
      expect(find.byKey(const ValueKey('duel-pickers')), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('reopening the duel never stacks subscriptions', (
      tester,
    ) async {
      final signal = CountingSignal();
      final overrides = [
        ...await PlayKit().overrides(),
        duelRepositoryProvider.overrideWithValue(TwoPhoneDuel()),
        duelSignalProvider.overrideWithValue(signal),
      ];
      for (var i = 0; i < 3; i++) {
        await pumpScreen(
          tester,
          ProviderScope(
            key: UniqueKey(),
            overrides: overrides,
            child: DuelScreen(key: UniqueKey()),
          ),
        );
        await settle(tester, frames: 2);
        expect(signal.active, 1, reason: 'one live subscription per screen');
      }
      await pumpScreen(tester, const SizedBox());
      await tester.pump();
      expect(signal.active, 0, reason: 'closing the duel lets go');
    });

    test(
      'one shared channel per name, released with the last listener',
      () async {
        final client = SupabaseClient('http://127.0.0.1:9', 'test-anon-key');
        final channels = BroadcastChannels(client);
        final duel = SupabaseDuelSignal(channels);
        final typing = SupabaseTypingChannel(channels);
        // The same duel twice (a screen reopened on top of itself) and one
        // conversation: two channels, not three.
        final a = duel.changes('c-1').listen((_) {});
        final b = duel.changes('c-1').listen((_) {});
        final t = typing.partnerTyping('act-1').listen((_) {});
        expect(channels.openChannels, 2);
        expect(client.getChannels(), hasLength(2));
        await a.cancel();
        expect(channels.openChannels, 2, reason: 'b still listens');
        await b.cancel();
        await t.cancel();
        expect(channels.openChannels, 0);
        expect(client.getChannels(), isEmpty);
        await client.dispose();
      },
    );
  });
}
