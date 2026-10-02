import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/pack_catalog.dart';

/// Theme discovery (`pack_catalog`). A separate seam from [PlayRepository]
/// so screens that only browse themes need only this one.
abstract interface class PackCatalogRepository {
  Future<PackCatalog> fetch();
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
}

final packCatalogRepositoryProvider = Provider<PackCatalogRepository>(
  (ref) => SupabasePackCatalogRepository(ref.watch(supabaseClientProvider)),
);
