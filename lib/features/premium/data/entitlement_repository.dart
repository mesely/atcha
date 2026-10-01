import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../domain/entitlement.dart';

abstract interface class EntitlementRepository {
  Future<Entitlement> fetch();
}

class SupabaseEntitlementRepository implements EntitlementRepository {
  SupabaseEntitlementRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<Entitlement> fetch() async {
    try {
      final json = await _client.rpc<Object?>('my_entitlement');
      return Entitlement.fromJson((json! as Map).cast<String, Object?>());
    } catch (e) {
      throw mapError(e);
    }
  }
}

final entitlementRepositoryProvider = Provider<EntitlementRepository>(
  (ref) => SupabaseEntitlementRepository(ref.watch(supabaseClientProvider)),
);

/// The couple's premium state. Re-read when the signed-in user or couple
/// changes; call `ref.invalidate(entitlementProvider)` after a purchase or
/// restore. Locked UI treats loading/errors as "not premium" — the server
/// re-checks every gated action anyway.
final entitlementProvider = FutureProvider<Entitlement>((ref) async {
  final session = ref.watch(sessionProvider).value;
  if (session == null) return Entitlement.free;
  // Depend on couple identity so linking/unlinking refreshes premium state.
  ref.watch(sessionProvider.select((s) => s.value?.couple?.id));
  return ref.watch(entitlementRepositoryProvider).fetch();
});

final isPremiumProvider = Provider<bool>(
  (ref) => ref.watch(entitlementProvider).value?.isPremium ?? false,
);
