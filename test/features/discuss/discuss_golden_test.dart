@Tags(['golden'])
library;

import 'package:atcha/design/art/art.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/discuss/domain/discussion.dart';
import 'package:atcha/features/discuss/presentation/discuss_screen.dart';
import 'package:atcha/features/discuss/presentation/discussion_screen.dart';
import 'package:atcha/features/together/data/together_repository.dart';
import 'package:atcha/features/together/domain/together.dart';
import 'package:atcha/features/together/presentation/talk_topic_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/daily_ritual_harness.dart';
import '../../fakes/fake_discussion_repository.dart';
import '../../fakes/fake_together_repository.dart';
import '../../helpers/golden.dart';
import '../../helpers/pump.dart';
import '../play/play_test_harness.dart';

/// Konuş, a result with its conversation, and the "Konuşalım mı?" sheet,
/// rendered with real fonts. Output: test/features/discuss/goldens/*.png
///
/// Konuş follows the play harness clock (2 October 2026, 10:00); messages sit
/// at fixed times of the real "today", so their day line and their clock times
/// never change between runs.
final _now = DateTime(2026, 10, 2, 10);

String _ago(int minutes) =>
    _now.subtract(Duration(minutes: minutes)).toUtc().toIso8601String();

String _today(int hour, int minute) {
  final n = DateTime.now();
  return DateTime(
    n.year,
    n.month,
    n.day,
    hour,
    minute,
  ).toUtc().toIso8601String();
}

Map<String, Object?> _message(
  String id,
  String body, {
  required bool mine,
  required String at,
  List<Map<String, Object?>> reactions = const [],
}) => {
  'id': id,
  'activity_id': 'a1',
  'user_id': mine ? 'u-selman' : 'u-hilal',
  'body': body,
  'client_id': id,
  'created_at': at,
  'mine': mine,
  'reactions': reactions,
};

Map<String, Object?> _item(
  String id,
  String prompt, {
  required Map<String, Object?> mine,
  required Map<String, Object?> partner,
  String format = 'text',
  List<Map<String, Object?>> options = const [],
  String? mineNote,
  String? partnerNote,
}) => {
  'id': id,
  'activity_id': 'a1',
  'format': format,
  'mode': 'match',
  'prompt': {'tr': prompt},
  'options': options,
  'mine': mine,
  'partner': partner,
  'partner_answered': true,
  'revealed': true,
  'mine_note': ?mineNote,
  'partner_note': ?partnerNote,
};

DiscussionDetail _detail({
  required List<Map<String, Object?>> items,
  List<Map<String, Object?>> messages = const [],
  Map<String, Object?>? talkTopic,
  String kind = 'daily',
  String? gameTypeId,
  int unread = 0,
}) => DiscussionDetail.fromJson({
  'id': 'a1',
  'kind': kind,
  'category': 'question',
  'day': '2026-10-01',
  'at': _ago(20),
  'game_type_id': gameTypeId,
  'prompt': items.first['prompt'],
  'total': items.length,
  'my_answered': items.length,
  'partner_answered': items.length,
  'revealed': items.length,
  'can_discuss': true,
  'message_count': messages.length,
  'unread_count': unread,
  'talk_topic': talkTopic,
  'items': items,
  'messages': messages,
});

DiscussionSummary _row(
  String id,
  String prompt, {
  Map<String, Object?>? last,
  int unread = 0,
  Map<String, Object?>? talkTopic,
  String? partnerAt,
}) => DiscussionSummary.fromJson({
  'id': id,
  'kind': 'daily',
  'category': 'question',
  'day': '2026-10-01',
  'at': partnerAt ?? _ago(30),
  'latest_partner_action_at': partnerAt ?? _ago(30),
  'prompt': {'tr': prompt},
  'total': 1,
  'my_answered': 1,
  'partner_answered': 1,
  'revealed': 1,
  'message_count': last == null ? 0 : 3,
  'reactions': const [],
  'last_message': ?last,
  'unread': unread > 0,
  'unread_count': unread,
  'talk_topic': talkTopic,
});

TalkTopic _topic(
  String id, {
  String? text,
  DateTime? at,
  String? activity,
  bool mine = true,
  String? prompt,
}) => TalkTopic.fromJson({
  'id': id,
  'activity_id': activity,
  'created_by_me': mine,
  'topic_text': text,
  'at_time': at?.toUtc().toIso8601String(),
  'prompt': prompt == null ? null : {'tr': prompt},
});

void main() {
  installTolerantGoldenComparator();
  setUp(() => loveClock = () => _now);
  tearDown(() => loveClock = DateTime.now);

  Future<void> shot(String name) => expectLater(
    find.byType(WidgetsApp).first,
    matchesGoldenFile('goldens/$name.png'),
  );

  Future<void> konus(
    WidgetTester t,
    String name, {
    AtchaThemeVariant variant = AtchaThemeVariant.red,
    AtchaDevice device = AtchaDevice.standard,
    double textScale = 1,
  }) async {
    final repo = FakeDiscussionRepository()
      ..rows.addAll([
        // Your partner spoke 25 minutes ago... and you answered 5 minutes
        // ago: the row says 5 minutes, the latest of the two.
        _row(
          'r1',
          'Birlikte en çok güldüğümüz an?',
          last: {'body': 'Bunu çok sevdim', 'mine': true, 'at': _ago(5)},
          partnerAt: _ago(25),
        ),
        _row(
          'r2',
          'Aileyle sınır koymak sana en zor ne zaman geldi?',
          last: {
            'body': 'Annenle ilk buluşmamız',
            'mine': false,
            'at': _ago(70),
          },
          unread: 2,
          partnerAt: _ago(70),
        ),
        _row(
          'r3',
          'Hesabı kim öder sorusuna aramızdaki cevap ne?',
          partnerAt: _now
              .subtract(const Duration(days: 1))
              .toUtc()
              .toIso8601String(),
        ),
      ]);
    final together = FakeTogetherRepository()
      ..pins = KonusPins(
        tonight: [
          _topic(
            't1',
            text: 'Hafta sonunu konuşalım',
            at: DateTime(2026, 10, 2, 21),
          ),
          _topic(
            't2',
            activity: 'r2',
            mine: false,
            prompt: 'Aileyle sınır koymak',
          ),
        ],
      );
    final kit = PlayKit(discussion: repo);
    await pumpScreen(
      t,
      const DiscussScreen(),
      overrides: [
        ...await kit.overrides(),
        togetherRepositoryProvider.overrideWithValue(together),
      ],
      device: device,
      variant: variant,
      textScale: textScale,
      forGolden: true,
    );
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    await settleImages(t);
    expect(t.takeException(), isNull);
    await shot(name);
    debugDisableShadows = true;
  }

  testWidgets('Konuş red', (t) => konus(t, 'konus_red'));
  testWidgets(
    'Konuş yellow',
    (t) => konus(t, 'konus_yellow', variant: AtchaThemeVariant.yellow),
  );
  testWidgets(
    'Konuş compact, large text',
    (t) => konus(
      t,
      'konus_compact_text2x',
      device: AtchaDevice.small,
      textScale: 2,
    ),
  );

  Future<void> thread(
    WidgetTester t,
    String name,
    DiscussionDetail detail, {
    AtchaThemeVariant variant = AtchaThemeVariant.red,
    AtchaDevice device = AtchaDevice.standard,
    double textScale = 1,
  }) async {
    final env = RitualEnv(
      extra: [
        togetherRepositoryProvider.overrideWithValue(FakeTogetherRepository()),
      ],
    );
    await env.init();
    env.discussion.details['a1'] = detail;
    await pumpScreen(
      t,
      const DiscussionScreen(activityId: 'a1'),
      overrides: env.overrides,
      device: device,
      variant: variant,
      textScale: textScale,
      forGolden: true,
    );
    for (var i = 0; i < 8; i++) {
      await t.pump(const Duration(milliseconds: 60));
    }
    await settleImages(t);
    expect(t.takeException(), isNull);
    await shot(name);
    debugDisableShadows = true;
  }

  // A short answer beside a long one: the two faces stay level.
  final single = _detail(
    items: [
      _item(
        'i1',
        'Bu hafta sonu birlikte ne yapmak isterdin?',
        mine: {'text': 'Uzun bir yürüyüş.'},
        partner: {
          'text':
              'Sabah geç kalkıp kahvaltıyı uzatmak, sonra sahilde yürüyüp '
              'akşam eve dönmeden bir yerde çay içmek.',
        },
        mineNote: 'Yağmur yağmazsa.',
      ),
    ],
    messages: [
      _message(
        'm1',
        'Sahilde yürümek çok iyi olur',
        mine: false,
        at: _today(8, 41),
      ),
      _message(
        'm2',
        'Evet, çay da içeriz',
        mine: true,
        at: _today(8, 44),
        reactions: [
          {
            'emoji': '❤️',
            'count': 1,
            'mine': false,
            'user_ids': ['u-hilal'],
          },
        ],
      ),
    ],
  );

  testWidgets(
    'Result, one question red',
    (t) => thread(t, 'thread_single_red', single),
  );
  testWidgets(
    'Result, one question yellow',
    (t) => thread(
      t,
      'thread_single_yellow',
      single,
      variant: AtchaThemeVariant.yellow,
    ),
  );
  testWidgets(
    'Result, one question compact, large text',
    (t) => thread(
      t,
      'thread_single_compact_text2x',
      single,
      device: AtchaDevice.small,
      textScale: 2,
    ),
  );

  final round = _detail(
    kind: 'game',
    gameTypeId: 'this_or_that',
    items: [
      _item(
        'i1',
        'Deniz mi, dağ mı?',
        format: 'choice',
        options: const [
          {
            'id': 'a',
            'label': {'tr': 'Deniz'},
          },
          {
            'id': 'b',
            'label': {'tr': 'Dağ'},
          },
        ],
        mine: {'choice': 'a'},
        partner: {'choice': 'a'},
      ),
      _item(
        'i2',
        'Sabah mı, akşam mı?',
        format: 'choice',
        options: const [
          {
            'id': 'a',
            'label': {'tr': 'Sabah'},
          },
          {
            'id': 'b',
            'label': {'tr': 'Akşam'},
          },
        ],
        mine: {'choice': 'a'},
        partner: {'choice': 'b'},
      ),
      _item(
        'i3',
        'Tatilde plan mı, plansızlık mı?',
        format: 'choice',
        options: const [
          {
            'id': 'a',
            'label': {'tr': 'Plan yapmak'},
          },
          {
            'id': 'b',
            'label': {'tr': 'Akışına bırakmak ve yola çıkmak'},
          },
        ],
        mine: {'choice': 'a'},
        partner: {'choice': 'b'},
      ),
    ],
    messages: [
      _message(
        'm1',
        'Akşam diyeceğini tahmin etmiştim',
        mine: false,
        at: _today(8, 52),
      ),
    ],
  );
  testWidgets(
    'Result, a round red',
    (t) => thread(t, 'thread_round_red', round),
  );
  testWidgets(
    'Result, a round compact, large text',
    (t) => thread(
      t,
      'thread_round_compact_text2x',
      round,
      device: AtchaDevice.small,
      textScale: 2,
    ),
  );

  // Not begun: the result with the invitation to begin and the composer.
  testWidgets('Result, nothing said yet', (t) async {
    await thread(
      t,
      'thread_empty_red',
      _detail(
        items: [
          _item(
            'i1',
            'En sevdiğin ortak anımız hangisi?',
            mine: {'text': 'İlk tatilimiz.'},
            partner: {'text': 'Kampa gittiğimiz gece.'},
          ),
        ],
      ),
    );
  });

  // Kept for later: the chip says so and offers "Konuştuk".
  testWidgets('Result, kept for later', (t) async {
    await thread(
      t,
      'thread_kept_red',
      _detail(
        items: [
          _item(
            'i1',
            'En sevdiğin ortak anımız hangisi?',
            mine: {'text': 'İlk tatilimiz.'},
            partner: {'text': 'Kampa gittiğimiz gece.'},
          ),
        ],
        talkTopic: {'id': 't9', 'created_by_me': true},
        messages: [
          _message('m1', 'Bunu akşam konuşalım', mine: true, at: _today(8, 55)),
        ],
      ),
    );
  });

  Future<void> sheet(
    WidgetTester t,
    String name, {
    AtchaThemeVariant variant = AtchaThemeVariant.red,
    AtchaDevice device = AtchaDevice.standard,
    double textScale = 1,
    bool pickTime = false,
  }) async {
    final env = RitualEnv(
      extra: [
        togetherRepositoryProvider.overrideWithValue(FakeTogetherRepository()),
      ],
    );
    await env.init();
    await pumpScreen(
      t,
      Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: TextButton(
              onPressed: () => showTalkTopicSheet(
                context,
                activityId: 'a1',
                contextTitle: 'En sevdiğin ortak anımız hangisi?',
              ),
              child: const Text('aç'),
            ),
          ),
        ),
      ),
      overrides: env.overrides,
      device: device,
      variant: variant,
      textScale: textScale,
      forGolden: true,
    );
    await t.tap(find.text('aç'));
    await t.pumpAndSettle();
    await t.enterText(
      find.byKey(const ValueKey('talk-topic-field')),
      'Hafta sonunu konuşalım',
    );
    if (pickTime) {
      await t.tap(find.byKey(const ValueKey('talk-when-tomorrow')));
    }
    await t.pumpAndSettle();
    await settleImages(t);
    expect(t.takeException(), isNull);
    await shot(name);
    debugDisableShadows = true;
  }

  testWidgets('Sheet red', (t) => sheet(t, 'talk_sheet_red', pickTime: true));
  testWidgets(
    'Sheet yellow',
    (t) => sheet(t, 'talk_sheet_yellow', variant: AtchaThemeVariant.yellow),
  );
  testWidgets(
    'Sheet compact, large text',
    (t) => sheet(
      t,
      'talk_sheet_compact_text2x',
      device: AtchaDevice.small,
      textScale: 2,
      pickTime: true,
    ),
  );
}
