@Tags(['golden'])
library;

import 'package:atcha/design/design.dart';
import 'package:atcha/features/inbox/data/inbox_repository.dart';
import 'package:atcha/features/inbox/domain/inbox_entry.dart';
import 'package:atcha/features/inbox/presentation/inbox_screen.dart';
import 'package:atcha/features/play/domain/game_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/cast_faces.dart';
import '../../fakes/fake_play_repository.dart';
import '../../fakes/fake_v103_repositories.dart';
import '../../helpers/board_shot.dart';
import '../../helpers/golden.dart';
import '../../helpers/pump.dart';
import '../play/play_test_harness.dart';

/// Bildirimler, the list behind the bell (no board frame of its own; it
/// wears the Konuş language: serif title, the board's rows, the time at the
/// top right and a rose dot for what is new). Play clock: 2 Oct 2026 10:00.
InboxEntry _entry(
  int id,
  String kind,
  DateTime at, {
  String? actor = 'Hilal Yılmaz',
  bool unread = false,
  int count = 1,
  InboxSection section = InboxSection.activity,
}) => InboxEntry(
  id: id,
  kind: kind,
  section: section,
  createdAt: at,
  actorName: actor,
  unread: unread,
  count: count,
);

void main() {
  installTolerantGoldenComparator();

  Future<void> shot(String name) => expectLater(
    find.byType(WidgetsApp).first,
    matchesGoldenFile('goldens/$name.png'),
  );

  Future<void> inbox(
    WidgetTester t,
    String name, {
    AtchaThemeVariant variant = AtchaThemeVariant.red,
    AtchaDevice device = AtchaDevice.standard,
    double textScale = 1,
    bool empty = false,
    bool yourTurn = false,
  }) async {
    final repo = FakeInboxRepository();
    if (!empty) {
      repo.rows = [
        _entry(
          9,
          'discussion_message',
          DateTime(2026, 10, 2, 9, 41),
          unread: true,
          count: 3,
          section: InboxSection.messages,
        ),
        _entry(8, 'talk_topic', DateTime(2026, 10, 2, 8, 5), unread: true),
        _entry(7, 'partner_answered', DateTime(2026, 10, 1, 21, 10)),
        _entry(6, 'memory_added', DateTime(2026, 9, 29, 18)),
        _entry(5, 'capsule_ready', DateTime(2026, 9, 28, 12), actor: null),
        _entry(4, 'partner_reacted', DateTime(2026, 9, 12, 20)),
      ];
    }
    final kit = PlayKit(
      play: FakePlayRepository(
        summaries: [
          if (yourTurn)
            SessionSummary(
              id: 'act-1',
              gameTypeId: 'who_more',
              total: 5,
              myAnswered: 2,
              partnerAnswered: 5,
              createdAt: DateTime(2026, 10, 1, 20),
            ),
        ],
      ),
    );
    await pumpScreen(
      t,
      ProviderScope(
        overrides: [
          ...await kit.overrides(),
          inboxRepositoryProvider.overrideWithValue(repo),
          // Hilal's own picture on her rows, as the app shows it once set.
          ...castFaces(),
        ],
        child: const InboxScreen(),
      ),
      device: device,
      variant: variant,
      textScale: textScale,
      forGolden: true,
    );
    await precacheCastFaces(t);
    for (var i = 0; i < 8; i++) {
      await t.pump(const Duration(milliseconds: 60));
    }
    await settleImages(t);
    await t.pump(const Duration(milliseconds: 300));
    await settleImages(t);
    expect(t.takeException(), isNull);
    await boardShot(t, name);
    await shot(name);
    debugDisableShadows = true;
  }

  testWidgets('Bildirimler red', (t) => inbox(t, 'inbox_red', yourTurn: true));
  testWidgets(
    'Bildirimler yellow',
    (t) => inbox(
      t,
      'inbox_yellow',
      variant: AtchaThemeVariant.yellow,
      yourTurn: true,
    ),
  );
  testWidgets(
    'Bildirimler compact, large text',
    (t) => inbox(
      t,
      'inbox_compact_text2x',
      device: AtchaDevice.small,
      textScale: 2,
      yourTurn: true,
    ),
  );
  testWidgets(
    'Bildirimler empty',
    (t) => inbox(t, 'inbox_empty_red', empty: true),
  );
}
