import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/realtime/couple_pulse.dart';
import '../../core/supabase/failure.dart';
import '../../core/supabase/supabase_providers.dart';
import '../question/domain/activity_item.dart' show LocalizedText;
import '../session/presentation/session_controller.dart';

/// Which of the three weekly games it is. The order is fixed by the server
/// (duel, then the ranking game, then Açık Artırma) and the same for both
/// partners.
///
/// The ranking game puts a list of public things (films by year, a Top 10)
/// in order and compares each of you with the real order; neither of you is
/// asked about the other's answer. The server still stores that week as
/// `predict`, a name from before it was called Sıralama, so the wire value
/// is mapped here and nowhere else.
enum WeeklyKind {
  duel,
  ranking,
  auction;

  static WeeklyKind parse(Object? v) => switch (v) {
    'predict' || 'ranking' => WeeklyKind.ranking,
    'auction' => WeeklyKind.auction,
    _ => WeeklyKind.duel,
  };
}

@immutable
class WeeklyItem {
  const WeeklyItem({required this.id, required this.label, this.price});

  factory WeeklyItem.fromJson(Map<String, Object?> json) => WeeklyItem(
    id: json['id']! as String,
    label: LocalizedText.fromJson(json['label']),
    price: (json['price'] as num?)?.toInt(),
  );

  final String id;
  final LocalizedText label;

  /// Açık Artırma only: what it costs out of the budget.
  final int? price;
}

/// What the game shows once both of you have answered.
@immutable
class WeeklyResult {
  const WeeklyResult({
    this.truth = const [],
    this.scores = const {},
    this.exact = const {},
    this.answers = const {},
    this.facts = const {},
    this.totals = const {},
    this.allVoted = false,
    this.winner,
  });

  factory WeeklyResult.fromJson(Map<String, Object?> json) {
    List<String> ids(Object? v) => [
      for (final x in (v as List?) ?? const []) '$x',
    ];
    final scores = <String, int>{};
    final exact = <String, int>{};
    if (json['scores'] case final Map<String, Object?> s) {
      for (final e in s.entries) {
        final m = e.value as Map<String, Object?>;
        scores[e.key] = (m['score'] as num).toInt();
        exact[e.key] = (m['exact'] as num).toInt();
      }
    }
    final answers = <String, List<String>>{};
    final raw = json['answers'] ?? json['rosters'];
    if (raw is Map) {
      for (final e in raw.entries) {
        final a = e.value as Map<String, Object?>;
        answers['${e.key}'] = ids(a['order'] ?? a['pick']);
      }
    }
    final facts = <String, (num, String)>{};
    if (json['facts'] case final Map<String, Object?> f) {
      for (final e in f.entries) {
        final m = e.value as Map<String, Object?>;
        if (m['n'] is num) facts[e.key] = (m['n']! as num, '${m['u']}');
      }
    }
    final totals = <String, int>{};
    if (json['totals'] case final Map<String, Object?> t) {
      for (final e in t.entries) {
        totals[e.key] = (e.value as num).toInt();
      }
    }
    return WeeklyResult(
      truth: ids(json['truth']),
      scores: scores,
      exact: exact,
      answers: answers,
      facts: facts,
      totals: totals,
      allVoted: json['all_voted'] == true,
      winner: json['winner'] as String?,
    );
  }

  /// Ranking game: the real order, first to last.
  final List<String> truth;
  final Map<String, int> scores;
  final Map<String, int> exact;

  /// Everyone's answer by user id: an order (ranking game) or a roster
  /// (Açık Artırma).
  final Map<String, List<String>> answers;
  final Map<String, (num, String)> facts;
  final Map<String, int> totals;
  final bool allVoted;

  /// The user id whose roster won the vote; null while open or split.
  final String? winner;
}

@immutable
class WeeklyGame {
  const WeeklyGame({
    required this.week,
    required this.kind,
    this.empty = false,
    this.listId,
    this.title = const LocalizedText({}),
    this.subtitle = const LocalizedText({}),
    this.sourceName,
    this.sourceUrl,
    this.sourceLicense,
    this.sourceNote,
    this.budget,
    this.items = const [],
    this.myAnswer,
    this.partnerAnswered = false,
    this.revealed = false,
    this.result,
    this.myVote,
    this.partnerVoted = false,
    this.finished = false,
  });

  factory WeeklyGame.fromJson(Map<String, Object?> json) {
    final kind = WeeklyKind.parse(json['kind']);
    final list = json['list'];
    if (list is! Map) {
      return WeeklyGame(
        week: DateTime.parse(json['week']! as String),
        kind: kind,
        empty: json['empty'] == true,
      );
    }
    final source = (list['source'] as Map?) ?? const {};
    final mine = json['my_answer'];
    final result = json['result'];
    return WeeklyGame(
      week: DateTime.parse(json['week']! as String),
      kind: kind,
      listId: list['id'] as String?,
      title: LocalizedText.fromJson(list['title']),
      subtitle: LocalizedText.fromJson(list['subtitle']),
      sourceName: source['name'] as String?,
      sourceUrl: source['url'] as String?,
      sourceLicense: source['license'] as String?,
      sourceNote: source['note'] == null
          ? null
          : LocalizedText.fromJson(source['note']),
      budget: (list['budget'] as num?)?.toInt(),
      items: [
        for (final i in (list['items'] as List?) ?? const [])
          WeeklyItem.fromJson((i as Map).cast<String, Object?>()),
      ],
      myAnswer: mine is Map
          ? [for (final x in (mine['order'] ?? mine['pick']) as List) '$x']
          : null,
      partnerAnswered: json['partner_answered'] == true,
      revealed: json['revealed'] == true,
      result: result is Map
          ? WeeklyResult.fromJson(result.cast<String, Object?>())
          : null,
      myVote: json['my_vote'] as String?,
      partnerVoted: json['partner_voted'] == true,
      finished: json['finished'] == true,
    );
  }

  final DateTime week;
  final WeeklyKind kind;
  final bool empty;
  final String? listId;
  final LocalizedText title;
  final LocalizedText subtitle;
  final String? sourceName;
  final String? sourceUrl;
  final String? sourceLicense;
  final LocalizedText? sourceNote;
  final int? budget;
  final List<WeeklyItem> items;
  final List<String>? myAnswer;
  final bool partnerAnswered;
  final bool revealed;
  final WeeklyResult? result;
  final String? myVote;
  final bool partnerVoted;
  final bool finished;

  bool get answered => myAnswer != null;

  WeeklyItem? item(String id) {
    for (final i in items) {
      if (i.id == id) return i;
    }
    return null;
  }
}

abstract interface class WeeklyGameRepository {
  Future<WeeklyGame> current();

  /// Ranking game: all ten ids in your order; Açık Artırma: your five picks.
  Future<WeeklyGame> submit(WeeklyKind kind, List<String> ids);

  /// Açık Artırma: the roster you think is better (your own or the other).
  Future<WeeklyGame> vote(String userId);
}

class SupabaseWeeklyGameRepository implements WeeklyGameRepository {
  SupabaseWeeklyGameRepository(this._ref);

  final Ref _ref;

  Future<WeeklyGame> _call(String fn, [Map<String, Object?>? params]) async {
    try {
      final json = await _ref
          .read(supabaseClientProvider)
          .rpc<Object?>(fn, params: params)
          .timeout(const Duration(seconds: 20));
      return WeeklyGame.fromJson((json! as Map).cast<String, Object?>());
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<WeeklyGame> current() => _call('weekly_game');

  @override
  Future<WeeklyGame> submit(WeeklyKind kind, List<String> ids) =>
      _call('weekly_game_submit', {
        'p_answer': kind == WeeklyKind.ranking ? {'order': ids} : {'pick': ids},
      });

  @override
  Future<WeeklyGame> vote(String userId) =>
      _call('weekly_game_vote', {'p_for': userId});
}

final weeklyGameRepositoryProvider = Provider<WeeklyGameRepository>(
  SupabaseWeeklyGameRepository.new,
);

/// This week's game for the couple; null until a partner is connected.
final weeklyGameProvider = FutureProvider<WeeklyGame?>((ref) async {
  final couple = ref.watch(sessionProvider.select((s) => s.value?.couple));
  if (couple?.isConnected != true) return null;
  ref.watch(pulseProvider(PulseTopic.sessions));
  return ref.read(weeklyGameRepositoryProvider).current();
}, retry: (_, _) => null);
