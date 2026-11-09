import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';

/// Tonight's thing to do together: "Yaptık" (or taking it back) and
/// "Başka bir fikir" (`together_mark`, `together_swap`, 1.2).
abstract interface class TogetherRepository {
  Future<void> mark({required bool done});
  Future<void> swap();
}

class SupabaseTogetherRepository implements TogetherRepository {
  SupabaseTogetherRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<void> mark({required bool done}) async {
    try {
      await _client.rpc<Object?>('together_mark', params: {'p_done': done});
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<void> swap() async {
    try {
      await _client.rpc<Object?>('together_swap');
    } catch (e) {
      throw mapError(e);
    }
  }
}

final togetherRepositoryProvider = Provider<TogetherRepository>(
  (ref) => SupabaseTogetherRepository(ref.watch(supabaseClientProvider)),
);
