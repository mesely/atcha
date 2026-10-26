import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/discussion.dart';

/// The couple's conversation history and the thread on each activity.
///
/// Security is the server's: an activity opens to a member only once they
/// have answered every item of it (`can_discuss`); everything else is
/// `not_found`. Messages and reactions are written through RPCs only.
abstract interface class DiscussionRepository {
  /// Activities you have answered completely, newest first. Continue with
  /// the last row's [DiscussionCursor].
  Future<List<DiscussionSummary>> history({
    DiscussionFilter filter = DiscussionFilter.all,
    DiscussionCursor? cursor,
    int limit = 30,
  });

  /// One activity's result, reactions and messages.
  Future<DiscussionDetail> get(String activityId);

  /// Marks the thread as read up to now (the history row's unread dot).
  Future<void> markRead(String activityId);

  /// Sends a message; idempotent by [clientId] (a retry returns the stored
  /// message). [replyTo] quotes an earlier message of the same thread.
  Future<DiscussionMessage> send(
    String activityId,
    String body, {
    required String clientId,
    String? replyTo,
  });

  /// Changes the text of your own message (the server refuses anyone
  /// else's).
  Future<DiscussionMessage> edit(String messageId, String body);

  /// Deletes your own message for both of you.
  Future<void> delete(String messageId);

  Future<List<DiscussionMessage>> messagePage(
    String activityId, {
    DateTime? before,
    String? beforeId,
  });

  /// Turns one of your emoji on an activity on or off. Returns the
  /// activity's reactions after the change.
  Future<List<ReactionSummary>> toggleReaction(
    String activityId,
    String emoji, {
    required bool on,
  });

  /// Turns one of your emoji on one message on or off. Returns the
  /// message's reactions after the change.
  Future<List<ReactionSummary>> toggleMessageReaction(
    String messageId,
    String emoji, {
    required bool on,
  });
}

class SupabaseDiscussionRepository implements DiscussionRepository {
  @override
  Future<void> markRead(String activityId) async {
    try {
      await _client.rpc<Object?>(
        'mark_discussion_read',
        params: {'p_activity': activityId},
      );
    } catch (e) {
      throw mapError(e);
    }
  }

  SupabaseDiscussionRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<DiscussionSummary>> history({
    DiscussionFilter filter = DiscussionFilter.all,
    DiscussionCursor? cursor,
    int limit = 30,
  }) async {
    try {
      final json = await _client.rpc<Object?>(
        'discussion_history',
        params: {
          'p_filter': filter.wire,
          'p_before': cursor?.at.toUtc().toIso8601String(),
          'p_before_id': cursor?.id,
          'p_limit': limit,
        },
      );
      return [
        for (final row in (json as List?) ?? const [])
          if (row is Map)
            DiscussionSummary.fromJson(row.cast<String, Object?>()),
      ];
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<DiscussionDetail> get(String activityId) async {
    try {
      final json = await _client.rpc<Object?>(
        activityId.startsWith('memory:')
            ? 'get_memory_discussion'
            : 'get_discussion',
        params: {
          activityId.startsWith('memory:') ? 'p_memory' : 'p_activity':
              activityId.replaceFirst('memory:', ''),
        },
      );
      return DiscussionDetail.fromJson((json! as Map).cast<String, Object?>());
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<DiscussionMessage> send(
    String activityId,
    String body, {
    required String clientId,
    String? replyTo,
  }) async {
    try {
      final memory = activityId.startsWith('memory:');
      final id = activityId.replaceFirst('memory:', '');
      // Replies go through the rich RPC (1.0.3); plain messages keep the
      // original one.
      if (replyTo != null) {
        final json = await _client.rpc<Object?>(
          'send_rich_message',
          params: {
            'p_activity': memory ? null : id,
            'p_memory': memory ? id : null,
            'p_body': body,
            'p_client_id': clientId,
            'p_reply_to': replyTo,
          },
        );
        return DiscussionMessage.fromJson(
          (json! as Map).cast<String, Object?>(),
        );
      }
      final json = await _client.rpc<Object?>(
        activityId.startsWith('memory:')
            ? 'send_memory_message'
            : 'send_message',
        params: {
          activityId.startsWith('memory:') ? 'p_memory' : 'p_activity':
              activityId.replaceFirst('memory:', ''),
          'p_body': body,
          'p_client_id': clientId,
        },
      );
      return DiscussionMessage.fromJson((json! as Map).cast<String, Object?>());
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<DiscussionMessage> edit(String messageId, String body) async {
    try {
      final json = await _client.rpc<Object?>(
        'edit_message',
        params: {'p_message': messageId, 'p_body': body},
      );
      return DiscussionMessage.fromJson((json! as Map).cast<String, Object?>());
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<void> delete(String messageId) async {
    try {
      await _client.rpc<Object?>(
        'delete_message',
        params: {'p_message': messageId},
      );
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<List<DiscussionMessage>> messagePage(
    String activityId, {
    DateTime? before,
    String? beforeId,
  }) async {
    final memory = activityId.startsWith('memory:');
    final rows = await _client.rpc<Object?>(
      'discussion_message_page',
      params: {
        memory ? 'p_memory' : 'p_activity': activityId.replaceFirst(
          'memory:',
          '',
        ),
        'p_before': before?.toUtc().toIso8601String(),
        'p_before_id': beforeId,
        'p_limit': 40,
      },
    );
    return [
      for (final row in rows as List)
        DiscussionMessage.fromJson((row as Map).cast()),
    ];
  }

  @override
  Future<List<ReactionSummary>> toggleReaction(
    String activityId,
    String emoji, {
    required bool on,
  }) async {
    try {
      final json = await _client.rpc<Object?>(
        activityId.startsWith('memory:')
            ? 'toggle_memory_reaction'
            : 'toggle_reaction',
        params: {
          activityId.startsWith('memory:') ? 'p_memory' : 'p_activity':
              activityId.replaceFirst('memory:', ''),
          'p_emoji': emoji,
          'p_on': on,
        },
      );
      return ReactionSummary.listFromJson(json);
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<List<ReactionSummary>> toggleMessageReaction(
    String messageId,
    String emoji, {
    required bool on,
  }) async {
    try {
      final json = await _client.rpc<Object?>(
        'toggle_message_reaction',
        params: {'p_message': messageId, 'p_emoji': emoji, 'p_on': on},
      );
      return ReactionSummary.listFromJson(json);
    } catch (e) {
      throw mapError(e);
    }
  }
}

final discussionRepositoryProvider = Provider<DiscussionRepository>(
  (ref) => SupabaseDiscussionRepository(ref.watch(supabaseClientProvider)),
);
