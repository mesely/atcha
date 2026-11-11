@Tags(['golden'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:atcha/design/design.dart';
import 'package:atcha/features/board/board_data.dart';
import 'package:atcha/features/board/board_screen.dart';
import 'package:atcha/features/session/presentation/avatar_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/golden.dart';
import '../../helpers/pump.dart';
import '../play/play_test_harness.dart';
import 'board_fakes.dart';

/// Ateş Yolu: the start, the lobby, a card on the board, the end.
/// Goldens: `goldens/board_<name><look>.png`.
void main() {
  final content = BoardContent.fromJson(
    (jsonDecode(
      File('assets/board/board_content.json').readAsStringSync(),
    ) as Map).cast<String, Object?>(),
  );

  Future<void> shot(
    WidgetTester tester,
    FakeBoard repo,
    String name, {
    AtchaThemeVariant variant = AtchaThemeVariant.red,
    bool test = false,
    Future<void> Function(WidgetTester tester)? before,
  }) async {
    await pumpScreen(
      tester,
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          ...await PlayKit().overrides(),
          boardRepositoryProvider.overrideWithValue(repo),
          boardSignalProvider.overrideWithValue(const NoBoardSignal()),
          boardContentProvider.overrideWith((ref) async => content),
          myAvatarImageProvider.overrideWith(
            (ref) => const AssetImage('assets/atcha/cast/avatar_selo.webp'),
          ),
          partnerAvatarImageProvider.overrideWith(
            (ref) => const AssetImage('assets/atcha/cast/avatar_hilo.webp'),
          ),
        ],
        child: BoardScreen(test: test),
      ),
      variant: variant,
      forGolden: true,
    );
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
    if (before != null) {
      await before(tester);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 120));
      }
    }
    await settleImages(tester);
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/board_$name.png'),
    ).whenComplete(() => debugDisableShadows = true);
  }

  for (final (variant, look) in [
    (AtchaThemeVariant.red, ''),
    (AtchaThemeVariant.yellow, '_sun'),
  ]) {
    testWidgets('the start$look', (tester) async {
      await shot(tester, FakeBoard(), 'intro$look', variant: variant);
    });

    testWidgets('a card on the board$look', (tester) async {
      final card = content.cards.values.firstWhere((c) => c.deck == 'cesaret');
      final sq = content.squares.firstWhere((s) => s.deck == 'cesaret');
      await shot(
        tester,
        FakeBoard(
          current: boardJson(
            phase: 'event',
            pos: {'a': sq.idx, 'b': 4},
            alev: {'a': 9, 'b': 6},
            event: {
              'kind': 'card',
              'square': sq.idx,
              'deck': 'cesaret',
              'card': card.id,
              'alev': card.alev,
              'seat': 'a',
            },
          ),
        ),
        'card$look',
        variant: variant,
        before: (t) => t.tap(find.byKey(const ValueKey('board-flip'))),
      );
    });
  }

  testWidgets('a deck card arrives face down', (tester) async {
    final card = content.cards.values.firstWhere((c) => c.deck == 'poz');
    final sq = content.squares.firstWhere((s) => s.deck == 'poz');
    await shot(
      tester,
      FakeBoard(
        current: boardJson(
          phase: 'event',
          pos: {'a': sq.idx, 'b': 9},
          alev: {'a': 12, 'b': 10},
          event: {
            'kind': 'card',
            'square': sq.idx,
            'deck': 'poz',
            'card': card.id,
            'alev': card.alev,
            'seat': 'a',
          },
        ),
      ),
      'card_back',
    );
  });

  testWidgets('a position card, face up', (tester) async {
    final card = content.cards.values.firstWhere((c) => c.deck == 'poz');
    final sq = content.squares.firstWhere((s) => s.deck == 'poz');
    await shot(
      tester,
      FakeBoard(
        current: boardJson(
          phase: 'event',
          pos: {'a': sq.idx, 'b': 9},
          alev: {'a': 12, 'b': 10},
          event: {
            'kind': 'card',
            'square': sq.idx,
            'deck': 'poz',
            'card': card.id,
            'alev': card.alev,
            'seat': 'a',
          },
        ),
      ),
      'card_poz',
      before: (t) => t.tap(find.byKey(const ValueKey('board-flip'))),
    );
  });

  testWidgets('a dare square, with the surprise', (tester) async {
    final sq = content.squares.where((s) => s.kind == 'task').elementAt(3);
    await shot(
      tester,
      FakeBoard(
        current: boardJson(
          phase: 'event',
          pos: {'a': sq.idx, 'b': 2},
          alev: {'a': 7, 'b': 4},
          event: {
            'kind': 'task',
            'square': sq.idx,
            'alev': sq.alev,
            'seat': 'a',
          },
        ),
      ),
      'task',
    );
  });

  testWidgets('the board, your roll', (tester) async {
    await shot(
      tester,
      FakeBoard(
        current: boardJson(pos: {'a': 14, 'b': 23}, alev: {'a': 11, 'b': 13}),
      ),
      'roll',
    );
  });

  testWidgets('the board, their turn, the card put aside', (tester) async {
    final card = content.cards.values.firstWhere((c) => c.deck == 'ates');
    final sq = content.squares.firstWhere((s) => s.deck == 'ates');
    await shot(
      tester,
      FakeBoard(
        current: boardJson(
          turn: 'b',
          phase: 'event',
          pos: {'a': 5, 'b': sq.idx},
          event: {
            'kind': 'card',
            'square': sq.idx,
            'deck': 'ates',
            'card': card.id,
            'alev': card.alev,
            'seat': 'b',
          },
        ),
      ),
      'aside',
      before: (t) => t.tap(find.byKey(const ValueKey('board-minimize'))),
    );
  });

  testWidgets('the lobby', (tester) async {
    await shot(
      tester,
      FakeBoard(
        current: boardJson(
          status: 'lobby',
          ready: const {'b'},
          turn: null,
          phase: null,
        ),
      ),
      'lobby',
    );
  });

  testWidgets('your roll, test mode', (tester) async {
    await shot(
      tester,
      FakeBoard(
        current: boardJson(
          test: true,
          turn: 'b',
          pos: {'a': 12, 'b': 7},
          alev: {'a': 14, 'b': 11},
        ),
      ),
      'test_roll',
      test: true,
    );
  });

  testWidgets('the end', (tester) async {
    final fin = content.cards.values.firstWhere((c) => c.deck == 'final');
    await shot(
      tester,
      FakeBoard(
        current: boardJson(
          status: 'finished',
          phase: 'finished',
          winner: 'a',
          pos: {'a': 33, 'b': 25},
          alev: {'a': 31, 'b': 22},
          event: {'kind': 'final', 'seat': 'a', 'card': fin.id},
        ),
      ),
      'finale',
    );
  });
}
