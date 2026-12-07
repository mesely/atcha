@Tags(['golden'])
library;

import 'package:atcha/core/time/clock.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/discuss/domain/discussion.dart';
import 'package:atcha/features/discuss/presentation/discuss_screen.dart';
import 'package:atcha/features/discuss/presentation/discussion_screen.dart';
import 'package:atcha/features/session/domain/session_snapshot.dart';
import 'package:atcha/features/together/data/together_repository.dart';
import 'package:atcha/features/together/domain/together.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/cast_faces.dart';
import '../../fakes/daily_ritual_harness.dart';
import '../../fakes/fake_together_repository.dart';
import '../../helpers/board_shot.dart';
import '../../helpers/golden.dart';
import '../../helpers/pump.dart';

/// The three Konuş frames of the Atölye board (`konus-inbox`, `konus-thread`,
/// `konus-empty`), rebuilt with the board's own words: Selman and Hilal
/// (the brand pair, as everywhere else), a Saturday evening. Goldens in `goldens/board_*`; compare with
/// `tool/v111/compare_board.py`.
final boardNow = DateTime(2026, 10, 24, 21, 30);

final boardSession = SessionSnapshot(
  userId: 'u-selman',
  displayName: 'Selman',
  onboarded: true,
  allowFlirty: false,
  couple: CoupleInfo(
    id: 'c-1',
    status: CoupleStatus.active,
    timezone: 'Europe/Istanbul',
    relationshipStart: DateTime(2023, 5, 14),
    connectedAt: DateTime(2026, 9, 2),
  ),
  partner: const Person(id: 'u-hilal', displayName: 'Hilal'),
);

String _iso(DateTime t) => t.toUtc().toIso8601String();

DiscussionSummary boardRow(
  String id,
  String title, {
  required String pack,
  required String last,
  required bool mine,
  required DateTime at,
  bool unread = false,
}) => DiscussionSummary.fromJson({
  'id': id,
  'kind': 'custom',
  'category': 'question',
  'at': _iso(at),
  'latest_partner_action_at': _iso(at),
  'prompt': {'tr': title},
  'pack': {
    'id': pack,
    'title': {'tr': pack},
  },
  'total': 1,
  'my_answered': 1,
  'partner_answered': 1,
  'revealed': 1,
  'message_count': 3,
  'reactions': const [],
  'last_message': {'body': last, 'mine': mine, 'at': _iso(at)},
  'unread': unread,
  'unread_count': unread ? 1 : 0,
});

/// Today at [h]:[m], local, as the fakes send it.
String _today(int h, int m) {
  final n = DateTime.now();
  return _iso(DateTime(n.year, n.month, n.day, h, m));
}

/// The board's thread: three bubbles, two reactions under the last. A
/// conversation with no result of its own (a memory's), so the page is the
/// chat alone, as the frame draws it.
DiscussionDetail boardThread({int extra = 0}) => DiscussionDetail.fromJson({
  'id': 'memory:m1',
  'kind': 'custom',
  'category': 'question',
  'title': const {'tr': 'Bizim şarkımız'},
  'total': 1,
  'my_answered': 1,
  'partner_answered': 1,
  'revealed': 1,
  'can_discuss': true,
  'message_count': 3 + extra,
  'items': const [],
  'messages': [
    for (var i = 0; i < extra; i++)
      {
        'id': 'e$i',
        'activity_id': 'memory:m1',
        'user_id': i.isEven ? 'u-hilal' : 'u-selman',
        'body': i.isEven
            ? 'Bir sonraki tatilde hangi şehre gidelim, ne dersin?'
            : 'Lizbon olabilir; tramvaylara bayılırım.',
        'client_id': 'e$i',
        'created_at': _today(18, i),
        'mine': !i.isEven,
        'reactions': const [],
      },
    {
      'id': 'm1',
      'activity_id': 'memory:m1',
      'user_id': 'u-hilal',
      'body':
          'Arabada yüksek sesle söylediğimiz o eski şarkı. '
          'Sözlerini yanlış bilsek de.',
      'client_id': 'm1',
      'created_at': _today(20, 41),
      'mine': false,
      'reactions': const [],
    },
    {
      'id': 'm2',
      'activity_id': 'memory:m1',
      'user_id': 'u-selman',
      'body': 'Evet! İkimiz de refrene gelince aynı anda bağırıyoruz.',
      'client_id': 'm2',
      'created_at': _today(20, 42),
      'mine': true,
      'reactions': const [],
    },
    {
      'id': 'm3',
      'activity_id': 'memory:m1',
      'user_id': 'u-hilal',
      'body': 'O şarkıyı bu hafta sonu yine açalım mı?',
      'client_id': 'm3',
      'created_at': _today(20, 43),
      'mine': false,
      'reactions': const [
        {
          'emoji': '❤️',
          'count': 1,
          'mine': true,
          'user_ids': ['u-selman'],
        },
        {
          'emoji': '🙂',
          'count': 1,
          'mine': false,
          'user_ids': ['u-hilal'],
        },
      ],
    },
  ],
});

void main() {
  installTolerantGoldenComparator();

  Future<void> shot(String name) => expectLater(
    find.byType(WidgetsApp).first,
    matchesGoldenFile('goldens/$name.png'),
  );

  Future<void> inbox(
    WidgetTester t,
    String name, {
    required String board,
    AtchaThemeVariant variant = AtchaThemeVariant.red,
    AtchaDevice device = AtchaDevice.standard,
    double textScale = 1,
    bool empty = false,
    bool threePapers = false,
    int many = 0,
  }) async {
    final together = FakeTogetherRepository()
      ..pins = empty
          ? const KonusPins()
          : KonusPins(
              tonight: [
                TalkTopic.fromJson({
                  'id': 't1',
                  'created_by_me': false,
                  'at_time': _iso(DateTime(2026, 10, 24, 21)),
                }),
                if (threePapers) ...[
                  TalkTopic.fromJson({
                    'id': 't2',
                    'created_by_me': true,
                    'topic_text': 'Hafta sonu nereye gidelim?',
                    'at_time': _iso(DateTime(2026, 10, 25, 11, 30)),
                  }),
                  TalkTopic.fromJson(const {
                    'id': 't3',
                    'created_by_me': false,
                    'activity_id': 'r2',
                    'prompt': {'tr': 'Aileler & Kayınlar'},
                  }),
                ],
              ],
            );
    final env = RitualEnv(
      session: boardSession,
      extra: [togetherRepositoryProvider.overrideWithValue(together)],
    );
    await env.init();
    if (!empty) {
      env.discussion.rows.addAll([
        boardRow(
          'r1',
          'Bizim şarkımız',
          pack: 'eglenceli',
          last: 'Sözlerini yanlış bilsek de.',
          mine: false,
          at: DateTime(2026, 10, 24, 21, 8),
          unread: true,
        ),
        boardRow(
          'r2',
          'Aileler & Kayınlar',
          pack: 'kayin_aile',
          last: 'Annenle ilk buluşmamızı hatırlıyor musun?',
          mine: true,
          at: DateTime(2026, 10, 23, 19, 30),
        ),
        boardRow(
          'r3',
          'Üç güzel şey',
          pack: 'takdir_minnet',
          last: 'Bugün senin için…',
          mine: false,
          at: DateTime(2026, 10, 18, 12),
        ),
        for (var i = 0; i < many; i++)
          boardRow(
            'x$i',
            'Bir başka soru, bir başka akşam $i',
            pack: const ['gunluk', 'romantik', 'derin', 'aile'][i % 4],
            last: 'Bunu çok sevdim, gerçekten.',
            mine: i.isEven,
            at: DateTime(2026, 10, 14 - i, 20),
          ),
      ]);
    }
    await pumpScreen(
      t,
      const DiscussScreen(),
      overrides: [
        for (final o in env.overrides)
          if (!identical(o.origin, clockProvider)) o,
        clockProvider.overrideWithValue(() => boardNow),
        // The couple's own pictures, as the app shows them once set.
        ...castFaces(),
      ],
      device: device,
      variant: variant,
      textScale: textScale,
      forGolden: true,
    );
    await precacheCastFaces(t);
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    await settleImages(t);
    await t.pump(const Duration(milliseconds: 300));
    await settleImages(t);
    expect(t.takeException(), isNull);
    await boardShot(t, board);
    await shot(name);
    debugDisableShadows = true;
  }

  Future<void> thread(
    WidgetTester t,
    String name, {
    required String board,
    AtchaThemeVariant variant = AtchaThemeVariant.red,
    AtchaDevice device = AtchaDevice.standard,
    double textScale = 1,
    int extra = 0,
  }) async {
    final env = RitualEnv(
      session: boardSession,
      extra: [
        togetherRepositoryProvider.overrideWithValue(FakeTogetherRepository()),
      ],
    );
    await env.init();
    env.discussion.details['memory:m1'] = boardThread(extra: extra);
    await pumpScreen(
      t,
      const DiscussionScreen(activityId: 'memory:m1'),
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
    await t.pump(const Duration(milliseconds: 300));
    await settleImages(t);
    expect(t.takeException(), isNull);
    await boardShot(t, board);
    await shot(name);
    debugDisableShadows = true;
  }

  testWidgets(
    'Konuş thread, wine',
    (t) => thread(t, 'board_konus_thread_red', board: 'konus-thread'),
  );
  testWidgets(
    'Konuş thread, daylight',
    (t) => thread(
      t,
      'board_konus_thread_yellow',
      board: 'konus-thread-sun',
      variant: AtchaThemeVariant.yellow,
    ),
  );
  testWidgets(
    'Konuş thread, compact phone at large text',
    (t) => thread(
      t,
      'board_konus_thread_compact_text2x',
      board: 'konus-thread-compact',
      device: AtchaDevice.small,
      textScale: 2,
    ),
  );
  testWidgets(
    'Konuş thread, long',
    (t) => thread(
      t,
      'board_konus_thread_long_red',
      board: 'konus-thread-long',
      extra: 12,
    ),
  );

  testWidgets(
    'Konuş inbox, wine',
    (t) => inbox(t, 'board_konus_inbox_red', board: 'konus-inbox'),
  );
  testWidgets(
    'Konuş inbox, daylight',
    (t) => inbox(
      t,
      'board_konus_inbox_yellow',
      board: 'konus-inbox-sun',
      variant: AtchaThemeVariant.yellow,
    ),
  );
  testWidgets(
    'Konuş inbox, compact phone at large text',
    (t) => inbox(
      t,
      'board_konus_inbox_compact_text2x',
      board: 'konus-inbox-compact',
      device: AtchaDevice.small,
      textScale: 2,
    ),
  );
  testWidgets(
    'Konuş inbox, three papers for tonight',
    (t) => inbox(
      t,
      'board_konus_inbox_papers_red',
      board: 'konus-inbox-papers',
      threePapers: true,
    ),
  );
  testWidgets(
    'Konuş inbox, a long list shows its filters',
    (t) => inbox(
      t,
      'board_konus_inbox_many_red',
      board: 'konus-inbox-many',
      many: 8,
    ),
  );
  testWidgets(
    'Konuş empty, wine',
    (t) => inbox(t, 'board_konus_empty_red', board: 'konus-empty', empty: true),
  );
  testWidgets(
    'Konuş empty, daylight',
    (t) => inbox(
      t,
      'board_konus_empty_yellow',
      board: 'konus-empty-sun',
      empty: true,
      variant: AtchaThemeVariant.yellow,
    ),
  );
  testWidgets(
    'Konuş empty, compact phone at large text',
    (t) => inbox(
      t,
      'board_konus_empty_compact_text2x',
      board: 'konus-empty-compact',
      empty: true,
      device: AtchaDevice.small,
      textScale: 2,
    ),
  );
}
