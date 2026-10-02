import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/custom_question.dart';

/// Custom questions ("Kendi sorunu sor", premium). The server decides
/// everything: `premium_required`, `partner_required`, `invalid_request`
/// for a draft that breaks the rules, `rate_limited` after [askPerDay] a
/// day. Answers go through the answer outbox like every other item.
abstract interface class CustomQuestionRepository {
  /// Asks [draft]. [clientId] makes a retried tap return the same question.
  Future<AskResult> ask(AskDraft draft, {required String clientId});

  /// The couple's questions: open ones first, then answered ones.
  Future<List<AskedQuestion>> list({int limit});
}

class SupabaseCustomQuestionRepository implements CustomQuestionRepository {
  SupabaseCustomQuestionRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<AskResult> ask(AskDraft draft, {required String clientId}) async {
    if (!draft.isValid) {
      throw const BackendFailure(BackendCode.invalidRequest);
    }
    try {
      final json = await _client.rpc<Object?>(
        'ask_partner',
        params: draft.toParams(clientId),
      );
      if (json is! Map) throw const UnknownFailure();
      return AskResult.fromJson(json.cast<String, Object?>());
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<List<AskedQuestion>> list({int limit = 20}) async {
    try {
      final json = await _client.rpc<Object?>(
        'list_sessions',
        params: {'p_limit': limit, 'p_kind': 'custom'},
      );
      return [
        for (final row in (json as List?) ?? const [])
          if (row is Map) AskedQuestion.fromJson(row.cast<String, Object?>()),
      ];
    } catch (e) {
      throw mapError(e);
    }
  }
}

final customQuestionRepositoryProvider = Provider<CustomQuestionRepository>(
  (ref) => SupabaseCustomQuestionRepository(ref.watch(supabaseClientProvider)),
);
