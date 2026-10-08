import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../question/data/answer_repository.dart';
import '../../question/domain/activity_item.dart';
import '../domain/game_session.dart';
import '../domain/play_catalog.dart';

/// Reads the Play catalog and runs game rounds. Answers inside a round go
/// through the answer outbox like every other answer; this repository only
/// starts rounds and reads them.
///
/// Gates (premium packs, the free daily limit, flirty consent, a partner
/// being linked) are enforced by `start_game` on the server; the app only
/// mirrors them so a locked row reads as locked.
abstract interface class PlayRepository {
  Future<PlayCatalog> fetchCatalog();
  Future<void> skipItems(String activityId, List<String> itemIds);

  /// Rounds of the current couple: in progress first, then recent ones.
  Future<List<SessionSummary>> listSessions({int limit});

  /// Starts a round and returns its activity id. [clientId] makes a retried
  /// tap return the same round instead of starting a second one.
  Future<String> startGame({
    required String gameTypeId,
    String? packId,
    required String clientId,
  });

  Future<GameSession> fetchSession(String activityId);

  /// Rows of `answers` for [itemIds]: always your own, your partner's only
  /// for revealed items (RLS).
  Future<List<AnswerRecord>> fetchAnswers(List<String> itemIds);
}

class SupabasePlayRepository implements PlayRepository {
  SupabasePlayRepository(this._client);

  final SupabaseClient _client;

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<void> skipItems(String activityId, List<String> itemIds) => _guard(
    () => _client.rpc(
      'skip_round_items',
      params: {'p_activity': activityId, 'p_items': itemIds},
    ),
  );

  @override
  Future<PlayCatalog> fetchCatalog() => _guard(() async {
    final json = await _client.rpc<Object?>('play_catalog');
    return PlayCatalog.fromJson((json! as Map).cast<String, Object?>());
  });

  @override
  Future<List<SessionSummary>> listSessions({int limit = 20}) =>
      _guard(() async {
        final json = await _client.rpc<Object?>(
          'list_sessions',
          params: {'p_limit': limit},
        );
        return [
          for (final row in (json as List?) ?? const [])
            SessionSummary.fromJson((row as Map).cast<String, Object?>()),
        ];
      });

  @override
  Future<String> startGame({
    required String gameTypeId,
    String? packId,
    required String clientId,
  }) => _guard(() async {
    final id = await _client.rpc<Object?>(
      'start_game',
      params: {
        'p_game_type': gameTypeId,
        'p_pack': packId,
        'p_client_id': clientId,
      },
    );
    if (id is! String) throw const UnknownFailure();
    return id;
  });

  @override
  Future<GameSession> fetchSession(String activityId) => _guard(() async {
    // `/play/session/<id>` comes from links and notifications too.
    if (!isItemId(activityId)) {
      throw const BackendFailure(BackendCode.notFound);
    }
    final json = await _client.rpc<Object?>(
      'get_session',
      params: {'p_activity': activityId},
    );
    if (json is! Map) throw const BackendFailure(BackendCode.notFound);
    return GameSession.fromJson(json.cast<String, Object?>());
  });

  @override
  Future<List<AnswerRecord>> fetchAnswers(List<String> itemIds) =>
      _guard(() async {
        if (itemIds.isEmpty) return const [];
        final rows = await _client
            .from('answers')
            .select('item_id, user_id, value, prediction, updated_at')
            .inFilter('item_id', itemIds);
        return [for (final r in rows) AnswerRecord.fromJson(r.cast())];
      });
}

final playRepositoryProvider = Provider<PlayRepository>(
  (ref) => SupabasePlayRepository(ref.watch(supabaseClientProvider)),
);
