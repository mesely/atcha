import 'dart:async' as async;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/month_insights.dart';
import '../domain/timeline_entry.dart';
import '../domain/us_catalog.dart';

/// Reads the couple space: the timeline, monthly insights and the titles
/// the timeline shows. Every method is one request; failures are mapped to
/// [AppFailure].
abstract interface class UsRepository {
  /// One page of `timeline(p_before, p_before_id, p_limit)`, ordered by
  /// `at` descending, then id. To continue after a row, pass its `at` as
  /// [before] and its id as [beforeId]: rows sharing that instant are then
  /// neither skipped nor repeated. With [before] alone it is an exclusive
  /// upper bound on `at` (positioning at a date).
  Future<List<TimelineEntry>> fetchTimeline({
    DateTime? before,
    String? beforeId,
    int limit,
  });

  /// `insights(p_month)` for the month containing [month].
  Future<MonthInsights> fetchInsights(DateTime month);

  /// Pack and game type titles (`select id, title`), one query each.
  Future<UsCatalog> fetchCatalog();
}

class SupabaseUsRepository implements UsRepository {
  SupabaseUsRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<TimelineEntry>> fetchTimeline({
    DateTime? before,
    String? beforeId,
    int limit = 30,
  }) async {
    try {
      final json = await _client.rpc<Object?>(
        'timeline',
        params: {
          'p_before': before?.toUtc().toIso8601String(),
          'p_before_id': beforeId,
          'p_limit': limit,
        },
      );
      return parseTimelinePage(json);
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<MonthInsights> fetchInsights(DateTime month) async {
    try {
      final json = await _client.rpc<Object?>(
        'insights',
        params: {'p_month': _isoMonth(month)},
      );
      return MonthInsights.fromJson((json! as Map).cast<String, Object?>());
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<UsCatalog> fetchCatalog() async {
    try {
      final (packs, games) = await (
        _client.from('content_packs').select('id, title'),
        _client.from('game_types').select('id, title'),
      ).wait;
      return UsCatalog.fromRows(packs: packs, gameTypes: games);
    } on ParallelWaitError<Object?, Object?> catch (e) {
      final errors = e.errors;
      final first = errors is (async.AsyncError?, async.AsyncError?)
          ? (errors.$1 ?? errors.$2)?.error
          : null;
      throw mapError(first ?? e);
    } catch (e) {
      throw mapError(e);
    }
  }
}

String _isoMonth(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-01';

final usRepositoryProvider = Provider<UsRepository>(
  (ref) => SupabaseUsRepository(ref.watch(supabaseClientProvider)),
);
