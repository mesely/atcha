import 'package:atcha/design/design.dart';
import 'package:atcha/features/discuss/domain/discussion.dart';
import 'package:atcha/features/together/data/presence.dart';
import 'package:atcha/features/together/data/together_repository.dart';
import 'package:atcha/features/together/domain/together.dart';
import 'package:atcha/features/together/presentation/mood.dart';
import 'package:atcha/features/together/presentation/notes.dart';
import 'package:atcha/features/together/presentation/tonight.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/daily_ritual_harness.dart';
import '../../helpers/pump.dart';

class FakeTogether implements TogetherRepository {
  final calls = <String>[];
  DailyMoods moods = const DailyMoods();

  @override
  Future<DailyMoods> setMood(Mood? mood, {MoodNeed? need}) async {
    calls.add('mood:${mood?.wire}:${need?.wire}');
    return moods = DailyMoods(
      mine: mood == null ? null : DailyMood(mood: mood, need: need),
      partner: moods.partner,
    );
  }

  @override
  Future<DailyMoods> replyMood(MoodReply? reply) async {
    calls.add('reply:${reply?.wire}');
    final p = moods.partner!;
    return moods = DailyMoods(
      mine: moods.mine,
      partner: DailyMood(mood: p.mood, need: p.need, reply: reply),
    );
  }

  @override
  Future<TalkTopic> markTalkTopic(String activityId, {String? itemId}) async {
    calls.add('mark:$activityId');
    return TalkTopic(
      id: 't1',
      activityId: activityId,
      createdByMe: true,
      category: DiscussionCategory.question,
    );
  }

  @override
  Future<void> finishTalkTopic(String id, {required bool done}) async =>
      calls.add('finish:$id:$done');

  @override
  Future<void> setAnswerNote(String itemId, String note) async =>
      calls.add('note:$itemId');

  @override
  Future<KonusPins> konusPins() async => const KonusPins();
}

void main() {
  group('domain', () {
    test('a state parses with its need and the partner reply', () {
      final m = DailyMoods.fromJson(const {
        'mine': {'mood': 'tired', 'need': 'quiet'},
        'partner': {'mood': 'bright', 'reply': 'heart'},
      });
      expect(m.mine?.mood, Mood.tired);
      expect(m.mine?.need, MoodNeed.quiet);
      expect(m.partner?.reply, MoodReply.heart);
      expect(DailyMoods.fromJson(null).mine, isNull);
      expect(DailyMoods.fromJson(const {'mine': {'mood': 'nope'}}).mine, isNull);
    });

    test('tonight topics: open ones first, talked ones do not count', () {
      final pins = KonusPins.fromJson(const {
        'turn': <Object>[],
        'tonight': [
          {
            'id': 'a',
            'activity_id': 'x',
            'created_by_me': true,
            'talked_at': '2026-10-25T18:00:00Z',
          },
        ],
      });
      expect(pins.tonight.single.open, isFalse);
      expect(pins.isEmpty, isTrue);
    });

    test('a topic never carries an answer, only where it came from', () {
      final t = TalkTopic.fromJson(const {
        'id': 'a',
        'activity_id': 'x',
        'created_by_me': false,
        'prompt': {'tr': 'Bir soru'},
      });
      expect(t.createdByMe, isFalse);
      expect(t.open, isTrue);
    });
  });

  group('presence', () {
    test('a screen pushes its surface and the one below returns', () {
      final s = PresenceSurfaces();
      final a = Object();
      final b = Object();
      expect(s.value, PresenceSurface.app);
      s.push(a, PresenceSurface.activity('r1'));
      s.push(b, PresenceSurface.item('i1'));
      expect(s.value, 'item:i1');
      s.pop(b);
      expect(s.value, 'activity:r1');
      s.pop(a);
      expect(s.value, PresenceSurface.app);
    });

    test('the partner is on a surface only while in the app', () {
      const here = PartnerHere(inApp: true, surface: 'item:i1');
      expect(here.on('item:i1'), isTrue);
      expect(here.on('item:i2'), isFalse);
      expect(PartnerHere.away.on('item:i1'), isFalse);
    });
  });

  group('widgets', () {
    testWidgets('Günün hâli: one tap sets it, the partner gets one-tap replies', (
      t,
    ) async {
      final env = RitualEnv();
      await env.init();
      final repo = FakeTogether()
        ..moods = const DailyMoods(
          partner: DailyMood(mood: Mood.heavy, need: MoodNeed.hug),
        );
      await pumpScreen(
        t,
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            ...env.overrides,
            togetherRepositoryProvider.overrideWithValue(repo),
            partnerPresenceProvider.overrideWith(
              (ref) => Stream.value(PartnerHere.away),
            ),
          ],
          child: Scaffold(body: UsStrip(moods: repo.moods)),
        ),
      );
      await t.tap(find.byKey(const ValueKey('mood-calm')));
      await t.pump(const Duration(milliseconds: 100));
      expect(repo.calls, ['mood:calm:null']);
      // The partner's state is shown with three quiet replies.
      expect(find.byType(AtchaChip), findsNWidgets(3));
      expect(find.byKey(const ValueKey('mood-calm')), findsNothing);
      await t.tap(find.byType(AtchaChip).first);
      await t.pump(const Duration(milliseconds: 100));
      expect(repo.calls.last, 'reply:here');
    });

    testWidgets('a note: empty cannot be saved; text comes back trimmed', (
      t,
    ) async {
      String? result;
      await pumpScreen(
        t,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showAnswerNoteSheet(
              context,
              partnerName: 'Hilal',
            ),
            child: const Text('open'),
          ),
        ),
      );
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
      // Sealed copy names the partner; nothing is revealed here.
      expect(find.textContaining('Hilal'), findsWidgets);
      await t.enterText(find.byType(TextField), '  bence haklısın  ');
      await t.pump();
      await t.tap(find.text('Kaydet'));
      await t.pumpAndSettle();
      expect(result, 'bence haklısın');
    });

    testWidgets('tonight: "Konuştuk" finishes the topic', (t) async {
      final env = RitualEnv();
      await env.init();
      final repo = FakeTogether();
      await pumpScreen(
        t,
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            ...env.overrides,
            togetherRepositoryProvider.overrideWithValue(repo),
          ],
          child: const Scaffold(
            body: TalkTopicAction(
              activityId: 'r1',
              topic: TalkTopicRef(id: 't9', createdByMe: true),
            ),
          ),
        ),
      );
      await t.tap(find.text('Konuştuk'));
      await t.pump(const Duration(milliseconds: 200));
      expect(repo.calls, contains('finish:t9:true'));
    });
  });
}
