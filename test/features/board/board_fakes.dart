import 'dart:convert';
import 'dart:io';

import 'package:atcha/features/board/board_data.dart';

/// The game's own lines and pictures are private (.gitignore). Where they are
/// missing (a clone, CI) the same board with placeholder lines stands in.
final hasPrivateBoard = File('assets/board/board_content.json').existsSync();

BoardContent loadBoardContent() => BoardContent.fromJson(
  (jsonDecode(
    File(
      hasPrivateBoard
          ? 'assets/board/board_content.json'
          : 'test/features/board/sample_content.json',
    ).readAsStringSync(),
  ) as Map).cast<String, Object?>(),
);

/// A game snapshot as the server sends it.
Map<String, Object?> boardJson({
  String status = 'playing',
  bool test = false,
  bool local = false,
  String? mySeat = 'a',
  Set<String> ready = const {'a', 'b'},
  String? turn = 'a',
  String? phase = 'roll',
  Map<String, int> pos = const {'a': 0, 'b': 0},
  Map<String, int> alev = const {'a': 0, 'b': 0},
  Map<String, Object?>? roll,
  Map<String, Object?> event = const {},
  int seq = 1,
  String? winner,
  int target = 30,
}) => {
  'id': 'g1',
  'status': status,
  'test_mode': test,
  'local': local,
  'my_seat': test ? null : mySeat,
  'seats': {'a': 'u-a', 'b': test ? 'u-a' : 'u-b'},
  'ready': {for (final r in ready) r: true},
  'target': target,
  'turn': turn,
  'phase': phase,
  'pos': pos,
  'alev': alev,
  'caged': {'a': 0, 'b': 0},
  'roll': roll,
  'event': event,
  'rolls': (roll?['n'] as int?) ?? 0,
  'seq': seq,
  'winner': winner,
};

/// Plays back what the server would answer, and records the intentions.
class FakeBoard implements BoardRepository {
  FakeBoard({this.current, this.tester = false, this.mayPlay = true});

  Map<String, Object?>? current;
  bool tester;

  /// What the server says to board_allowed.
  bool mayPlay;

  /// What the next action answers with (else the current state).
  Map<String, Object?>? next;
  final calls = <String>[];

  BoardGame _answer() {
    if (next != null) {
      current = next;
      next = null;
    }
    return BoardGame.fromJson(current!);
  }

  @override
  Future<BoardGame?> state({bool test = false}) async =>
      current == null ? null : BoardGame.fromJson(current!);

  @override
  Future<BoardGame> open({bool test = false, int target = 30}) async {
    calls.add('open:$test:$target');
    next ??= boardJson(
      status: 'lobby',
      ready: const {},
      turn: null,
      phase: null,
      test: test,
      target: target,
    );
    return _answer();
  }

  @override
  Future<BoardGame> ready(
    String game, {
    bool ready = true,
    String? seat,
  }) async {
    calls.add('ready:$ready:$seat');
    return _answer();
  }

  @override
  Future<BoardGame> roll(String game, String request, {String? seat}) async {
    calls.add('roll:$seat');
    return _answer();
  }

  @override
  Future<BoardGame> resolve(
    String game,
    String action,
    String request, {
    String? seat,
  }) async {
    calls.add('resolve:$action:$seat');
    return _answer();
  }

  @override
  Future<BoardGame> leave(String game) async {
    calls.add('leave');
    return _answer();
  }

  @override
  Future<BoardGame> join(String game) async {
    calls.add('join');
    return _answer();
  }

  @override
  Future<bool> isTester() async => tester;

  @override
  Future<bool> allowed() async => mayPlay;
}

/// A square's choice of two, as the server sends it.
Map<String, Object?> choiceEvent({
  required int square,
  required String deck,
  required List<Map<String, Object?>> options,
  String seat = 'a',
  bool redrawn = false,
}) => {
  'kind': 'choice',
  'square': square,
  'deck': deck,
  'options': options,
  'seat': seat,
  if (redrawn) 'redrawn': true,
};

/// The two options a deck square of [deck] offers ([a], [b] card ids).
List<Map<String, Object?>> deckOptions(String deck, String a, String b) =>
    deck == 'cesaret'
    ? [
        {'card': a, 'variant': 'dare', 'alev': 2},
        {'card': a, 'variant': 'alt', 'alev': 2},
      ]
    : [
        {'card': a, 'alev': 2},
        {'card': b, 'alev': 3},
      ];
