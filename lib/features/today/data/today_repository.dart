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

  static String cacheKey(String userId) => 'today.payload.v1.$userId';

  static const _answerColumns =
      'item_id, user_id, value, prediction, updated_at';
  static const _reactionColumns = 'item_id, user_id, kind, note';

  @override
  Future<TodayPayload> fetch({required String userId, String? timezone}) async {
    try {
      final today =
          ((await _client.rpc<Object?>(
                    'get_today',
                    params: {'p_timezone': timezone},
                  ))!
                  as Map)
              .cast<String, Object?>();
      final item = (today['item'] as Map?)?.cast<String, Object?>();
      final itemId = item?['id'] as String?;
      final answered = item?['my_answered'] == true;
      final revealed = item?['revealed'] == true;

      // Rows come back only as far as RLS allows: your own answer always,
      // your partner's and the reactions only after both answered.
      final empty = Future.value(const <Map<String, dynamic>>[]);
      final rows = await Future.wait([
        if (itemId != null && (answered || revealed))
          _client.from('answers').select(_answerColumns).eq('item_id', itemId)
        else
          empty,
        if (itemId != null && revealed)
          _client
              .from('reactions')
              .select(_reactionColumns)
              .eq('item_id', itemId)
        else
          empty,
      ]);
      final [answers, reactions] = rows;

      final document = TodayPayload.document(
        today: today,
        answers: [for (final r in answers) r.cast<String, Object?>()],
        reactions: [for (final r in reactions) r.cast<String, Object?>()],
      );
      await _prefs.setString(cacheKey(userId), jsonEncode(document));
      return TodayPayload.fromJson(document);
    } catch (e) {
      throw mapError(e);
    }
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
