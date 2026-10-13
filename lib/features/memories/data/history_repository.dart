import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/realtime/couple_pulse.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../question/domain/activity_item.dart';
import '../../session/presentation/session_controller.dart';

/// One finished thing on a Geçmiş day: a round, a quiz or a journey.
@immutable
class HistoryActivity {
  const HistoryActivity({
    required this.id,
    required this.kind,
    required this.title,
    required this.category,
    this.gameTypeId,
    this.guideId,
  });

  factory HistoryActivity.fromJson(Map<String, Object?> json) =>
      HistoryActivity(
        id: json['id']! as String,
        kind: json['kind'] as String? ?? 'game',
        title: LocalizedText.fromJson(json['title']),
        category: json['category'] as String? ?? 'game',
        gameTypeId: json['game_type_id'] as String?,
        guideId: json['guide_id'] as String?,
      );

  final String id;
  final String kind;
  final LocalizedText title;

  /// `quiz`, `game` or `guide`.
  final String category;
  final String? gameTypeId;
  final String? guideId;
}

/// What you learned about your partner that day: their open answer.
@immutable
class HistoryLearned {
  const HistoryLearned({
    required this.prompt,
    required this.text,
    required this.activityId,
  });

  final LocalizedText prompt;
  final String text;
  final String activityId;
}

/// The days Geçmiş shows with a conversation: only those whose
/// conversation one of you saved ([savedActivities]: activity ids from
/// Kaydedilenler). A conversation never appears because it happened, was
/// revealed, got a reaction or is old.
List<HistoryDay> savedConversationDays(
  Iterable<HistoryDay> days,
  Set<String> savedActivities,
) => [
  for (final d in days)
    if (d.learned case final l? when savedActivities.contains(l.activityId)) d,
];

/// A round the two of you played on one phone before linking.
@immutable
class HistorySolo {
  const HistorySolo({
    required this.id,
    required this.gameTypeId,
    required this.same,
    required this.different,
    required this.names,
  });

  factory HistorySolo.fromJson(Map<String, Object?> json) {
    final payload = (json['payload'] as Map?)?.cast<String, Object?>() ?? {};
    return HistorySolo(
      id: json['id']! as String,
      gameTypeId: json['game_type_id'] as String?,
      same: (payload['same'] as num?)?.toInt() ?? 0,
      different: (payload['different'] as num?)?.toInt() ?? 0,
      names: [
        for (final n in (payload['names'] as List?) ?? const [])
          if (n is String) n,
      ],
    );
  }

  final String id;
  final String? gameTypeId;
  final int same;
  final int different;
  final List<String> names;
}

/// One Geçmiş day (`history_days`): what you revealed, how alike you were,
/// what you learned, what you finished.
@immutable
class HistoryDay {
  const HistoryDay({
    required this.day,
    required this.answered,
    required this.same,
    required this.different,
    required this.open,
    required this.activities,
    required this.questionActivities,
    required this.solo,
    this.learned,
  });

  factory HistoryDay.fromJson(Map<String, Object?> json) {
    final learned = json['learned'];
    return HistoryDay(
      day: DateTime.parse(json['day']! as String),
      answered: (json['answered'] as num?)?.toInt() ?? 0,
      same: (json['same'] as num?)?.toInt() ?? 0,
      different: (json['different'] as num?)?.toInt() ?? 0,
      open: (json['open'] as num?)?.toInt() ?? 0,
      learned: learned is Map && learned['text'] is String
          ? HistoryLearned(
              prompt: LocalizedText.fromJson(learned['prompt']),
              text: learned['text']! as String,
              activityId: learned['activity_id']! as String,
            )
          : null,
      activities: [
        for (final a in (json['activities'] as List?) ?? const [])
          if (a is Map) HistoryActivity.fromJson(a.cast<String, Object?>()),
      ],
      questionActivities: [
        for (final id in (json['questions'] as List?) ?? const [])
          if (id is String) id,
      ],
      solo: [
        for (final s in (json['solo'] as List?) ?? const [])
          if (s is Map) HistorySolo.fromJson(s.cast<String, Object?>()),
      ],
    );
  }

  final DateTime day;
  final int answered;
  final int same;
  final int different;
  final int open;
  final HistoryLearned? learned;
  final List<HistoryActivity> activities;

  /// Daily-question activities revealed that day.
  final List<String> questionActivities;
  final List<HistorySolo> solo;

  bool get isEmpty =>
      answered == 0 && activities.isEmpty && solo.isEmpty && learned == null;
}

abstract interface class HistoryRepository {
  Future<List<HistoryDay>> days({DateTime? before, int limit = 21});
}

class SupabaseHistoryRepository implements HistoryRepository {
  SupabaseHistoryRepository(this._ref);

  final Ref _ref;

  @override
  Future<List<HistoryDay>> days({DateTime? before, int limit = 21}) async {
    try {
      final rows = await _ref
          .read(supabaseClientProvider)
          .rpc<Object?>(
            'history_days',
            params: {
              'p_before': before?.toIso8601String().substring(0, 10),
              'p_limit': limit,
            },
          )
          .timeout(const Duration(seconds: 20));
      return [
        for (final r in (rows as List?) ?? const [])
          if (r is Map) HistoryDay.fromJson(r.cast<String, Object?>()),
      ];
    } catch (e) {
      throw mapError(e);
    }
  }
}

final historyRepositoryProvider = Provider<HistoryRepository>(
  SupabaseHistoryRepository.new,
);

/// Geçmiş days, newest first; [HistoryController.loadMore] adds older ones.
final historyProvider =
    AsyncNotifierProvider<HistoryController, List<HistoryDay>>(
      HistoryController.new,
      retry: (_, _) => null,
    );

class HistoryController extends AsyncNotifier<List<HistoryDay>> {
  static const pageSize = 21;
  bool _more = true;
  bool _loading = false;

  bool get hasMore => _more;

  @override
  Future<List<HistoryDay>> build() async {
    ref
      ..watch(sessionProvider.select((s) => s.value?.couple?.id))
      ..watch(pulseProvider(PulseTopic.today))
      ..watch(pulseProvider(PulseTopic.sessions));
    final days = await ref.read(historyRepositoryProvider).days();
    _more = days.length >= pageSize;
    return days;
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || current.isEmpty || !_more || _loading) return;
    _loading = true;
    try {
      final older = await ref
          .read(historyRepositoryProvider)
          .days(before: current.last.day);
      _more = older.length >= pageSize;
      state = AsyncData([...current, ...older]);
    } finally {
      _loading = false;
    }
  }
}
