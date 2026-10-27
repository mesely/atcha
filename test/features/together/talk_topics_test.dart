import 'package:atcha/design/design.dart';
import 'package:atcha/features/discuss/domain/discussion.dart';
import 'package:atcha/features/discuss/presentation/discussion_screen.dart';
import 'package:atcha/features/discuss/presentation/widgets/konus_row.dart';
import 'package:atcha/features/discuss/presentation/widgets/talk_topic_cards.dart';
import 'package:atcha/features/together/data/together_repository.dart';
import 'package:atcha/features/together/domain/talk_clock.dart';
import 'package:atcha/features/together/domain/together.dart';
import 'package:atcha/features/together/presentation/talk_topic_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import '../../fakes/activity_fixtures.dart';
import '../../fakes/daily_ritual_harness.dart';
import '../../fakes/fake_together_repository.dart';
import '../../helpers/pump.dart';

TalkTopic _topic({
  String id = 't1',
  String? text,
  DateTime? at,
  String? activity,
  bool mine = true,
  Map<String, String>? prompt,
}) => TalkTopic.fromJson({
  'id': id,
  'activity_id': activity,
  'created_by_me': mine,
  'topic_text': text,
  'at_time': at?.toUtc().toIso8601String(),
  'prompt': ?prompt,
});

void main() {
  group('the clock, said the Turkish way', () {
    test('a time carries the ending its last spoken word asks for', () {
      String at(int h, int m) => talkClockAt(DateTime(2026, 10, 1, h, m));
      expect(at(21, 0), "21.00'de"); // yirmi bir
      expect(at(20, 30), "20.30'da"); // yirmi otuz
      expect(at(19, 15), "19.15'te"); // on dokuz on beş
      expect(at(22, 40), "22.40'ta"); // yirmi iki kırk
      expect(at(18, 0), "18.00'de"); // on sekiz
      expect(at(23, 0), "23.00'te"); // yirmi üç
      expect(at(16, 0), "16.00'da"); // on altı
      expect(at(10, 0), "10.00'da"); // on
      expect(at(9, 5), "09.05'te"); // dokuz sıfır beş
      expect(at(7, 0), "07.00'de"); // yedi
    });

    test(
      'the next time the clock shows an hour: today if ahead, else tomorrow',
      () {
        final now = DateTime(2026, 10, 1, 9, 30);
        expect(nextClock(now, 21, 0), DateTime(2026, 10, 1, 21));
        expect(nextClock(now, 9, 0), DateTime(2026, 10, 2, 9));
        // A minute from now is too near to mean today.
        expect(nextClock(now, 9, 30), DateTime(2026, 10, 2, 9, 30));
      },
    );

    test('a day is tonight, today, tomorrow or later, by the calendar', () {
      final now = DateTime(2026, 10, 1, 9, 30);
      expect(talkWhen(DateTime(2026, 10, 1, 21), now), TalkWhen.tonight);
      expect(talkWhen(DateTime(2026, 10, 1, 14), now), TalkWhen.today);
      expect(talkWhen(DateTime(2026, 10, 2, 8), now), TalkWhen.tomorrow);
      expect(talkWhen(DateTime(2026, 10, 5, 21), now), TalkWhen.later);
      expect(talkWhen(null, now), TalkWhen.none);
    });
  });

  group('a saved conversation', () {
    test('a topic alone, a time alone or only the result are each enough', () {
      final text = _topic(text: '  Hafta sonunu konuşalım ');
      expect(text.topicText, 'Hafta sonunu konuşalım');
      expect(text.hasContext, isFalse);
      expect(text.contextOnly, isFalse);

      final time = _topic(at: DateTime(2026, 10, 1, 21));
      expect(time.atTime, isNotNull);
      expect(time.topicText, isNull);

      final result = _topic(activity: 'a1', prompt: {'tr': 'Bir soru'});
      expect(result.hasContext, isTrue);
      expect(result.contextOnly, isTrue);
      expect(result.category, isNull);
    });

    test(
      'a row from before the free topics (an activity, no words) reads on',
      () {
        final old = TalkTopic.fromJson(const {
          'id': 'o',
          'activity_id': 'x',
          'created_by_me': false,
          'category': 'game',
          'talked_at': null,
        });
        expect(old.open, isTrue);
        expect(old.category, DiscussionCategory.game);
        expect(old.topicText, isNull);
      },
    );

    test(
      'a conversation row keeps tonight\'s topic when anything else changes',
      () {
        final row = DiscussionSummary.fromJson(const {
          'id': 'a',
          'kind': 'daily',
          'category': 'question',
          'total': 1,
          'my_answered': 1,
          'partner_answered': 1,
          'revealed': 1,
          'unread': true,
          'unread_count': 2,
          'talk_topic': {'id': 't1', 'created_by_me': true},
        });
        final next = row.copyWith(
          messageCount: 4,
          unread: false,
          unreadCount: 0,
        );
        expect(next.talkTopic?.id, 't1');
        expect(next.unread, isFalse);
        expect(next.unreadCount, 0);
        expect(row.copyWith(clearTalkTopic: true).talkTopic, isNull);
      },
    );
  });

  group('the "Konuşalım mı?" sheet', () {
    late RitualEnv env;
    late FakeTogetherRepository together;
    TalkTopic? result;

    Future<void> open(
      WidgetTester t, {
      String? activityId,
      String? itemId,
      String? contextTitle,
      double textScale = 1,
      AtchaDevice device = AtchaDevice.standard,
    }) async {
      env = RitualEnv(
        extra: [togetherRepositoryProvider.overrideWithValue(together)],
      );
      await env.init();
      result = null;
      // The scope sits above the navigator, as in the app: a sheet is a
      // route and must find the same providers.
      await pumpScreen(
        t,
        Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () async {
                  result = await showTalkTopicSheet(
                    context,
                    activityId: activityId,
                    itemId: itemId,
                    contextTitle: contextTitle,
                  );
                },
                child: const Text('aç'),
              ),
            ),
          ),
        ),
        overrides: env.overrides,
        textScale: textScale,
        device: device,
      );
      await t.tap(find.text('aç'));
      await t.pumpAndSettle();
    }

    AtButton save(WidgetTester t) =>
        t.widget<AtButton>(find.byKey(const ValueKey('talk-save')));

    setUp(() => together = FakeTogetherRepository());

    testWidgets('empty, it cannot be saved; a few words are enough', (t) async {
      await open(t);
      expect(find.text('Konuşalım mı?'), findsOneWidget);
      expect(save(t).onPressed, isNull);
      await t.enterText(
        find.byKey(const ValueKey('talk-topic-field')),
        'Hafta sonunu konuşalım',
      );
      await t.pump();
      expect(save(t).onPressed, isNotNull);
      await t.tap(find.byKey(const ValueKey('talk-save')));
      await t.pumpAndSettle();
      expect(together.calls.single, 'create:Hafta sonunu konuşalım:-:-:-');
      expect(result?.topicText, 'Hafta sonunu konuşalım');
      expect(find.text('Konuşalım mı?'), findsNothing, reason: 'it closed');
    });

    testWidgets('a time alone is enough, and it is said in full', (t) async {
      await open(t);
      await t.tap(find.byKey(const ValueKey('talk-when-tonight')));
      await t.pump();
      // The day first, then the time with its own ending.
      expect(find.text("Bu akşam 21.00'de konuşalım mı?"), findsOneWidget);
      expect(save(t).onPressed, isNotNull);
      // A second tap takes the time back.
      await t.tap(find.byKey(const ValueKey('talk-when-tonight')));
      await t.pump();
      expect(find.byKey(const ValueKey('talk-preview')), findsNothing);
      expect(save(t).onPressed, isNull);
      await t.tap(find.byKey(const ValueKey('talk-when-tomorrow')));
      await t.pump();
      expect(find.text("Yarın 21.00'de konuşalım mı?"), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('talk-save')));
      await t.pumpAndSettle();
      expect(together.calls.single, 'create:-:2.21:-:-');
      expect(result?.atTime?.hour, 21);
    });

    testWidgets('the result it comes from is enough, and is named', (t) async {
      await open(
        t,
        activityId: 'a1',
        itemId: 'i1',
        contextTitle: 'Birlikte en çok güldüğümüz an?',
      );
      expect(find.text('Birlikte en çok güldüğümüz an?'), findsOneWidget);
      expect(save(t).onPressed, isNotNull);
      await t.tap(find.byKey(const ValueKey('talk-save')));
      await t.pumpAndSettle();
      expect(together.calls.single, 'create:-:-:a1:i1');
    });

    testWidgets('three already open: it says so gently and stays open', (
      t,
    ) async {
      together.failCreate = const PostgrestException(
        message: 'limit_reached',
        code: 'P0001',
      );
      await open(t);
      await t.enterText(
        find.byKey(const ValueKey('talk-topic-field')),
        'Bir şey',
      );
      await t.pump();
      await t.tap(find.byKey(const ValueKey('talk-save')));
      await t.pumpAndSettle();
      expect(find.text('En fazla üç konu ayırabilirsiniz.'), findsOneWidget);
      expect(find.text('Konuşalım mı?'), findsOneWidget);
      expect(result, isNull);
    });

    testWidgets('compact phone at twice the text: nothing overflows', (
      t,
    ) async {
      await open(
        t,
        activityId: 'a1',
        contextTitle: 'Birlikte en çok güldüğümüz an?',
        textScale: 2,
        device: AtchaDevice.small,
      );
      await t.tap(find.byKey(const ValueKey('talk-when-tomorrow')));
      await t.pump();
      expect(t.takeException(), isNull);
    });
  });

  group('Konuş: what you saved to talk about', () {
    late FakeTogetherRepository together;

    Future<RitualEnv> show(WidgetTester t, List<TalkTopic> topics) async {
      together = FakeTogetherRepository()..pins = KonusPins(tonight: topics);
      final env = RitualEnv(
        extra: [togetherRepositoryProvider.overrideWithValue(together)],
      );
      await env.init();
      await pumpScreen(
        t,
        env.scope(
          const Scaffold(
            body: SingleChildScrollView(
              padding: EdgeInsets.all(24),
              child: TalkTopicsSection(),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      return env;
    }

    testWidgets('each is a card in plain words: when, what, who saved it', (
      t,
    ) async {
      await show(t, [
        // Today, 21.00 (Fixtures.now is 09:30 on 1 October).
        _topic(text: 'Hafta sonunu konuşalım', at: DateTime(2026, 10, 1, 21)),
        _topic(id: 't2', at: DateTime(2026, 10, 2, 18), mine: false),
        _topic(
          id: 't3',
          activity: 'a1',
          prompt: {'tr': 'Birlikte en çok güldüğümüz an?'},
          mine: false,
        ),
      ]);
      expect(find.text('BU AKŞAM'), findsOneWidget);
      expect(find.text('Hafta sonunu konuşalım'), findsOneWidget);
      // The question particle stays with the word before it (a no-break
      // space), the clock in the serif italic.
      expect(find.text("21.00'de konuşalım\u00A0mı?"), findsOneWidget);
      expect(find.text('Bu saati siz seçtiniz'), findsOneWidget);
      // A time alone asks the question itself.
      expect(find.text('YARIN'), findsOneWidget);
      expect(find.text("18.00'de konuşalım\u00A0mı?"), findsOneWidget);
      expect(find.text('Hilal bu saati seçti'), findsOneWidget);
      // Only the result: the way back to it, not a task.
      expect(find.text('SONRA DÖNELİM DEDİĞİNİZ'), findsOneWidget);
      expect(find.text('Birlikte en çok güldüğümüz an?'), findsOneWidget);
      expect(find.text('Hilal ayırdı'), findsOneWidget);
      // Nothing red, nothing late: no overdue state exists.
      expect(find.textContaining('gecik'), findsNothing);
    });

    testWidgets('one tap on "Konuştuk" closes it', (t) async {
      await show(t, [_topic(text: 'Taşınmayı konuşalım')]);
      expect(find.byType(TalkTopicCard), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('talk-done')));
      await t.pumpAndSettle();
      expect(together.calls, ['finish:t1:true']);
      expect(find.byType(TalkTopicCard), findsNothing);
    });

    testWidgets('nothing at all when nothing is saved or all are talked', (
      t,
    ) async {
      await show(t, [
        TalkTopic.fromJson(const {
          'id': 'x',
          'created_by_me': true,
          'topic_text': 'Eski konu',
          'talked_at': '2026-09-30T20:00:00Z',
        }),
      ]);
      expect(find.byType(TalkTopicCard), findsNothing);
      expect(find.text('Eski konu'), findsNothing);
    });

    testWidgets('compact phone at twice the text: cards hold', (t) async {
      together = FakeTogetherRepository()
        ..pins = KonusPins(
          tonight: [
            _topic(
              text:
                  'İstanbul’a taşınmayı ve ailelerimizle ne zaman '
                  'konuşacağımızı konuşalım',
              at: DateTime(2026, 10, 1, 21),
            ),
          ],
        );
      final env = RitualEnv(
        extra: [togetherRepositoryProvider.overrideWithValue(together)],
      );
      await env.init();
      await pumpScreen(
        t,
        env.scope(
          const Scaffold(
            body: SingleChildScrollView(
              padding: EdgeInsets.all(24),
              child: TalkTopicsSection(),
            ),
          ),
        ),
        textScale: 2,
        device: AtchaDevice.small,
      );
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(find.byKey(const ValueKey('talk-done')), findsOneWidget);
    });
  });

  group('on a result: "Sonra konuşalım mı?"', () {
    DiscussionDetail detail({
      Map<String, Object?>? talkTopic,
      bool revealed = true,
    }) => DiscussionDetail.fromJson({
      'id': 'a1',
      'kind': 'daily',
      'category': 'question',
      'day': '2026-10-01',
      'prompt': const {'tr': 'En sevdiğin ortak anımız hangisi?'},
      'total': 1,
      'my_answered': 1,
      'partner_answered': 1,
      'revealed': revealed ? 1 : 0,
      'can_discuss': true,
      'message_count': 0,
      'talk_topic': talkTopic,
      'items': [
        {
          'id': 'i1',
          'activity_id': 'a1',
          'format': 'text',
          'mode': 'match',
          'prompt': const {'tr': 'En sevdiğin ortak anımız hangisi?'},
          'mine': const {'text': 'İlk tatilimiz.'},
          'partner': const {'text': 'Kampa gittiğimiz gece.'},
          'partner_answered': true,
          'revealed': revealed,
        },
      ],
      'messages': const [],
    });

    Future<(RitualEnv, FakeTogetherRepository)> open(
      WidgetTester t,
      DiscussionDetail d,
    ) async {
      final together = FakeTogetherRepository();
      final env = RitualEnv(
        extra: [togetherRepositoryProvider.overrideWithValue(together)],
      );
      await env.init();
      env.discussion.details['a1'] = d;
      await pumpScreen(
        t,
        const DiscussionScreen(activityId: 'a1'),
        overrides: env.overrides,
      );
      await t.pumpAndSettle();
      return (env, together);
    }

    testWidgets('one tap opens the sheet with the result attached, and one '
        'more keeps it', (t) async {
      final (env, together) = await open(t, detail());
      expect(find.text('Sonra konuşalım mı?'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('talk-later')));
      await t.pumpAndSettle();
      expect(find.text('Konuşalım mı?'), findsOneWidget);
      // The result is named in the sheet; no more is asked of you.
      expect(find.text('En sevdiğin ortak anımız hangisi?'), findsWidgets);
      await t.tap(find.byKey(const ValueKey('talk-save')));
      await t.pumpAndSettle();
      expect(together.calls.single, 'create:-:-:a1:i1');
      expect(env.discussion.gets, greaterThan(1), reason: 'the chip re-reads');
    });

    testWidgets('once kept it says so, and "Konuştuk" closes it', (t) async {
      final (_, together) = await open(
        t,
        detail(talkTopic: {'id': 't9', 'created_by_me': true}),
      );
      expect(find.text('Sonra konuşalım mı?'), findsNothing);
      expect(find.text('Sonraya ayrıldı'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('talk-later-done')));
      await t.pumpAndSettle();
      expect(together.calls, ['finish:t9:true']);
    });

    testWidgets('nothing is offered before the result is open', (t) async {
      await open(t, detail(revealed: false));
      expect(find.byKey(const ValueKey('talk-later')), findsNothing);
      expect(find.text('Sonraya ayrıldı'), findsNothing);
    });
  });

  test('konusPinsProvider reads the server pins', () async {
    final together = FakeTogetherRepository()
      ..pins = KonusPins(tonight: [_topic(text: 'x')]);
    final container = ProviderContainer(
      overrides: [togetherRepositoryProvider.overrideWithValue(together)],
    );
    addTearDown(container.dispose);
    final pins = await container.read(konusPinsProvider.future);
    expect(pins.tonight.single.topicText, 'x');
    expect(Fixtures.now.year, 2026);
  });
}
