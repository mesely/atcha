import 'dart:convert';
import 'dart:io';

import 'package:atcha/features/board/board_data.dart';
import 'package:atcha/features/board/board_screen.dart';
import 'package:atcha/features/board/widgets/board_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump.dart';
import '../play/play_test_harness.dart';
import 'board_fakes.dart';

Future<void> pumpBoard(
  WidgetTester tester,
  FakeBoard repo, {
  bool test = false,
  AtchaDevice device = AtchaDevice.standard,
  bool forGolden = false,
}) async {
  await pumpScreen(
    tester,
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        ...await PlayKit().overrides(),
        boardRepositoryProvider.overrideWithValue(repo),
        boardContentProvider.overrideWith((ref) async => _content),
        boardSignalProvider.overrideWithValue(const NoBoardSignal()),
      ],
      child: BoardScreen(test: test),
    ),
    device: device,
    forGolden: forGolden,
  );
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

final _content = BoardContent.fromJson(
  (jsonDecode(
    File('assets/board/board_content.json').readAsStringSync(),
  ) as Map).cast<String, Object?>(),
);

void main() {
  final content = BoardContent.fromJson(
    (jsonDecode(
      File('assets/board/board_content.json').readAsStringSync(),
    ) as Map).cast<String, Object?>(),
  );

  group('the content the app shows', () {
    test('40 squares with the corners, every deck, unique ids', () {
      expect(content.squares, hasLength(40));
      expect([0, 10, 20, 30].map((i) => content.squares[i].kind), [
        'start',
        'cage',
        'rest',
        'gocage',
      ]);
      for (final (deck, n) in [
        ('ates', 48),
        ('soru', 40),
        ('cesaret', 40),
        ('poz', 24),
        ('final', 8),
      ]) {
        expect(content.deckSize(deck), n, reason: deck);
      }
      for (final s in content.squares.where((s) => s.kind == 'deck')) {
        expect(['ates', 'soru', 'cesaret', 'poz'], contains(s.deck));
      }
      for (final c in content.cards.values.where((c) => c.deck == 'cesaret')) {
        expect(c.alt, isNotNull, reason: c.id);
        expect(
          RegExp(
            r'(?<![a-zçğıöşü])(içki|yudum|kadeh|shot|şarap|bira|rakı)(?![a-zçğıöşü])',
          ).hasMatch(c.alt!.toLowerCase()),
          isFalse,
          reason: 'the alternative has no drink: ${c.id}',
        );
      }
    });

    test('names go in with the right Turkish endings', () {
      String f(String t, String a, String p) =>
          boardText(t, active: a, partner: p);
      expect(
        f("{active}, {partner}'in elini tutar.", 'Selman', 'Hilal'),
        'Selman, Hilal\'in elini tutar.',
      );
      expect(f("{partner}'in", 'X', 'Ada'), "Ada'nın");
      expect(f("{partner}'e", 'X', 'Ada'), "Ada'ya");
      expect(f("{partner}'i", 'X', 'Ada'), "Ada'yı");
      expect(f("{partner}'e", 'X', 'Selin'), "Selin'e");
      expect(f("{partner}'i", 'X', 'Burcu'), "Burcu'yu");
      expect(f("{active}'in", 'Ümit', 'X'), "Ümit'in");
      for (final c in content.cards.values) {
        final t = f('${c.text} ${c.alt ?? ''}', 'Selman', 'Hilal');
        expect(t, isNot(contains('{')), reason: c.id);
      }
    });

    test('the board places every square once, inside the board', () {
      const unit = 10.0;
      final rects = [
        for (var i = 0; i < 40; i++) BoardGeometry.square(i, unit),
      ];
      for (var i = 0; i < 40; i++) {
        for (var j = i + 1; j < 40; j++) {
          expect(
            rects[i].overlaps(rects[j].deflate(0.01)),
            isFalse,
            reason: '$i/$j',
          );
        }
        expect(
          const Rect.fromLTWH(0, 0, 130, 130).contains(rects[i].center),
          isTrue,
        );
      }
    });
  });

  group('Ateş Yolu', () {
    testWidgets('no game: how long, then a lobby', (tester) async {
      final repo = FakeBoard();
      await pumpBoard(tester, repo);
      expect(find.byKey(const ValueKey('board-open')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('board-length-45')));
      await tester.pump();
      await tester.ensureVisible(find.byKey(const ValueKey('board-open')));
      await tester.tap(find.byKey(const ValueKey('board-open')));
      await tester.pump(const Duration(milliseconds: 200));
      expect(repo.calls, ['open:false:45']);
      expect(find.byKey(const ValueKey('board-ready')), findsOneWidget);
    });

    testWidgets('the lobby: hazırım', (tester) async {
      final repo = FakeBoard(
        current: boardJson(
          status: 'lobby',
          ready: const {'b'},
          turn: null,
          phase: null,
        ),
      );
      await pumpBoard(tester, repo);
      expect(find.byKey(const ValueKey('board-ready-b')), findsOneWidget);
      repo.next = boardJson(
        turn: 'b',
        event: const {'kind': 'first', 'seat': 'b'},
      );
      await tester.tap(find.byKey(const ValueKey('board-ready')));
      await tester.pump(const Duration(milliseconds: 200));
      expect(repo.calls, ['ready:true:null']);
      expect(
        find.byKey(const ValueKey('board-waiting')),
        findsOneWidget,
        reason: 'their turn: you wait',
      );
    });

    testWidgets('your roll: the dice the server threw, the walk, the card', (
      tester,
    ) async {
      final repo = FakeBoard(current: boardJson(seq: 3));
      await pumpBoard(tester, repo);
      expect(find.byKey(const ValueKey('board-roll')), findsOneWidget);
      final deckSquare = content.squares.firstWhere(
        (s) => s.kind == 'deck' && s.deck == 'cesaret',
      );
      final card = content.cards.values.firstWhere((c) => c.deck == 'cesaret');
      final steps = deckSquare.idx;
      final d1 = steps > 6 ? 6 : steps - 1;
      repo.next = boardJson(
        seq: 4,
        phase: 'event',
        pos: {'a': deckSquare.idx, 'b': 0},
        roll: {
          'n': 1,
          'seat': 'a',
          'd1': d1,
          'd2': steps - d1,
          'from': 0,
          'to': deckSquare.idx,
          'path': [for (var i = 1; i <= steps; i++) i],
          'double': false,
        },
        event: {
          'kind': 'card',
          'square': deckSquare.idx,
          'deck': 'cesaret',
          'card': card.id,
          'alev': card.alev,
          'seat': 'a',
        },
      );
      await tester.tap(find.byKey(const ValueKey('board-roll')));
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        find.byKey(const ValueKey('board-dice')),
        findsOneWidget,
        reason: 'the dice are thrown',
      );
      // the throw (1.5 s), then a step every 190 ms
      for (var i = 0; i < 20 + steps * 2 + 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(
        find.byKey(const ValueKey('board-dice')),
        findsNothing,
        reason: 'settled',
      );
      expect(find.byKey(const ValueKey('board-card')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('board-alt')),
        findsOneWidget,
        reason: 'the no-drink alternative',
      );
      expect(find.byKey(const ValueKey('board-sip')), findsOneWidget);
      expect(find.byKey(const ValueKey('board-redraw')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('board-skip')),
        findsOneWidget,
        reason: 'Pas is always there',
      );
      repo.next = boardJson(
        seq: 5,
        turn: 'b',
        pos: {'a': deckSquare.idx, 'b': 0},
        alev: {'a': card.alev, 'b': 0},
        event: {
          'kind': 'resolved',
          'seat': 'a',
          'action': 'alt',
          'gain': card.alev,
          'again': false,
        },
      );
      await tester.ensureVisible(find.byKey(const ValueKey('board-alt')));
      await tester.tap(find.byKey(const ValueKey('board-alt')));
      await tester.pump(const Duration(milliseconds: 200));
      expect(repo.calls.last, 'resolve:alt:null');
      expect(find.byKey(const ValueKey('board-gained')), findsOneWidget);
      expect(find.byKey(const ValueKey('board-waiting')), findsOneWidget);
    });

    testWidgets('their card: you see it and wait', (tester) async {
      final card = content.cards.values.firstWhere((c) => c.deck == 'soru');
      final repo = FakeBoard(
        current: boardJson(
          turn: 'b',
          phase: 'event',
          pos: {'a': 0, 'b': 6},
          event: {
            'kind': 'card',
            'square': 6,
            'deck': 'soru',
            'card': card.id,
            'alev': card.alev,
            'seat': 'b',
          },
        ),
      );
      await pumpBoard(tester, repo);
      expect(find.byKey(const ValueKey('board-card')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('board-waiting-resolve')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('board-done')), findsNothing);
    });

    testWidgets('test mode: one phone, both seats, the turn decides', (
      tester,
    ) async {
      final repo = FakeBoard(current: boardJson(test: true, turn: 'b'));
      await pumpBoard(tester, repo, test: true);
      expect(find.byKey(const ValueKey('board-test-switch')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('board-roll')),
        findsOneWidget,
        reason: 'the tester plays B too',
      );
      repo.next = boardJson(test: true, turn: 'b', seq: 2);
      await tester.tap(find.byKey(const ValueKey('board-roll')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(repo.calls.last, 'roll:b');
    });

    testWidgets('the end: the winner, the final card, another game', (
      tester,
    ) async {
      final fin = content.cards.values.firstWhere((c) => c.deck == 'final');
      final repo = FakeBoard(
        current: boardJson(
          status: 'finished',
          phase: 'finished',
          winner: 'a',
          alev: {'a': 31, 'b': 20},
          event: {'kind': 'final', 'seat': 'a', 'card': fin.id},
        ),
      );
      await pumpBoard(tester, repo);
      expect(find.byKey(const ValueKey('board-finale')), findsOneWidget);
      expect(find.byKey(const ValueKey('board-new')), findsOneWidget);
    });
  });
}
