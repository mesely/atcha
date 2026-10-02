import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/saved_item.dart';

/// Saved reveals ("Kaydedilenler"): couple-shared, revealed items only.
/// `set_item_saved` refuses anything not revealed or not yours with
/// `not_found`; the list carries both answers because the server re-checks
/// the reveal for every row.
abstract interface class SavedItemsRepository {
  /// Newest first. Continue with [SavedCursor.after] of the previous page.
  Future<List<SavedItem>> list({SavedCursor? cursor, int limit});

  /// Saves (or forgets) a revealed item for both of you. Returns the new
  /// saved state.
  Future<bool> setSaved(String itemId, {required bool saved});
}

class SupabaseSavedItemsRepository implements SavedItemsRepository {
  SupabaseSavedItemsRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<SavedItem>> list({SavedCursor? cursor, int limit = 30}) async {
    try {
      final json = await _client.rpc<Object?>(
        'list_saved_items',
        params: {
          'p_before': cursor?.before.toUtc().toIso8601String(),
          'p_before_id': cursor?.beforeId,
          'p_limit': limit,
        },
      );
      return [
        for (final row in (json as List?) ?? const [])
          if (row is Map) SavedItem.fromJson(row.cast<String, Object?>()),
      ];
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<bool> setSaved(String itemId, {required bool saved}) async {
    try {
      final result = await _client.rpc<Object?>(
        'set_item_saved',
        params: {'p_item': itemId, 'p_saved': saved},
      );
      return result == true;
    } catch (e) {
      throw mapError(e);
    }
  }
}

final savedItemsRepositoryProvider = Provider<SavedItemsRepository>(
  (ref) => SupabaseSavedItemsRepository(ref.watch(supabaseClientProvider)),
);
