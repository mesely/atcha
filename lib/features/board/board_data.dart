import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/realtime/broadcast_channels.dart';
import '../../core/supabase/failure.dart';
import '../../core/supabase/supabase_providers.dart';
import '../play/presentation/play_format.dart' show TurkishCase, turkishCase;
import '../session/presentation/session_controller.dart';

/// Ateş Yolu (1.2): an original adults-only roll-and-move board game for the
/// two partners, played live on two phones. The server owns the game (seats,
/// turns, dice, moves, cards, points, the end); this side sends intentions and
/// animates what the server decided.

/// One square of the board (`assets/board/board_content.json`).
@immutable
class BoardSquare {
  const BoardSquare({
    required this.idx,
    required this.kind,
    required this.title,
    required this.text,
    required this.icon,
    required this.hue,
    this.deck,
    this.steps,
    this.alev = 0,
    this.target,
  });

  factory BoardSquare.fromJson(Map<String, Object?> j) => BoardSquare(
    idx: (j['idx']! as num).toInt(),
    kind: '${j['kind']}',
    title: '${j['title']}',
    text: '${j['text']}',
    icon: '${j['icon']}',
    hue: '${j['hue']}',
    deck: j['deck'] as String?,
    steps: (j['steps'] as num?)?.toInt(),
    alev: (j['alev'] as num?)?.toInt() ?? 0,
    target: j['target'] as String?,
  );

  final int idx;
  final String kind;
  final String title;
  final String text;
  final String icon;
  final String hue;
  final String? deck;
  final int? steps;
  final int alev;
  final String? target;

  bool get corner => idx % 10 == 0;
}

/// A card of a deck: Ateş, Soru, Cesaret, Yakın Poz (a picture only), Final.
@immutable
class BoardCard {
  const BoardCard({
    required this.id,
    required this.deck,
    this.text = '',
    this.image,
    this.name,
    this.alt,
    this.sip,
    this.minutes,
    this.alev = 1,
    this.target,
  });

  factory BoardCard.fromJson(String deck, Map<String, Object?> j) => BoardCard(
    id: '${j['id']}',
    deck: deck,
    text: (j['text'] as String?) ?? '',
    image: j['image'] == null ? null : 'assets/board/poz/${j['image']}',
    name: j['name'] as String?,
    alt: j['alt'] as String?,
    sip: (j['sip'] as num?)?.toInt(),
    minutes: (j['minutes'] as num?)?.toInt(),
    alev: (j['alev'] as num?)?.toInt() ?? 1,
    target: j['target'] as String?,
  );

  final String id;
  final String deck;
  final String text;

  /// A position card's picture (an asset path); such a card has no text.
  final String? image;
  final String? name;
  final String? alt;
  final int? sip;
  final int? minutes;
  final int alev;
  final String? target;
}

@immutable
class BoardContent {
  const BoardContent({required this.squares, required this.cards});

  factory BoardContent.fromJson(Map<String, Object?> j) {
    final decks = (j['decks']! as Map).cast<String, Object?>();
    return BoardContent(
      squares: [
        for (final s in (j['squares']! as List))
          BoardSquare.fromJson((s as Map).cast<String, Object?>()),
      ],
      cards: {
        for (final MapEntry(:key, :value) in decks.entries)
          for (final c in (value! as List))
            '${(c as Map)['id']}': BoardCard.fromJson(
              key,
              c.cast<String, Object?>(),
            ),
      },
    );
  }

  final List<BoardSquare> squares;
  final Map<String, BoardCard> cards;

  int deckSize(String deck) => cards.values.where((c) => c.deck == deck).length;
}

final boardContentProvider = FutureProvider<BoardContent>((ref) async {
  final raw = await rootBundle.loadString('assets/board/board_content.json');
  return BoardContent.fromJson(
    (jsonDecode(raw) as Map).cast<String, Object?>(),
  );
});

/// The last roll the server made: both dice, the steps walked.
@immutable
class BoardRoll {
  const BoardRoll({
    required this.n,
    required this.seat,
    required this.d1,
    required this.d2,
    required this.from,
    required this.to,
    required this.path,
    required this.isDouble,
  });

  factory BoardRoll.fromJson(Map<String, Object?> j) => BoardRoll(
    n: (j['n'] as num?)?.toInt() ?? 0,
    seat: '${j['seat']}',
    d1: (j['d1'] as num?)?.toInt() ?? 1,
    d2: (j['d2'] as num?)?.toInt() ?? 1,
    from: (j['from'] as num?)?.toInt() ?? 0,
    to: (j['to'] as num?)?.toInt() ?? 0,
    path: [
      for (final p in (j['path'] as List?) ?? const []) (p as num).toInt(),
    ],
    isDouble: j['double'] == true,
  );

  final int n;
  final String seat;
  final int d1;
  final int d2;
  final int from;
  final int to;
  final List<int> path;
  final bool isDouble;
}

/// The game as the server sees it.
@immutable
class BoardGame {
  const BoardGame({
    required this.id,
    required this.status,
    required this.testMode,
    this.local = false,
    required this.mySeat,
    required this.seats,
    required this.ready,
    required this.target,
    required this.turn,
    required this.phase,
    required this.pos,
    required this.alev,
    required this.caged,
    required this.roll,
    required this.event,
    required this.seq,
    required this.winner,
  });

  factory BoardGame.fromJson(Map<String, Object?> j) {
    Map<String, int> ints(Object? v) => {
      for (final MapEntry(:key, :value)
          in ((v as Map?) ?? const {}).cast<String, Object?>().entries)
        key: (value as num?)?.toInt() ?? 0,
    };
    return BoardGame(
      id: '${j['id']}',
      status: '${j['status']}',
      testMode: j['test_mode'] == true,
      local: j['local'] == true,
      mySeat: j['my_seat'] as String?,
      seats: ((j['seats'] as Map?) ?? const {}).map(
        (k, v) => MapEntry('$k', '$v'),
      ),
      ready: {for (final k in ((j['ready'] as Map?) ?? const {}).keys) '$k'},
      target: (j['target'] as num?)?.toInt() ?? 30,
      turn: j['turn'] as String?,
      phase: j['phase'] as String?,
      pos: ints(j['pos']),
      alev: ints(j['alev']),
      caged: ints(j['caged']),
      roll: j['roll'] is Map
          ? BoardRoll.fromJson((j['roll']! as Map).cast<String, Object?>())
          : null,
      event: ((j['event'] as Map?) ?? const {}).cast<String, Object?>(),
      seq: (j['seq'] as num?)?.toInt() ?? 0,
      winner: j['winner'] as String?,
    );
  }

  final String id;

  /// lobby, playing, finished, abandoned.
  final String status;
  final bool testMode;

  /// Played on the phone that opened it (both seats), until the partner joins
  /// from their own phone.
  final bool local;

  /// Your seat (`a` or `b`); null in test mode, where you hold both.
  final String? mySeat;
  final Map<String, String> seats;
  final Set<String> ready;
  final int target;
  final String? turn;

  /// roll, event, finished.
  final String? phase;
  final Map<String, int> pos;
  final Map<String, int> alev;
  final Map<String, int> caged;
  final BoardRoll? roll;
  final Map<String, Object?> event;
  final int seq;
  final String? winner;

  String? get eventKind => event['kind'] as String?;
  bool get playing => status == 'playing';

  /// This phone plays both seats (it opened a game the partner has not
  /// joined).
  bool get bothSeatsHere => testMode || (local && mySeat == 'a');

  /// The partner's phone, before joining a game played on the other phone.
  bool get canJoin => local && mySeat == 'b' && (playing || status == 'lobby');

  /// The seat this phone acts in now: yours, or (one phone) whoever's turn it
  /// is (in the lobby, [fallback]).
  String actingSeat({String fallback = 'a'}) =>
      bothSeatsHere ? (turn ?? fallback) : (mySeat ?? 'a');

  bool isMyTurn() => playing && (bothSeatsHere || (turn == mySeat && !local));
}

abstract interface class BoardRepository {
  Future<BoardGame?> state({bool test = false});
  Future<BoardGame> open({bool test = false, int target = 30});
  Future<BoardGame> ready(String game, {bool ready = true, String? seat});
  Future<BoardGame> roll(String game, String request, {String? seat});
  Future<BoardGame> resolve(
    String game,
    String action,
    String request, {
    String? seat,
  });
  Future<BoardGame> leave(String game);
  Future<BoardGame> join(String game);
  Future<bool> isTester();

  /// Whether this couple is on the server's list for the game.
  Future<bool> allowed();
}

class SupabaseBoardRepository implements BoardRepository {
  SupabaseBoardRepository(this._client);

  final SupabaseClient _client;

  Future<BoardGame?> _call(String fn, [Map<String, Object?>? params]) async {
    try {
      final json = await _client.rpc<Object?>(fn, params: params);
      if (json == null) return null;
      if (json is! Map) throw const UnknownFailure();
      return BoardGame.fromJson(json.cast<String, Object?>());
    } catch (e) {
      throw mapError(e);
    }
  }

  Future<BoardGame> _must(String fn, Map<String, Object?> params) async =>
      (await _call(fn, params)) ?? (throw const UnknownFailure());

  @override
  Future<BoardGame?> state({bool test = false}) =>
      _call('board_state', {'p_test': test});

  @override
  Future<BoardGame> open({bool test = false, int target = 30}) =>
      _must('board_open', {'p_test': test, 'p_target': target});

  @override
  Future<BoardGame> ready(String game, {bool ready = true, String? seat}) =>
      _must('board_ready', {'p_game': game, 'p_ready': ready, 'p_seat': seat});

  @override
  Future<BoardGame> roll(String game, String request, {String? seat}) => _must(
    'board_roll',
    {'p_game': game, 'p_request': request, 'p_seat': seat},
  );

  @override
  Future<BoardGame> resolve(
    String game,
    String action,
    String request, {
    String? seat,
  }) => _must('board_resolve', {
    'p_game': game,
    'p_action': action,
    'p_request': request,
    'p_seat': seat,
  });

  @override
  Future<BoardGame> leave(String game) =>
      _must('board_leave', {'p_game': game});

  @override
  Future<BoardGame> join(String game) => _must('board_join', {'p_game': game});

  @override
  Future<bool> isTester() async {
    try {
      return await _client.rpc<Object?>('board_is_tester') == true;
    } on Object {
      return false;
    }
  }

  @override
  Future<bool> allowed() async =>
      await _client.rpc<Object?>('board_allowed') == true;
}

final boardRepositoryProvider = Provider<BoardRepository>(
  (ref) => SupabaseBoardRepository(ref.watch(supabaseClientProvider)),
);

/// Atchapoly is private: shown only when the server says this couple may play
/// (board_allowed). Unknown, offline or refused all read as no; the server
/// refuses everyone else's calls whatever the app shows.
final boardAllowedProvider = FutureProvider.autoDispose<bool>((ref) async {
  // Wait for the session: a link can open the board before it is in.
  final session = await ref.watch(sessionProvider.future);
  if (session?.isConnected != true) return false;
  return ref.read(boardRepositoryProvider).allowed();
}, retry: (_, _) => null);

/// A fresh request id for each tap (the server ignores the same id twice).
String boardRequestId() {
  final r = math.Random.secure();
  String hex(int n) =>
      List.generate(n, (_) => r.nextInt(16).toRadixString(16)).join();
  return '${hex(8)}-${hex(4)}-4${hex(3)}-a${hex(3)}-${hex(12)}';
}

/// "Our game changed" and "come and play": Realtime broadcast between the two
/// phones (nothing stored, no content in the message).
abstract interface class BoardSignal {
  Stream<void> changes(String coupleId);
  Stream<void> invites(String coupleId);
  void ping(String coupleId);
  void invite(String coupleId);
}

class SupabaseBoardSignal implements BoardSignal {
  SupabaseBoardSignal(this._channels);

  final BroadcastChannels _channels;

  static String _name(String coupleId) => 'board:$coupleId';

  @override
  Stream<void> changes(String coupleId) =>
      _channels.listen(_name(coupleId), 'changed', onSubscribed: true);

  @override
  Stream<void> invites(String coupleId) =>
      _channels.listen(_name(coupleId), 'invite');

  @override
  void ping(String coupleId) => _channels.send(_name(coupleId), 'changed');

  @override
  void invite(String coupleId) => _channels.send(_name(coupleId), 'invite');
}

class NoBoardSignal implements BoardSignal {
  const NoBoardSignal();
  @override
  Stream<void> changes(String coupleId) => const Stream.empty();
  @override
  Stream<void> invites(String coupleId) => const Stream.empty();
  @override
  void ping(String coupleId) {}
  @override
  void invite(String coupleId) {}
}

final boardSignalProvider = Provider<BoardSignal>((ref) {
  try {
    return SupabaseBoardSignal(ref.watch(broadcastChannelsProvider));
  } on Object {
    return const NoBoardSignal();
  }
});

/// A card or square line with the two names in: `{active}` and `{partner}`,
/// with a case ending after an apostrophe ('in, 'e, 'i) put in for the name
/// (the same Turkish rules as the rest of the app, exceptions included).
String boardText(
  String text, {
  required String active,
  required String partner,
}) {
  String fill(String src, String key, String name) => src.replaceAllMapped(
    RegExp(
      "\\{$key\\}('(in|ın|un|ün|nin|nın|nun|nün|e|a|ye|ya|i|ı|u|ü|yi|yı|yu|yü))?",
    ),
    (m) {
      final ending = m.group(2);
      if (ending == null) return name;
      final c = switch (ending) {
        'e' || 'a' || 'ye' || 'ya' => TurkishCase.dative,
        'i' ||
        'ı' ||
        'u' ||
        'ü' ||
        'yi' ||
        'yı' ||
        'yu' ||
        'yü' => TurkishCase.accusative,
        _ => TurkishCase.genitive,
      };
      return turkishCase(name, c);
    },
  );
  return fill(fill(text, 'active', active), 'partner', partner);
}
