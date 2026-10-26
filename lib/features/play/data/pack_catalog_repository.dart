import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/pack_catalog.dart';

/// Theme discovery (`pack_catalog`). A separate seam from [PlayRepository]
/// so screens that only browse themes need only this one.
abstract interface class PackCatalogRepository {
  Future<PackCatalog> fetch();

  /// Questions of each topic the couple answered together (`topic_bonds`):
  /// pack id to count. Empty when the server does not know the function yet.
  Future<Map<String, int>> bonds();
}

class SupabasePackCatalogRepository implements PackCatalogRepository {
  SupabasePackCatalogRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<PackCatalog> fetch() async {
    try {
      final json = await _client.rpc<Object?>('pack_catalog');
      if (json is! Map) throw const UnknownFailure();
      return PackCatalog.fromJson(json.cast<String, Object?>());
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<Map<String, int>> bonds() async {
    try {
      final json = await _client.rpc<Object?>('topic_bonds');
      return {
        for (final row in (json as List?) ?? const [])
          if (row is Map && row['pack_id'] is String)
            row['pack_id']! as String: (row['together'] as num?)?.toInt() ?? 0,
      };
    } on Object {
      // An older server, or no connection: stages simply start from zero.
      return const {};
    }
  }
}

final packCatalogRepositoryProvider = Provider<PackCatalogRepository>(
  (ref) => SupabasePackCatalogRepository(ref.watch(supabaseClientProvider)),
);
