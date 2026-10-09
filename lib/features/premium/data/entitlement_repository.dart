import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/realtime/couple_pulse.dart';
import '../../../core/storage/preferences.dart';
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

/// The couple's Atcha+ state. Re-read when the signed-in user or couple
/// changes, when the couple pulse says access changed (a purchase on either
/// phone, a preview starting), and at the moment the preview ends; call
/// `ref.invalidate(entitlementProvider)` after a purchase or restore.
///
/// Offline, the last server answer is a presentation hint scoped to this
/// user and couple. It may be stale; every gated action is rechecked by the
/// server. A device clock never grants an entitlement.
/// Locked UI treats an unknown state as "not locked" rather than flashing
/// locks it would take back.
final entitlementProvider = FutureProvider<Entitlement>((ref) async {
  final session = ref.watch(sessionProvider).value;
  if (session == null) return Entitlement.free;
  // Depend on couple identity so linking/unlinking refreshes premium state.
  ref
    ..watch(sessionProvider.select((s) => s.value?.couple?.id))
    ..watch(pulseProvider(PulseTopic.access));
  final prefs = ref.read(cachePreferencesProvider);
  final cacheKey = 'entitlement:${session.userId}:${session.couple?.id}';
  Entitlement result;
  try {
    result = await ref.watch(entitlementRepositoryProvider).fetch();
  } on AppFailure catch (e) {
    final cached = prefs?.getString(cacheKey);
    if (cached == null || (e is! OfflineFailure && e is! TimeoutFailure)) {
      rethrow;
    }
    result = Entitlement.fromJson(
      (jsonDecode(cached) as Map).cast<String, Object?>(),
    );
  }
  // Persistence errors are visible; they are never treated as network failures.
  await prefs?.setString(cacheKey, jsonEncode(result.toJson()));
  // The preview ends at a server-given instant: ask again then (the device
  // clock only decides when to ask, never the answer).
  final ends = result.inPreview ? result.previewExpiresAt : null;
  if (ends != null) {
    final wait = ends.difference(DateTime.now()) + const Duration(seconds: 2);
    if (!wait.isNegative && wait < const Duration(days: 4)) {
      final timer = Timer(wait, ref.invalidateSelf);
      ref.onDispose(timer.cancel);
    }
  }
  return result;
});

/// The couple's access, null while unknown.
final accessProvider = Provider<AtchaAccess?>(
  (ref) => ref.watch(entitlementProvider).value?.access,
);

/// Keşfet's discovery is locked (the free plan). False while unknown.
final exploreLockedProvider = Provider<bool>(
  (ref) => ref.watch(accessProvider) == AtchaAccess.free,
);

final isPremiumProvider = Provider<bool>(
  (ref) => ref.watch(entitlementProvider).value?.isPremium ?? false,
);
