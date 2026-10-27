import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/realtime/couple_pulse.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../../today/presentation/today_controller.dart';

int weekInt(Map<String, dynamic> row, String key) =>
    (row[key] as num?)?.toInt() ?? 0;
List<Map<String, dynamic>> weekRows(Object? rows) => [
  for (final row in rows as List? ?? const [])
    if (row is Map) row.cast<String, dynamic>(),
];

class WeekSummary {
  const WeekSummary(this.data);
  final Map<String, dynamic> data;
  DateTime get start => DateTime.parse(data['week_start'] as String);
  int get answers => weekInt(data, 'answered_together');
  int get same => weekInt(data, 'same');
  int get different => weekInt(data, 'different');
  int get games => weekInt(data, 'games');
  int get journeys => weekInt(data, 'journeys');

  /// Anything shared this week worth saying in numbers. A week without it is
  /// said in words ("Haftanın ilk ortak anı…"), never as three zeros.
  bool get hasActivity => answers > 0 || games > 0 || journeys > 0;
  // Old archived model verdicts never influence the choice distribution.
  int get openText => data.containsKey('open_text')
      ? weekInt(data, 'open_text')
      : (answers - same - different).clamp(0, answers);
  int get textSimilar => weekInt(data, 'text_similar');
  int get textDifferent => weekInt(data, 'text_different');
  int get textUncertain => weekInt(data, 'text_uncertain');
  List<Map<String, dynamic>> get days => weekRows(data['days']);
  List<Map<String, dynamic>> get formats => weekRows(data['formats']);
  List<Map<String, dynamic>> get topics => [
    ...weekRows(data['topics']),
    if (data['custom_topic'] is Map)
      (data['custom_topic'] as Map).cast<String, dynamic>(),
  ];
}

class WeeklyOverview {
  WeeklyOverview(Map<String, dynamic> data)
    : current = WeekSummary((data['current'] as Map).cast()),
      history = weekRows(data['history']),
      aiMine = data['ai_mine'] == true,
      aiBoth = data['ai_both'] == true;
  final WeekSummary current;
  final List<Map<String, dynamic>> history;
  final bool aiMine, aiBoth;
}

abstract interface class WeeklyRepository {
  Future<WeeklyOverview> overview();
  Future<WeekSummary> report(String id);
  Future<void> consent(bool enabled);
}

final weeklyRepositoryProvider = Provider<WeeklyRepository>(
  (ref) => _SupabaseWeekly(ref.watch(supabaseClientProvider)),
);

class _SupabaseWeekly implements WeeklyRepository {
  _SupabaseWeekly(this.client);
  final SupabaseClient client;
  @override
  Future<WeeklyOverview> overview() async => WeeklyOverview(
    (await client.rpc('weekly_overview').timeout(const Duration(seconds: 20))
            as Map)
        .cast<String, dynamic>(),
  );
  @override
  Future<WeekSummary> report(String id) async => WeekSummary(
    (await client
                .rpc('weekly_report', params: {'p_id': id})
                .timeout(const Duration(seconds: 20))
            as Map)
        .cast<String, dynamic>(),
  );
  @override
  Future<void> consent(bool enabled) async {
    await client
        .rpc('set_weekly_ai_consent', params: {'p_enabled': enabled})
        .timeout(const Duration(seconds: 20));
  }
}

final weeklyOverviewProvider = FutureProvider<WeeklyOverview?>((ref) async {
  final couple = ref.watch(sessionProvider.select((s) => s.value?.couple));
  if (couple?.isConnected != true) return null;
  ref.watch(todayControllerProvider.select((s) => s.value?.payload));
  ref.watch(pulseProvider(PulseTopic.today));
  ref.watch(pulseProvider(PulseTopic.sessions));
  // Keep an open Biz screen and native snapshot current across Monday rollover.
  final timer = Timer(const Duration(minutes: 1), ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return ref.read(weeklyRepositoryProvider).overview();
}, retry: (_, _) => null);
final weeklyReportProvider = FutureProvider.autoDispose
    .family<WeekSummary, String>((ref, id) {
      ref.watch(sessionProvider.select((s) => s.value?.couple?.id));
      return ref.read(weeklyRepositoryProvider).report(id);
    }, retry: (_, _) => null);
