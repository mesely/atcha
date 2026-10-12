import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

/// This week's duel for the couple (`duel_current`).
@immutable
class DuelWeek {
  const DuelWeek({
    required this.week,
    required this.topicId,
    required this.title,
    required this.tone,
    required this.options,
    required this.partnerStarted,
    required this.partnerFinished,
    this.mine,
    this.partner,
  });

  factory DuelWeek.fromJson(Map<String, Object?> json) {
    final topic = (json['topic']! as Map).cast<String, Object?>();
    final options = [
      for (final o in (topic['options'] as List?) ?? const [])
        if (o is String) o,
    ];
    final mine = (json['mine'] as Map?)?.cast<String, Object?>();
    final partner = json['partner_progress'];
    return DuelWeek(
      week: DateTime.parse(json['week']! as String),
      topicId: topic['id']! as String,
      title: LocalizedText.fromJson(topic['title']),
      tone: topic['tone'] as String? ?? 'light',
      options: options,
      mine: mine == null || mine['progress'] is! Map
          ? null
          : DuelProgress.fromJson(
              (mine['progress']! as Map).cast<String, Object?>(),
              options.length,
            ),
      partnerStarted: json['partner_started'] == true,
      partnerFinished: json['partner_finished'] == true,
      partner: partner is Map
          ? DuelProgress.fromJson(
              partner.cast<String, Object?>(),
              options.length,
            )
          : null,
    );
  }

  final DateTime week;
  final String topicId;
  final LocalizedText title;
  final String tone;
  final List<String> options;
  final DuelProgress? mine;
  final bool partnerStarted;
  final bool partnerFinished;

  /// Sealed until both finished.
  final DuelProgress? partner;

  String get seed => '$topicId:${week.toIso8601String().substring(0, 10)}';
}

abstract interface class DuelRepository {
  Future<DuelWeek> current();
  Future<DuelWeek> save(String topicId, DuelProgress progress);
}

class SupabaseDuelRepository implements DuelRepository {
  SupabaseDuelRepository(this._ref);

  final Ref _ref;

  Future<DuelWeek> _call(String fn, [Map<String, Object?>? params]) async {
    try {
      final json = await _ref
          .read(supabaseClientProvider)
          .rpc<Object?>(fn, params: params)
          .timeout(const Duration(seconds: 20));
      return DuelWeek.fromJson((json! as Map).cast<String, Object?>());
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<DuelWeek> current() => _call('duel_current');

  @override
  Future<DuelWeek> save(String topicId, DuelProgress progress) =>
      _call('duel_save', {
        'p_topic': topicId,
        'p_progress': progress.toJson(),
        'p_finished': progress.finished,
      });
}

final duelRepositoryProvider = Provider<DuelRepository>(
  SupabaseDuelRepository.new,
);

final duelProvider = FutureProvider<DuelWeek?>((ref) async {
  final couple = ref.watch(sessionProvider.select((s) => s.value?.couple));
  if (couple?.isConnected != true) return null;
  ref.watch(pulseProvider(PulseTopic.sessions));
  return ref.read(duelRepositoryProvider).current();
}, retry: (_, _) => null);
