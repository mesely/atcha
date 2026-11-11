import 'dart:convert';
import 'dart:io';

import 'package:atcha/design/design.dart';
import 'package:atcha/features/board/board_data.dart';
import 'package:atcha/features/board/board_layout.dart';
import 'package:atcha/features/board/board_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump.dart';
import '../play/play_test_harness.dart';
import 'board_fakes.dart';

Future<void> pumpBoard(
  WidgetTester tester,
  FakeBoard repo, {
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
      child: const BoardScreen(),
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
        ('poz', 421),
        ('final', 8),
      ]) {
        expect(content.deckSize(deck), n, reason: deck);
      }
      for (final c in content.cards.values.where((c) => c.deck == 'poz')) {
        expect(c.text, isEmpty, reason: 'a position is a picture only');
        expect(File(c.image!).existsSync(), isTrue, reason: c.image);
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

    test(
      'the board: the classic loop of 40 around a square that fits a phone',
      () {
        const layout = BoardLayout();
        final side = layout.fit(const Size(374, 560));
        expect(side, 374);
        expect(
          layout.unit(side),
          greaterThan(28),
          reason: 'a square is a target',
        );
        final rects = [for (var i = 0; i < 40; i++) layout.rect(i, side)];
        final board = Offset.zero & Size.square(side);
        final middle = layout.middle(side);
        for (var i = 0; i < 40; i++) {
          expect(
            board.inflate(0.01).contains(rects[i].topLeft) &&
                board.inflate(0.01).contains(rects[i].bottomRight),
            isTrue,
            reason: 'square $i on the board',
          );
          expect(rects[i].overlaps(middle), isFalse, reason: 'square $i');
          for (var j = i + 1; j < 40; j++) {
            expect(
              rects[i].deflate(0.01).overlaps(rects[j].deflate(0.01)),
              isFalse,
              reason: '$i/$j',
            );
          }
          // each step goes to the square next to it
          final next = rects[(i + 1) % 40];
          expect(
            rects[i].inflate(0.01).overlaps(next),
            isTrue,
            reason: 'step $i → ${(i + 1) % 40}',
          );
        }
        // Başlangıç bottom right, Kafes bottom left, the rest top left, the gate top right
        expect(
          rects[0].bottomRight,
          offsetMoreOrLessEquals(Offset(side, side)),
        );
        expect(rects[10].bottomLeft, offsetMoreOrLessEquals(Offset(0, side)));
        expect(rects[20].topLeft, offsetMoreOrLessEquals(Offset.zero));
        expect(rects[30].topRight, offsetMoreOrLessEquals(Offset(side, 0)));
        expect(
          rects[0].width,
          closeTo(rects[0].height, 0.01),
          reason: 'corners are square',
        );
      },
    );
  });

  group('Ateş Yolu', () {
    testWidgets('no game: how long, then a lobby', (tester) async {
      final repo = FakeBoard();
      await pumpBoard(tester, repo);
      // the intro scrolls: down to the length and the button
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('board-open')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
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
      final opts = deckOptions('cesaret', card.id, card.id);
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
        event: choiceEvent(
          square: deckSquare.idx,
          deck: 'cesaret',
          options: opts,
        ),
      );
      await tester.tap(find.byKey(const ValueKey('board-roll')));
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        find.byKey(const ValueKey('board-dice')),
        findsOneWidget,
        reason: 'the dice are thrown',
      );
      // the throw (1.5 s), a beat, then a hop every 230 ms
      for (var i = 0; i < 24 + steps * 3 + 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(
        find.byKey(const ValueKey('board-dice')),
        findsNothing,
        reason: 'settled',
      );
      expect(
        find.byKey(const ValueKey('board-option-0')),
        findsOneWidget,
        reason: 'two options: the dare…',
      );
      expect(
        find.byKey(const ValueKey('board-option-1')),
        findsOneWidget,
        reason: '…and its no-drink version',
      );
      expect(
        find.text(boardText(card.alt!, active: 'Selman', partner: 'Hilal')),
        findsOneWidget,
      );
      // nothing picked: Yaptık waits
      final done = tester.widget<AtButton>(
        find.byKey(const ValueKey('board-done')),
      );
      expect(done.onPressed, isNull);
      // put aside to look at the board, then opened again
      await tester.tap(find.byKey(const ValueKey('board-minimize')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const ValueKey('board-event')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('board-reopen')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const ValueKey('board-option-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('board-sip')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('board-redraw')),
        findsNothing,
        reason: 'no second pair of options',
      );
      expect(
        find.byKey(const ValueKey('board-skip')),
        findsOneWidget,
        reason: 'Pas is always there',
      );
      await tester.tap(find.byKey(const ValueKey('board-option-1')));
      await tester.pump(const Duration(milliseconds: 200));
      repo.next = boardJson(
        seq: 5,
        turn: 'b',
        pos: {'a': deckSquare.idx, 'b': 0},
        alev: {'a': 2, 'b': 0},
        event: {
          'kind': 'resolved',
          'seat': 'a',
          'action': 'pick1',
          'gain': 2,
          'again': false,
        },
      );
      await tester.ensureVisible(find.byKey(const ValueKey('board-done')));
      await tester.tap(find.byKey(const ValueKey('board-done')));
      await tester.pump(const Duration(milliseconds: 200));
      expect(repo.calls.last, 'resolve:pick1:null');
      expect(find.byKey(const ValueKey('board-gained')), findsOneWidget);
      expect(find.byKey(const ValueKey('board-waiting')), findsOneWidget);
    });

    testWidgets('their card: you see it and wait', (tester) async {
      final ids = content.cards.values.where((c) => c.deck == 'soru').toList();
      final sq = content.squares.firstWhere((s) => s.deck == 'soru');
      final repo = FakeBoard(
        current: boardJson(
          turn: 'b',
          phase: 'event',
          pos: {'a': 0, 'b': sq.idx},
          event: choiceEvent(
            square: sq.idx,
            deck: 'soru',
            seat: 'b',
            options: deckOptions('soru', ids[0].id, ids[1].id),
          ),
        ),
      );
      await pumpBoard(tester, repo);
      expect(find.byKey(const ValueKey('board-option-1')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('board-waiting-resolve')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('board-done')), findsNothing);
    });

    testWidgets(
      'one phone: both names, start here, roll for whoever is on turn',
      (tester) async {
        final repo = FakeBoard(
          current: boardJson(
            status: 'lobby',
            local: true,
            ready: const {},
            turn: null,
            phase: null,
          ),
        );
        await pumpBoard(tester, repo);
        expect(find.text('Selman'), findsWidgets);
        expect(find.text('Hilal'), findsWidgets);
        repo.next = boardJson(local: true, turn: 'b');
        await tester.tap(find.byKey(const ValueKey('board-start-here')));
        await tester.pump(const Duration(milliseconds: 200));
        expect(repo.calls, ['ready:true:a', 'ready:true:b']);
        expect(
          find.byKey(const ValueKey('board-roll')),
          findsOneWidget,
          reason: 'this phone rolls for Hilal too',
        );
        repo.next = boardJson(local: true, turn: 'b', seq: 3);
        await tester.tap(find.byKey(const ValueKey('board-roll')));
        await tester.pump(const Duration(milliseconds: 100));
        expect(repo.calls.last, 'roll:b');
      },
    );

    testWidgets('the partner\'s phone: join, then two phones', (tester) async {
      final repo = FakeBoard(
        current: boardJson(local: true, mySeat: 'b', turn: 'b'),
      );
      await pumpBoard(tester, repo);
      expect(find.byKey(const ValueKey('board-join')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('board-roll')),
        findsNothing,
        reason: 'not before joining',
      );
      repo.next = boardJson(mySeat: 'b', turn: 'b', seq: 2);
      await tester.tap(find.byKey(const ValueKey('board-join')));
      await tester.pump(const Duration(milliseconds: 200));
      expect(repo.calls.last, 'join');
      expect(find.byKey(const ValueKey('board-roll')), findsOneWidget);
    });

    testWidgets('a dare square: its dare or an Ateş card; two positions', (
      tester,
    ) async {
      final sq = content.squares.firstWhere((s) => s.kind == 'task');
      final ates = content.cards.values.firstWhere((c) => c.deck == 'ates');
      final repo = FakeBoard(
        current: boardJson(
          phase: 'event',
          pos: {'a': sq.idx, 'b': 0},
          event: choiceEvent(
            square: sq.idx,
            deck: 'task',
            options: [
              {'square': sq.idx, 'alev': sq.alev},
              {'card': ates.id, 'deck': 'ates', 'alev': ates.alev},
            ],
          ),
        ),
      );
      await pumpBoard(tester, repo);
      expect(find.byKey(const ValueKey('board-option-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('board-sip')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('board-option-0')));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.ensureVisible(find.byKey(const ValueKey('board-done')));
      await tester.tap(find.byKey(const ValueKey('board-done')));
      await tester.pump(const Duration(milliseconds: 200));
      expect(repo.calls.last, 'resolve:pick0:null');

      // a position square: two pictures, nothing written
      final poz = content.squares.firstWhere((s) => s.deck == 'poz');
      repo.current = boardJson(
        phase: 'event',
        seq: 7,
        pos: {'a': poz.idx, 'b': 0},
        event: choiceEvent(
          square: poz.idx,
          deck: 'poz',
          options: deckOptions('poz', 'p001', 'p002'),
        ),
      );
      await pumpBoard(tester, repo);
      expect(find.byType(Image), findsWidgets);
      final pics = tester
          .widgetList<Image>(find.byType(Image))
          .map((i) => i.image)
          .whereType<AssetImage>()
          .map((a) => a.assetName)
          .where((n) => n.startsWith('assets/board/poz/'));
      expect(
        pics,
        containsAll([
          'assets/board/poz/p001.webp',
          'assets/board/poz/p002.webp',
        ]),
      );
      expect(find.byKey(const ValueKey('board-redraw')), findsNothing);
    });

    testWidgets('every square is on screen and can be opened, no panning', (
      tester,
    ) async {
      final repo = FakeBoard(current: boardJson(pos: {'a': 17, 'b': 33}));
      await pumpBoard(tester, repo);
      for (var i = 0; i < 40; i++) {
        expect(
          find.byKey(ValueKey('board-square-$i')).hitTestable(),
          findsOneWidget,
          reason: 'square $i',
        );
      }
      await tester.tap(find.byKey(const ValueKey('board-square-21')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const ValueKey('board-card-text')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    for (final device in [AtchaDevice.small, AtchaDevice.large]) {
      testWidgets('the board and a card fit the ${device.name} phone', (
        tester,
      ) async {
        final card = content.cards.values.firstWhere(
          (c) => c.deck == 'cesaret',
        );
        final sq = content.squares.firstWhere((s) => s.deck == 'cesaret');
        final repo = FakeBoard(current: boardJson(pos: {'a': 0, 'b': 39}));
        await pumpBoard(tester, repo, device: device);
        for (final i in [0, 9, 20, 30, 39]) {
          expect(
            find.byKey(ValueKey('board-square-$i')).hitTestable(),
            findsOneWidget,
            reason: 'square $i on the ${device.name} phone',
          );
        }
        final size = tester.getSize(
          find.byKey(const ValueKey('board-compact')),
        );
        expect(size.width, lessThanOrEqualTo(device.size.width));
        expect(
          size.width,
          closeTo(size.height, 0.01),
          reason: 'a square board',
        );
        repo.current = boardJson(
          phase: 'event',
          pos: {'a': sq.idx, 'b': 39},
          event: choiceEvent(
            square: sq.idx,
            deck: 'cesaret',
            options: deckOptions('cesaret', card.id, card.id),
          ),
          seq: 9,
        );
        await pumpBoard(tester, repo, device: device);
        await tester.ensureVisible(find.byKey(const ValueKey('board-skip')));
        expect(
          find.byKey(const ValueKey('board-skip')).hitTestable(),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull, reason: 'no overflow');
      });
    }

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
