import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../premium/data/entitlement_repository.dart';
import '../../session/presentation/session_controller.dart';
import '../domain/today_menu.dart';
import 'today_repository.dart';

/// Reads Today's menu. The server picks (and keeps) the day's lineup, so
/// this is a plain read: no choice is ever made on the device.
abstract interface class TodayMenuRepository {
  Future<TodayMenu> fetch({String? timezone});
}

class SupabaseTodayMenuRepository implements TodayMenuRepository {
  SupabaseTodayMenuRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<TodayMenu> fetch({String? timezone}) async {
    try {
      final json = await _client.rpc<Object?>(
        'get_today_menu',
        params: {'p_timezone': timezone},
      );
      return TodayMenu.fromJson((json! as Map).cast<String, Object?>());
    } catch (e) {
      throw mapError(e);
    }
  }
}

final todayMenuRepositoryProvider = Provider<TodayMenuRepository>(
  (ref) => SupabaseTodayMenuRepository(ref.watch(supabaseClientProvider)),
);

/// Today's menu for the current couple; re-read when the couple, its
/// Premium or its consent changes, and invalidated with Today's refresh.
final todayMenuProvider = FutureProvider.autoDispose<TodayMenu>((ref) async {
  ref.watch(sessionProvider.select((s) => s.value?.couple?.id));
  ref.watch(sessionProvider.select((s) => s.value?.couple?.status));
  ref.watch(sessionProvider.select((s) => s.value?.couple?.flirtyEnabled));
  ref.watch(isPremiumProvider);
  final timezone = await ref.watch(deviceTimezoneProvider.future);
  return ref.watch(todayMenuRepositoryProvider).fetch(timezone: timezone);
});
