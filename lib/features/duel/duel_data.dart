import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/realtime/broadcast_channels.dart';
import '../../core/realtime/couple_pulse.dart';
import '../../core/supabase/failure.dart';
import '../../core/supabase/supabase_providers.dart';
import '../question/domain/activity_item.dart';
import '../session/presentation/session_controller.dart';

/// One person's way through a 64-option bracket, "lider devam eder": the
/// leader stays, the next challenger comes. 63 picks; nothing is lost when
/// you leave halfway.
@immutable
class DuelProgress {
  const DuelProgress({
    required this.order,
    required this.champion,
    required this.next,
    required this.wins,
    required this.lostAt,
  });

  /// A fresh bracket. Both partners meet the options in the same order (a
  /// shuffle seeded by the topic and week), so their results compare.
  factory DuelProgress.start(int count, String seed) {
    final order = List<int>.generate(count, (i) => i)
      ..shuffle(math.Random(_stableHash(seed)));
    return DuelProgress(
      order: order,
      champion: order.first,
      next: 1,
      wins: const {},
      lostAt: const {},
    );
  }

  factory DuelProgress.fromJson(Map<String, Object?> json, int count) {
    final order = [
      for (final i in (json['order'] as List?) ?? const [])
        if (i is num) i.toInt(),
    ];
    if (order.length != count) return DuelProgress.start(count, 'x');
    Map<int, int> ints(Object? m) => {
      if (m is Map)
        for (final e in m.entries)
          if (int.tryParse('${e.key}') case final k? when e.value is num)
            k: (e.value as num).toInt(),
    };
    return DuelProgress(
      order: order,
      champion: (json['champion'] as num?)?.toInt() ?? order.first,
      next: (json['next'] as num?)?.toInt() ?? 1,
      wins: ints(json['wins']),
      lostAt: ints(json['lost_at']),
    );
  }

  final List<int> order;
  final int champion;

  /// The position in [order] of the next challenger; [order.length] when
  /// the bracket is done.
  final int next;
  final Map<int, int> wins;

  /// The pick number at which an option lost (later = it lasted longer).
  final Map<int, int> lostAt;

  bool get finished => next >= order.length;
  int get picks => next - 1;
  int get total => order.length - 1;
  int? get challenger => finished ? null : order[next];

  /// The leader stays when [leaderWins], otherwise the challenger leads.
  DuelProgress pick({required bool leaderWins}) {
    final other = challenger;
    if (other == null) return this;
    final winner = leaderWins ? champion : other;
    final loser = leaderWins ? other : champion;
    return DuelProgress(
      order: order,
      champion: winner,
      next: next + 1,
      wins: {...wins, winner: (wins[winner] ?? 0) + 1},
      lostAt: {...lostAt, loser: next},
    );
  }

  /// The champion first, then by wins, then by how long they lasted.
  List<int> top(int n) {
    final seen = {champion, ...wins.keys, ...lostAt.keys};
    final ranked = seen.toList()
      ..sort((a, b) {
        if (a == champion) return -1;
        if (b == champion) return 1;
        final w = (wins[b] ?? 0).compareTo(wins[a] ?? 0);
        if (w != 0) return w;
        return (lostAt[b] ?? 0).compareTo(lostAt[a] ?? 0);
      });
    return ranked.take(n).toList();
  }

  Map<String, Object?> toJson() => {
    'order': order,
    'champion': champion,
    'next': next,
    'wins': {for (final e in wins.entries) '${e.key}': e.value},
    'lost_at': {for (final e in lostAt.entries) '${e.key}': e.value},
  };
}

/// FNV-1a: the same number for the same seed on every device and run.
int _stableHash(String s) {
  var h = 0x811c9dc5;
  for (final c in s.codeUnits) {
    h = ((h ^ c) * 0x01000193) & 0x7fffffff;
  }
  return h;
}

/// This week's duel, played together (`duel_match`): one bracket for the
/// couple. It starts when both have joined; a round moves on only when both
/// pick the same side.
@immutable
class DuelMatch {
  const DuelMatch({
    required this.week,
    required this.topicId,
    required this.title,
    required this.options,
    required this.joinedMe,
    required this.joinedPartner,
    required this.partnerPicked,
    required this.conflict,
    required this.finished,
    this.optionsI18n = const {},
    this.sourceName,
    this.sourceLicense,
    this.state,
    this.myPick,
    this.partnerPick,
  });

  factory DuelMatch.fromJson(Map<String, Object?> json) {
    final topic = (json['topic']! as Map).cast<String, Object?>();
    final options = [
      for (final o in (topic['options'] as List?) ?? const [])
        if (o is String) o,
    ];
    final i18n = topic['options_i18n'];
    final state = json['state'];
    return DuelMatch(
      week: DateTime.parse(json['week']! as String),
      topicId: topic['id']! as String,
      title: LocalizedText.fromJson(topic['title']),
      options: options,
      optionsI18n: {
        if (i18n is Map)
          for (final e in i18n.entries)
            if (e.value is List && (e.value as List).length == options.length)
              '${e.key}': [for (final o in e.value as List) '$o'],
      },
      sourceName: (topic['source'] as Map?)?['name'] as String?,
      sourceLicense: (topic['source'] as Map?)?['license'] as String?,
      state: state is Map
          ? DuelProgress.fromJson(state.cast<String, Object?>(), options.length)
          : null,
      joinedMe: json['joined_me'] == true,
      joinedPartner: json['joined_partner'] == true,
      myPick: json['my_pick'] as String?,
      partnerPicked: json['partner_picked'] == true,
      partnerPick: json['partner_pick'] as String?,
      conflict: json['conflict'] == true,
      finished: json['finished'] == true,
    );
  }

  final DateTime week;
  final String topicId;

  /// Where the options come from (open data), when the topic says so.
  final String? sourceName;
  final String? sourceLicense;
  final LocalizedText title;
  final List<String> options;

  /// The same options per language, in the same order (picks are indices,
  /// so both partners play one bracket whatever language each reads).
  final Map<String, List<String>> optionsI18n;

  /// [options] in [language], with the content fallback (language → English
  /// → the Turkish source).
  List<String> optionsIn(String language) {
    final base = language.split(RegExp('[-_]')).first;
    return optionsI18n[language] ??
        optionsI18n[base] ??
        (base == 'pt' ? optionsI18n['pt-BR'] : null) ??
        (base == 'tr' ? null : optionsI18n['en']) ??
        options;
  }

  /// The shared bracket; null until someone joined.
  final DuelProgress? state;
  final bool joinedMe;
  final bool joinedPartner;

  /// `leader` or `challenger` for the open round.
  final String? myPick;
  final bool partnerPicked;

  /// The partner's side for the open round, as soon as they picked (the
  /// server is the source; never guessed on this phone).
  final String? partnerPick;

  /// Both picked, differently: pick again until you agree.
  final bool conflict;
  final bool finished;

  bool get started => joinedMe && joinedPartner && state != null;
}

abstract interface class DuelRepository {
  Future<DuelMatch> match();
  Future<DuelMatch> join();
  Future<DuelMatch> pick(int next, String side);

  /// Invites the partner (a `duel_invite` notification). Returns when the
  /// next invitation is allowed; the server keeps 10 minutes between two.
  Future<DateTime> invite();
}

class SupabaseDuelRepository implements DuelRepository {
  SupabaseDuelRepository(this._ref);

  final Ref _ref;

  Future<DuelMatch> _call(String fn, [Map<String, Object?>? params]) async {
    try {
      final json = await _ref
          .read(supabaseClientProvider)
          .rpc<Object?>(fn, params: params)
          .timeout(const Duration(seconds: 20));
      return DuelMatch.fromJson((json! as Map).cast<String, Object?>());
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<DuelMatch> match() => _call('duel_match');

  @override
  Future<DuelMatch> join() => _call('duel_join');

  @override
  Future<DuelMatch> pick(int next, String side) =>
      _call('duel_pick', {'p_next': next, 'p_side': side});

  @override
  Future<DateTime> invite() async {
    try {
      final json = await _ref
          .read(supabaseClientProvider)
          .rpc<Object?>('duel_invite')
          .timeout(const Duration(seconds: 20));
      final at = json is Map
          ? DateTime.tryParse('${json['available_at']}')
          : null;
      return at ?? DateTime.now().add(duelInviteCooldown);
    } catch (e) {
      throw mapError(e);
    }
  }
}

/// Time between two duel invitations (mirrors `duel_invite`).
const duelInviteCooldown = Duration(minutes: 10);

final duelRepositoryProvider = Provider<DuelRepository>(
  SupabaseDuelRepository.new,
);

final duelProvider = FutureProvider<DuelMatch?>((ref) async {
  final couple = ref.watch(sessionProvider.select((s) => s.value?.couple));
  if (couple?.isConnected != true) return null;
  ref.watch(pulseProvider(PulseTopic.sessions));
  return ref.read(duelRepositoryProvider).match();
}, retry: (_, _) => null);

/// "Something changed in our duel": a Realtime broadcast between the two
/// phones, so the other one refetches the authoritative match at once
/// (nothing stored, no content in the message). Also fires when the
/// channel (re)connects, so a phone that was away catches up.
abstract interface class DuelSignal {
  Stream<void> changes(String coupleId);
  void ping(String coupleId);
}

/// Over [BroadcastChannels]: one channel per couple, shared and counted.
class SupabaseDuelSignal implements DuelSignal {
  SupabaseDuelSignal(this._channels);

  final BroadcastChannels _channels;

  static String _name(String coupleId) => 'duel:$coupleId';

  @override
  Stream<void> changes(String coupleId) =>
      _channels.listen(_name(coupleId), 'changed', onSubscribed: true);

  @override
  void ping(String coupleId) => _channels.send(_name(coupleId), 'changed');
}

class NoDuelSignal implements DuelSignal {
  const NoDuelSignal();
  @override
  Stream<void> changes(String coupleId) => const Stream.empty();
  @override
  void ping(String coupleId) {}
}

final duelSignalProvider = Provider<DuelSignal>((ref) {
  try {
    return SupabaseDuelSignal(ref.watch(broadcastChannelsProvider));
  } on Object {
    return const NoDuelSignal();
  }
});
