import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../session/presentation/session_controller.dart';

/// Your choice about the closeness pack ("Yakınlık") and whether it is
/// mutual. Nothing else about the partner's side is ever shown.
@immutable
class IntimateState {
  const IntimateState({required this.mine, required this.mutual});

  final bool mine;
  final bool mutual;
}

abstract interface class IntimateRepository {
  Future<IntimateState> state();
  Future<IntimateState> set({required bool allow});
}

class SupabaseIntimateRepository implements IntimateRepository {
  SupabaseIntimateRepository(this._ref);

  final Ref _ref;

  @override
  Future<IntimateState> state() async {
    try {
      final json = await _ref
          .read(supabaseClientProvider)
          .rpc<Object?>('intimate_state')
          .timeout(const Duration(seconds: 15));
      final m = (json! as Map).cast<String, Object?>();
      return IntimateState(
        mine: m['mine'] == true,
        mutual: m['mutual'] == true,
      );
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<IntimateState> set({required bool allow}) async {
    try {
      await _ref
          .read(supabaseClientProvider)
          .rpc<Object?>('set_intimate_consent', params: {'p_allow': allow})
          .timeout(const Duration(seconds: 15));
    } catch (e) {
      throw mapError(e);
    }
    return state();
  }
}

final intimateRepositoryProvider = Provider<IntimateRepository>(
  SupabaseIntimateRepository.new,
);

final intimateStateProvider = FutureProvider.autoDispose<IntimateState?>((
  ref,
) async {
  final couple = ref.watch(sessionProvider.select((s) => s.value?.couple));
  if (couple?.isConnected != true) return null;
  return ref.read(intimateRepositoryProvider).state();
}, retry: (_, _) => null);
