import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/invite.dart';

/// Partner linking. Every call is an RPC: the server decides who may join
/// whom (`create_invite`, `preview_invite`, `accept_invite` in the core
/// migration). Failures arrive as [AppFailure]s.
abstract interface class CoupleRepository {
  /// Issues a fresh code for the caller's couple. Any earlier pending code
  /// is superseded.
  Future<InviteCode> createInvite();

  Future<void> cancelInvite();

  /// Whose invite [code] is, without joining.
  Future<InvitePreview> previewInvite(String code);

  Future<JoinResult> acceptInvite(String code);
}

class SupabaseCoupleRepository implements CoupleRepository {
  SupabaseCoupleRepository(this._client);

  final SupabaseClient _client;

  Future<Map<String, Object?>> _row(
    String function, [
    Map<String, Object?>? params,
  ]) async {
    try {
      final json = await _client.rpc<Object?>(function, params: params);
      return firstRow(json);
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<InviteCode> createInvite() async {
    final row = await _row('create_invite');
    return InviteCode(
      code: row['code']! as String,
      expiresAt: DateTime.parse(row['expires_at']! as String).toLocal(),
    );
  }

  @override
  Future<void> cancelInvite() async {
    try {
      await _client.rpc<Object?>('cancel_invite');
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<InvitePreview> previewInvite(String code) async {
    final row = await _row('preview_invite', {'p_code': code});
    final expires = row['expires_at'];
    return InvitePreview(
      inviterName: (row['inviter_name'] as String?) ?? '',
      expiresAt: expires is String ? DateTime.tryParse(expires) : null,
    );
  }

  @override
  Future<JoinResult> acceptInvite(String code) async {
    final row = await _row('accept_invite', {'p_code': code});
    return JoinResult(
      coupleId: row['couple_id']! as String,
      restored: row['restored'] == true,
    );
  }
}

/// The first row of an RPC result: set-returning functions answer with a
/// list, `jsonb` ones with whatever they built. Anything else is a contract
/// break, reported as an unknown failure.
Map<String, Object?> firstRow(Object? json) {
  final row = switch (json) {
    [final Map<Object?, Object?> first, ...] => first,
    final Map<Object?, Object?> map => map,
    _ => null,
  };
  if (row == null) throw const UnknownFailure();
  return row.cast<String, Object?>();
}

final coupleRepositoryProvider = Provider<CoupleRepository>(
  (ref) => SupabaseCoupleRepository(ref.watch(supabaseClientProvider)),
);
