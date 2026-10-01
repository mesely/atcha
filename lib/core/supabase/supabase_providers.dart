import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The initialized Supabase client. `main` calls `Supabase.initialize`
/// before the first frame; tests override this provider.
final supabaseClientProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);

/// Calls a Postgres function. The seam infrastructure (analytics, outbox)
/// talks through, so tests fake one function instead of the whole client.
typedef RpcInvoker = Future<void> Function(
  String function,
  Map<String, Object?> params,
);

final rpcInvokerProvider = Provider<RpcInvoker>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return (function, params) => client.rpc<Object?>(function, params: params);
});
