import 'package:atcha/design/design.dart';
import 'package:atcha/features/discuss/domain/discussion.dart';
import 'package:atcha/features/today/presentation/today_screen.dart';
import 'package:atcha/features/today/presentation/widgets/today_loop.dart';
import 'package:atcha/features/together/data/presence.dart';
import 'package:atcha/features/together/data/together_repository.dart';
import 'package:atcha/features/together/domain/together.dart';
import 'package:atcha/features/together/presentation/notes.dart';
import 'package:atcha/features/together/presentation/us_strip.dart';
import 'package:atcha/features/us/weekly/weekly_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/activity_fixtures.dart';
import '../../fakes/daily_ritual_harness.dart';
import '../../fakes/fake_today_repository.dart';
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
      expect(
        DailyMoods.fromJson(const {
          'mine': {'mood': 'nope'},
        }).mine,
        isNull,
      );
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
    testWidgets('the us strip: no mood on it, the partner presence only', (
      t,
    ) async {
      final env = RitualEnv();
      await env.init();
      await pumpScreen(
        t,
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            ...env.overrides,
            togetherRepositoryProvider.overrideWithValue(FakeTogether()),
            partnerPresenceProvider.overrideWith(
              (ref) => Stream.value(PartnerHere.away),
            ),
          ],
          child: const Scaffold(body: UsStrip(statusLine: 'Bugün üç şey var')),
        ),
      );
      expect(find.byKey(const ValueKey('mood-calm')), findsNothing);
      expect(find.byType(AtchaChip), findsNothing);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 2));
    });

    testWidgets(
      'the note box: type, tap the check, and it comes back trimmed',
      (t) async {
        final saved = <String>[];
        final typed = <String>[];
        await pumpScreen(
          t,
          Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: NoteBox(
                sealed: true,
                partnerName: 'Hilal',
                onChanged: typed.add,
                onSave: (v) async {
                  saved.add(v);
                  return true;
                },
              ),
            ),
          ),
        );
        // Nothing to save yet: no check, only the field.
        expect(find.byKey(const ValueKey('answer-note-save')), findsNothing);
        await t.enterText(find.byType(TextField), '  bence haklısın  ');
        await t.pump();
        expect(
          typed.last,
          'bence haklısın',
          reason: 'every keystroke rides along',
        );
        // The sealed line names the partner while you write.
        expect(find.textContaining('Hilal'), findsWidgets);
        await t.tap(find.byKey(const ValueKey('answer-note-save')));
        await t.pumpAndSettle();
        expect(saved, ['bence haklısın']);
        expect(find.byKey(const ValueKey('answer-note-save')), findsNothing);
      },
    );

    testWidgets('the note box: leaving the field saves, a failed save stays '
        'dirty so the check can try again', (t) async {
      var ok = false;
      final saved = <String>[];
      await pumpScreen(
        t,
        Scaffold(
          body: Column(
            children: [
              NoteBox(
                sealed: false,
                partnerName: 'Hilal',
                initial: 'eski not',
                onChanged: (_) {},
                onSave: (v) async {
                  saved.add(v);
                  return ok;
                },
              ),
              const TextField(key: ValueKey('elsewhere')),
            ],
          ),
        ),
      );
      await t.tap(find.byKey(const ValueKey('answer-note-field')));
      await t.pump();
      await t.enterText(
        find.byKey(const ValueKey('answer-note-field')),
        'yeni not',
      );
      await t.pump();
      await t.tap(find.byKey(const ValueKey('elsewhere')));
      await t.pumpAndSettle();
      expect(saved, ['yeni not'], reason: 'leaving the field commits');
      expect(
        find.byKey(const ValueKey('answer-note-save')),
        findsOneWidget,
        reason: 'refused: still dirty',
      );
      ok = true;
      await t.tap(find.byKey(const ValueKey('answer-note-save')));
      await t.pumpAndSettle();
      expect(saved, ['yeni not', 'yeni not']);
      expect(find.byKey(const ValueKey('answer-note-save')), findsNothing);
    });
  });

  group('the day closes warmly', () {
    testWidgets('closure: conversation first, the week as a gentle rhythm, '
        'and a reason to return tomorrow', (t) async {
      final env = RitualEnv();
      await env.init();
      await pumpScreen(
        t,
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            ...env.overrides,
            weeklyOverviewProvider.overrideWith(
              (ref) async => WeeklyOverview({
                'current': {
                  'week_start': '2026-09-28',
                  'days': [
                    {'count': 2},
                    {'count': 0},
                    {'count': 1},
                    {'count': 0},
                    {'count': 0},
                    {'count': 0},
                    {'count': 0},
                  ],
                },
                'history': <Object>[],
              }),
            ),
          ],
          child: Scaffold(
            body: SingleChildScrollView(
              child: TodayClosureCard(onOpenConversation: () {}),
            ),
          ),
        ),
      );
      await t.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const ValueKey('today-closure-open')), findsOneWidget);
      // Positive framing only: how many days you were together, never a
      // count of what was missed.
      expect(find.text('Bu hafta 2 gün birlikte cevapladınız'), findsOneWidget);
      expect(find.text('Yarın sizi yeni bir soru bekliyor.'), findsOneWidget);
    });

    testWidgets('before the day is done the week shows quietly, after the '
        'first paint (never at start)', (t) async {
      final env = RitualEnv(
        today: FakeTodayRepository(payload: Fixtures.todayPayload()),
      );
      await env.init();
      await pumpScreen(
        t,
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            ...env.overrides,
            weeklyOverviewProvider.overrideWith(
              (ref) async => WeeklyOverview({
                'current': {
                  'week_start': '2026-09-28',
                  'days': [
                    {'count': 1},
                    {'count': 0},
                    {'count': 0},
                    {'count': 0},
                    {'count': 0},
                    {'count': 0},
                    {'count': 0},
                  ],
                },
                'history': <Object>[],
              }),
            ),
          ],
          child: const TodayScreen(),
        ),
      );
      await t.pump(const Duration(milliseconds: 600));
      expect(find.byKey(const ValueKey('today-rhythm')), findsNothing);
      await t.pump(const Duration(seconds: 2));
      await t.pump(const Duration(milliseconds: 600));
      expect(find.byType(TodayRhythmFooter), findsOneWidget);
      expect(find.byKey(const ValueKey('today-rhythm')), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 2));
    });
  });
}
