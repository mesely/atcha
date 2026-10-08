import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/storage/preferences.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/today_payload.dart';

/// Reads Today in one pass and keeps the last good copy per user, so the
/// screen opens instantly and still works offline.
abstract interface class TodayRepository {
  /// Fetches today's item for the couple. [timezone] is the device's IANA
  /// zone; the server uses it to create a solo space on first contact.
  Future<TodayPayload> fetch({required String userId, String? timezone});

  /// The last payload fetched for [userId], if any.
  TodayPayload? cached(String userId);
}

class SupabaseTodayRepository implements TodayRepository {
  SupabaseTodayRepository(this._client, this._prefs);

  final SupabaseClient _client;
  final SharedPreferences _prefs;

  static String cacheKey(String userId) => 'today.payload.v2.$userId';

  static const _answerColumns = 'item_id, user_id, value, updated_at';

  @override
  Future<TodayPayload> fetch({required String userId, String? timezone}) async {
    try {
      Map<String, Object?> today;
      try {
        today =
            ((await _client.rpc<Object?>(
                      'get_today_all',
                      params: {'p_timezone': timezone},
                    ))!
                    as Map)
                .cast<String, Object?>();
      } on PostgrestException catch (e) {
        // A server without 20261008000100_simplify (PGRST202: no such
        // function): the question alone, read the older way.
        if (e.code != 'PGRST202') rethrow;
        today = await _legacyToday(timezone);
      }
      final answers = [
        for (final r in (today.remove('answers') as List?) ?? const [])
          (r as Map).cast<String, Object?>(),
      ];
      final document = TodayPayload.document(today: today, answers: answers);
      await _prefs.setString(cacheKey(userId), jsonEncode(document));
      return TodayPayload.fromJson(document);
    } catch (e) {
      throw mapError(e);
    }
  }

  /// `get_today` plus the answer rows, for a backend that predates
  /// `get_today_all`.
  Future<Map<String, Object?>> _legacyToday(String? timezone) async {
    final today =
        ((await _client.rpc<Object?>(
                  'get_today',
                  params: {'p_timezone': timezone},
                ))!
                as Map)
            .cast<String, Object?>();
    final item = (today['item'] as Map?)?.cast<String, Object?>();
    final itemId = item?['id'] as String?;
    if (itemId != null &&
        (item?['my_answered'] == true || item?['revealed'] == true)) {
      today['answers'] = await _client
          .from('answers')
          .select(_answerColumns)
          .eq('item_id', itemId);
    }
    return today;
  }

  @override
  TodayPayload? cached(String userId) {
    final raw = _prefs.getString(cacheKey(userId));
    if (raw == null) return null;
    try {
      return TodayPayload.fromJson((jsonDecode(raw) as Map).cast());
    } on Object {
      // A corrupt cache must never block Today; the network copy replaces it.
      return null;
    }
  }
}

final todayRepositoryProvider = Provider<TodayRepository>(
  (ref) => SupabaseTodayRepository(
    ref.watch(supabaseClientProvider),
    ref.watch(sharedPreferencesProvider),
  ),
);

/// The device's IANA timezone (e.g. `Europe/Istanbul`), or null when the
/// platform can't say; the server then keeps the couple's own zone.
final deviceTimezoneProvider = FutureProvider<String?>((ref) async {
  try {
    final info = await FlutterTimezone.getLocalTimezone();
    return info.identifier;
  } on Object {
    return null;
  }
}, retry: (_, _) => null);
