import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/activity_item.dart';

/// Reads one item. Answer submission does not live here: it goes through
/// the persistent outbox (see `answer_outbox.dart`); reactions and talk
/// are the activity's discussion (`DiscussionRepository`).
///
/// Nothing in this class decides what the user may see. Partner answers are
/// plain selects; RLS returns them only after both answered.
abstract interface class AnswerRepository {
  /// The item with its current status (`activity_items` + `item_status`).
  Future<ActivityItem> fetchItem(String itemId);

  Future<ItemStatus> fetchStatus(String itemId);

  /// Your own row always; your partner's only once the item is revealed.
  Future<List<AnswerRecord>> fetchAnswers(String itemId);

  Future<void> markOpened(String itemId);

  /// Unrevealed daily questions from the last 30 days, newest first.
  Future<List<ActivityItem>> openItems();
}

class SupabaseAnswerRepository implements AnswerRepository {
  SupabaseAnswerRepository(this._client);

  final SupabaseClient _client;

  static const _itemColumns =
      'id, activity_id, position, format, mode, allow_prediction, prompt, '
      'options, scale_labels, tone, pack_id, question_id, activities(day)';
  static const _answerColumns = 'item_id, user_id, value, note, updated_at';

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<ActivityItem> fetchItem(String itemId) => _guard(() async {
    // `/answer/<id>` comes from links and notifications; an id that is not
    // a UUID can't name an item, and Postgres would answer it with a type
    // error that reads as "something went wrong, retry".
    if (!isItemId(itemId)) throw const BackendFailure(BackendCode.notFound);
    final [row, status] = await Future.wait<Object?>([
      _client
          .from('activity_items')
          .select(_itemColumns)
          .eq('id', itemId)
          .maybeSingle(),
      _client.rpc<Object?>('item_status', params: {'p_item': itemId}),
    ]);
    if (row is! Map || status is! Map) {
      throw const BackendFailure(BackendCode.notFound);
    }
    final activity = row['activities'];
    return ActivityItem.fromJson({
      ...row.cast<String, Object?>(),
      if (activity is Map) 'day': activity['day'],
      ...status.cast<String, Object?>(),
      'id': row['id'],
    });
  });

  @override
  Future<ItemStatus> fetchStatus(String itemId) => _guard(() async {
    if (!isItemId(itemId)) throw const BackendFailure(BackendCode.notFound);
    final status = await _client.rpc<Object?>(
      'item_status',
      params: {'p_item': itemId},
    );
    if (status is! Map) throw const BackendFailure(BackendCode.notFound);
    return ItemStatus.fromJson(status.cast<String, Object?>());
  });

  @override
  Future<List<AnswerRecord>> fetchAnswers(String itemId) => _guard(() async {
    final rows = await _client
        .from('answers')
        .select(_answerColumns)
        .eq('item_id', itemId);
    return [for (final r in rows) AnswerRecord.fromJson(r.cast())];
  });

  @override
  Future<void> markOpened(String itemId) => _guard(
    () => _client.rpc<Object?>('mark_opened', params: {'p_item': itemId}),
  );

  @override
  Future<List<ActivityItem>> openItems() => _guard(() async {
    final json = await _client.rpc<Object?>('open_items');
    return [
      for (final e in (json as List?) ?? const [])
        ActivityItem.fromJson((e as Map).cast()),
    ];
  });
}

final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  caseSensitive: false,
);

/// Whether [id] can be an item id (items are keyed by UUID).
bool isItemId(String id) => _uuid.hasMatch(id);

final answerRepositoryProvider = Provider<AnswerRepository>(
  (ref) => SupabaseAnswerRepository(ref.watch(supabaseClientProvider)),
);
