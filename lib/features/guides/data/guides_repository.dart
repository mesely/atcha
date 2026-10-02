import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../question/data/answer_repository.dart' show isItemId;
import '../domain/guide.dart';

/// Guides ("Rehberler"): the catalog, one guide's steps, starting a guide
/// and reading a started one. Answers to answer steps go through the
/// answer outbox like every other answer; reveal, reactions and saving are
/// the item-level RPCs they already are.
///
/// Gates live on the server: premium guides answer `premium_required`,
/// flirty ones `tone_not_enabled` until both partners opted in, and
/// starting one needs a linked partner (`partner_required`).
abstract interface class GuidesRepository {
  Future<GuideCatalog> fetchCatalog();

  /// One guide with its steps (`get_guide`).
  Future<Guide> fetchGuide(String guideId);

  /// Starts [guideId] and returns the activity id. [clientId] makes a
  /// retried tap return the same session.
  Future<String> startGuide({
    required String guideId,
    required String clientId,
  });

  /// A started guide (`get_session`).
  Future<GuideSession> fetchSession(String activityId);

  /// The couple's guide sessions: in progress first, then finished ones.
  Future<List<GuideSessionSummary>> listSessions({int limit});
}

class SupabaseGuidesRepository implements GuidesRepository {
  SupabaseGuidesRepository(this._client);

  final SupabaseClient _client;

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<GuideCatalog> fetchCatalog() => _guard(() async {
    final json = await _client.rpc<Object?>('guide_catalog');
    if (json is! Map) throw const UnknownFailure();
    return GuideCatalog.fromJson(json.cast<String, Object?>());
  });

  @override
  Future<Guide> fetchGuide(String guideId) => _guard(() async {
    final json = await _client.rpc<Object?>(
      'get_guide',
      params: {'p_guide': guideId},
    );
    if (json is! Map) throw const BackendFailure(BackendCode.notFound);
    return Guide.fromJson(json.cast<String, Object?>());
  });

  @override
  Future<String> startGuide({
    required String guideId,
    required String clientId,
  }) => _guard(() async {
    final id = await _client.rpc<Object?>(
      'start_guide',
      params: {'p_guide': guideId, 'p_client_id': clientId},
    );
    if (id is! String) throw const UnknownFailure();
    return id;
  });

  @override
  Future<GuideSession> fetchSession(String activityId) => _guard(() async {
    // `/guides/session/<id>` can come from links and notifications.
    if (!isItemId(activityId)) {
      throw const BackendFailure(BackendCode.notFound);
    }
    final json = await _client.rpc<Object?>(
      'get_session',
      params: {'p_activity': activityId},
    );
    if (json is! Map || json['kind'] != 'guide') {
      throw const BackendFailure(BackendCode.notFound);
    }
    return GuideSession.fromJson(json.cast<String, Object?>());
  });

  @override
  Future<List<GuideSessionSummary>> listSessions({int limit = 20}) =>
      _guard(() async {
        final json = await _client.rpc<Object?>(
          'list_sessions',
          params: {'p_limit': limit, 'p_kind': 'guide'},
        );
        return [
          for (final row in (json as List?) ?? const [])
            GuideSessionSummary.fromJson((row as Map).cast<String, Object?>()),
        ];
      });
}

final guidesRepositoryProvider = Provider<GuidesRepository>(
  (ref) => SupabaseGuidesRepository(ref.watch(supabaseClientProvider)),
);
