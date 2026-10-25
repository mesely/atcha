import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../memories/data/memory_repository.dart' show coupleMediaBucket;
import '../domain/notification_prefs.dart';

/// Account, couple and privacy controls. Every write is either a direct
/// RLS-guarded column write the server whitelists (profile name, couple
/// start date / long distance, own notification prefs) or an RPC that
/// decides on the server (flirty consent, leaving, export, deletion).
abstract interface class SettingsRepository {
  Future<NotificationPrefs> fetchNotificationPrefs();

  Future<void> saveNotificationPrefs(NotificationPrefs prefs);

  /// Sets your own flirty opt-in for the current couple. Returns whether
  /// it is now mutual: the only thing about your partner you may learn.
  Future<bool> setFlirtyConsent({required bool allow});

  Future<void> updateDisplayName(String name);

  Future<void> updateCouple(
    String coupleId, {
    DateTime? relationshipStart,
    bool clearRelationshipStart = false,
    bool? longDistance,
  });

  /// Ends the couple for both partners (`leave_couple`).
  Future<void> leaveCouple();

  /// Everything you can see, as pretty-printed JSON. Photo paths become
  /// links valid for 7 days, so the file is useful outside the app.
  Future<String> exportData();

  /// Deletes your account and the shared space (`delete_my_account`).
  Future<void> deleteAccount();
}

class SupabaseSettingsRepository implements SettingsRepository {
  SupabaseSettingsRepository(this._client);

  final SupabaseClient _client;

  /// How long the photo links in an export stay valid.
  static const exportLinkLifetime = Duration(days: 7);

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } catch (e) {
      throw mapError(e);
    }
  }

  String get _uid {
    final id = _client.auth.currentUser?.id;
    if (id == null) {
      throw const AuthFailure(AuthFailureKind.sessionExpired);
    }
    return id;
  }

  @override
  Future<NotificationPrefs> fetchNotificationPrefs() => _guard(() async {
    final row = await _client
        .from('notification_prefs')
        .select(
          'enabled, date_plans, reminder_hour, reminder_auto, daily_question, partner_activity, milestones, gentle_reminder, messages, memories, reactions',
        )
        .maybeSingle();
    return row == null
        ? const NotificationPrefs()
        : NotificationPrefs.fromJson(row);
  });

  @override
  Future<void> saveNotificationPrefs(NotificationPrefs prefs) => _guard(
    () => _client.from('notification_prefs').upsert({
      'user_id': _uid,
      ...prefs.toRow(),
    }),
  );

  @override
  Future<bool> setFlirtyConsent({required bool allow}) => _guard(() async {
    final mutual = await _client.rpc<Object?>(
      'set_flirty_consent',
      params: {'p_allow': allow},
    );
    return mutual == true;
  });

  @override
  Future<void> updateDisplayName(String name) => _guard(
    () => _client
        .from('profiles')
        .update({'display_name': name.trim()})
        .eq('id', _uid),
  );

  @override
  Future<void> updateCouple(
    String coupleId, {
    DateTime? relationshipStart,
    bool clearRelationshipStart = false,
    bool? longDistance,
  }) => _guard(() async {
    final changes = <String, Object?>{
      if (relationshipStart != null)
        'relationship_start': _isoDate(relationshipStart),
      if (clearRelationshipStart) 'relationship_start': null,
      'long_distance': ?longDistance,
    };
    if (changes.isEmpty) return;
    final rows = await _client
        .from('couples')
        .update(changes)
        .eq('id', coupleId)
        .select('id');
    if (rows.isEmpty) throw const BackendFailure(BackendCode.notFound);
  });

  @override
  Future<void> leaveCouple() =>
      _guard(() => _client.rpc<Object?>('leave_couple'));

  @override
  Future<String> exportData() => _guard(() async {
    final data = await _client.rpc<Object?>('export_my_data');
    if (data is! Map) throw const UnknownFailure();
    final export = data.cast<String, Object?>();
    final memories = (export['memories'] as List?) ?? const [];
    final paths = [
      for (final m in memories)
        for (final p in ((m as Map)['photos'] as List?) ?? const [])
          if (p is String) p,
    ];
    if (paths.isNotEmpty) {
      final signed = await _client.storage
          .from(coupleMediaBucket)
          .createSignedUrlsResult(paths, exportLinkLifetime.inSeconds);
      final urls = {
        for (final s in signed)
          if (s is SignedUrlSuccess) s.path: s.signedUrl,
      };
      export['memories'] = [
        for (final m in memories)
          {
            ...(m as Map).cast<String, Object?>(),
            'photos': [
              for (final p in (m['photos'] as List?) ?? const []) urls[p] ?? p,
            ],
          },
      ];
    }
    return const JsonEncoder.withIndent('  ').convert(export);
  });

  @override
  Future<void> deleteAccount() =>
      _guard(() => _client.rpc<Object?>('delete_my_account'));
}

String _isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SupabaseSettingsRepository(ref.watch(supabaseClientProvider)),
);
