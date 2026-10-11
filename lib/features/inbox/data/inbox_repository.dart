import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/inbox_entry.dart';

/// The in-app notification inbox (migration 20261010002000).
abstract interface class InboxRepository {
  /// Newest first; pass the last entry to read the next page.
  Future<List<InboxEntry>> list({InboxEntry? after, int limit = 30});

  /// Rows newer than the last visit (capped at 99 by the server).
  Future<int> unreadCount();

  /// The inbox was opened: everything so far is seen.
  Future<void> markSeen();

  /// A destination was visited; the server keeps unfinished answer tasks.
  Future<void> complete(InboxEntry entry);
}

class SupabaseInboxRepository implements InboxRepository {
  SupabaseInboxRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<void> complete(InboxEntry entry) async {
    try {
      await _client.rpc<Object?>(
        'complete_inbox_entry',
        params: {
          'p_id': entry.id,
          'p_event_at': entry.createdAt.toUtc().toIso8601String(),
        },
      );
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<List<InboxEntry>> list({InboxEntry? after, int limit = 30}) async {
    try {
      final json = await _client.rpc<Object?>(
        'my_inbox',
        params: {
          'p_before': after?.createdAt.toUtc().toIso8601String(),
          'p_before_id': after?.id,
          'p_limit': limit,
        },
      );
      return [
        for (final row
            in (json as List? ?? const []).cast<Map<String, Object?>>())
          InboxEntry.fromJson(row),
      ];
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<int> unreadCount() async {
    try {
      final n = await _client.rpc<Object?>('inbox_unread_count');
      return (n as num?)?.toInt() ?? 0;
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<void> markSeen() async {
    try {
      await _client.rpc<Object?>('mark_inbox_seen');
    } catch (e) {
      throw mapError(e);
    }
  }
}

final inboxRepositoryProvider = Provider<InboxRepository>(
  (ref) => SupabaseInboxRepository(ref.watch(supabaseClientProvider)),
);
