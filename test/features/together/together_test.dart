import 'package:atcha/design/design.dart';
import 'package:atcha/features/discuss/domain/discussion.dart';
import 'package:atcha/features/today/presentation/widgets/today_closure.dart';
import 'package:atcha/features/together/data/presence.dart';
import 'package:atcha/features/together/data/together_repository.dart';
import 'package:atcha/features/together/domain/together.dart';
import 'package:atcha/features/together/presentation/notes.dart';
import 'package:atcha/features/together/presentation/us_strip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/daily_ritual_harness.dart';
import '../../helpers/pump.dart';

class FakeTogether implements TogetherRepository {
  final calls = <String>[];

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
  Future<TalkTopic> createTalkTopic({
    String? topic,
    DateTime? at,
    String? activityId,
    String? itemId,
  }) async {
    calls.add('create:${topic ?? ''}:${at?.hour ?? ''}:${activityId ?? ''}');
    return TalkTopic(
      id: 't2',
      createdByMe: true,
      topicText: topic,
      atTime: at,
      activityId: activityId,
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
    testWidgets('closure: the conversation first, three ways to begin it, and '
        'no count of what was missed', (t) async {
      final tapped = <String>[];
      var opened = 0;
      await pumpScreen(
        t,
        Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: TodayClosurePaper(
              prompt: 'Bizim bir şarkımız olsa hangisi olurdu?',
              onOpen: () => opened++,
              onStarter: tapped.add,
            ),
          ),
        ),
      );
      await t.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const ValueKey('today-closure')), findsOneWidget);
      expect(find.text('Neden bunu seçtin?'), findsOneWidget);
      await t.tap(find.text('Bunu bilmiyordum'));
      expect(tapped, ['Bunu bilmiyordum']);
      expect(opened, 0, reason: 'a chip is not a tap on the paper');
      await t.tap(find.text('Bizim bir şarkımız olsa hangisi olurdu?'));
      expect(opened, 1);
      // Positive framing only: nothing here counts what was missed.
      expect(find.textContaining('kaçırd'), findsNothing);
    });
  });
}
