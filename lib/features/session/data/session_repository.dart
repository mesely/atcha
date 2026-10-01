import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/storage/preferences.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/session_snapshot.dart';

/// Reads and changes the signed-in user's account/couple state.
abstract interface class SessionRepository {
  /// The current user's id, or null when signed out.
  String? get currentUserId;

  /// Emits whenever the auth session changes (sign in/out, user switch).
  Stream<String?> watchUserId();

  Future<SessionSnapshot> fetch();

  /// Last snapshot seen for [userId], for instant/offline startup.
  SessionSnapshot? cached(String userId);

  Future<void> completeOnboarding({
    required String displayName,
    DateTime? relationshipStart,
    bool? longDistance,
    String? timezone,
  });

  Future<void> signOut();
}

class SupabaseSessionRepository implements SessionRepository {
  SupabaseSessionRepository(this._client, this._prefs);

  final SupabaseClient _client;
  final SharedPreferences _prefs;

  static const _cacheKey = 'session.snapshot.v1';

  @override
  String? get currentUserId => _client.auth.currentUser?.id;

  @override
  Stream<String?> watchUserId() =>
      _client.auth.onAuthStateChange.map((s) => s.session?.user.id).distinct();

  @override
  Future<SessionSnapshot> fetch() async {
    try {
      final json = await _client.rpc<Object?>('get_session_state');
      final snapshot = SessionSnapshot.fromJson(
        (json! as Map).cast<String, Object?>(),
      );
      await _prefs.setString(_cacheKey, jsonEncode(snapshot.toJson()));
      return snapshot;
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  SessionSnapshot? cached(String userId) {
    final raw = _prefs.getString(_cacheKey);
    if (raw == null) return null;
    try {
      final snapshot = SessionSnapshot.fromJson(
        (jsonDecode(raw) as Map).cast<String, Object?>(),
      );
      return snapshot.userId == userId ? snapshot : null;
    } on Object {
      return null;
    }
  }

  @override
  Future<void> completeOnboarding({
    required String displayName,
    DateTime? relationshipStart,
    bool? longDistance,
    String? timezone,
  }) async {
    try {
      await _client.rpc<Object?>(
        'complete_onboarding',
        params: {
          'p_display_name': displayName,
          'p_relationship_start': relationshipStart == null
              ? null
              : _isoDate(relationshipStart),
          'p_long_distance': longDistance,
          'p_timezone': timezone,
        },
      );
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<void> signOut() async {
    await _prefs.remove(_cacheKey);
    await _client.auth.signOut();
  }
}

String _isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

final sessionRepositoryProvider = Provider<SessionRepository>(
  (ref) => SupabaseSessionRepository(
    ref.watch(supabaseClientProvider),
    ref.watch(sharedPreferencesProvider),
  ),
);
