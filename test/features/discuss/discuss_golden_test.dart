@Tags(['golden'])
library;

import 'package:atcha/design/design.dart';
import 'package:atcha/features/discuss/domain/discussion.dart';
import 'package:atcha/features/discuss/presentation/discussion_screen.dart';
import 'package:atcha/features/discuss/presentation/widgets/contextual_conversation.dart';
import 'package:atcha/features/session/presentation/avatar_providers.dart';
import 'package:atcha/features/together/data/together_repository.dart';
import 'package:atcha/features/together/presentation/talk_topic_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/daily_ritual_harness.dart';
import '../../fakes/fake_together_repository.dart';
import '../../helpers/golden.dart';
import '../../helpers/pump.dart';

/// A result with its conversation, and the "Konuşalım mı?" sheet, rendered
/// with real fonts. Output: test/features/discuss/goldens/*.png (the Konuş
/// list, thread and empty frames are in `konus_board_test.dart`).
///
/// Messages sit at fixed times of the real "today", so their day line and
/// their clock times never change between runs.
final _now = DateTime(2026, 10, 2, 10);

const _selo = AssetImage('assets/atcha/cast/avatar_selo.webp');
const _hilo = AssetImage('assets/atcha/cast/avatar_hilo.webp');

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

void main() {
  installTolerantGoldenComparator();

  Future<void> shot(String name) => expectLater(
    find.byType(WidgetsApp).first,
    matchesGoldenFile('goldens/$name.png'),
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
        // The two of them with their own faces, as a couple who set them
        // sees it: the bar and the answer papers show the same people.
        myAvatarImageProvider.overrideWithValue(_selo),
        partnerAvatarImageProvider.overrideWithValue(_hilo),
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

  // The conversation as a result page embeds it (workstreams A and B mount
  // it by this name): the same bubbles and the same felt input.
  Future<void> embedded(
    WidgetTester t,
    String name, {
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
    env.discussion.details['a1'] = _detail(
      items: [
        _item(
          'i1',
          'Bu hafta sonu birlikte ne yapmak isterdin?',
          mine: {'text': 'Uzun bir yürüyüş.'},
          partner: {'text': 'Sahilde yürüyüp çay içmek.'},
        ),
      ],
      messages: [
        _message(
          'm1',
          'Sahilde yürümek çok iyi olur',
          mine: false,
          at: _today(8, 41),
        ),
        _message('m2', 'Evet, çay da içeriz', mine: true, at: _today(8, 44)),
      ],
    );
    await pumpScreen(
      t,
      env.scope(
        Scaffold(
          backgroundColor: Colors.transparent,
          body: ListView(
            padding: const EdgeInsets.fromLTRB(24, 80, 24, 24),
            children: const [ContextualConversation(activityId: 'a1')],
          ),
        ),
      ),
      device: device,
      variant: variant,
      textScale: textScale,
      forGolden: true,
    );
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 60));
    }
    await settleImages(t);
    expect(t.takeException(), isNull);
    await shot(name);
    debugDisableShadows = true;
  }

  testWidgets(
    'Conversation under a result red',
    (t) => embedded(t, 'embedded_red'),
  );
  testWidgets(
    'Conversation under a result yellow',
    (t) => embedded(t, 'embedded_yellow', variant: AtchaThemeVariant.yellow),
  );
  testWidgets(
    'Conversation under a result compact, large text',
    (t) => embedded(
      t,
      'embedded_compact_text2x',
      device: AtchaDevice.small,
      textScale: 2,
    ),
  );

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
