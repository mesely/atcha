import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/insights_overview.dart';

/// Insights v2 (`insights_overview`): one request, computed on the server
/// from revealed items of the current couple only.
abstract interface class InsightsRepository {
  Future<InsightsOverview> fetchOverview();
}

class SupabaseInsightsRepository implements InsightsRepository {
  SupabaseInsightsRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<InsightsOverview> fetchOverview() async {
    try {
      final json = await _client.rpc<Object?>('insights_overview');
      if (json is! Map) throw const UnknownFailure();
      return InsightsOverview.fromJson(json.cast<String, Object?>());
    } catch (e) {
      throw mapError(e);
    }
  }
}

final insightsRepositoryProvider = Provider<InsightsRepository>(
  (ref) => SupabaseInsightsRepository(ref.watch(supabaseClientProvider)),
);
