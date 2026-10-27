import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/together.dart';

/// The 1.0.9 couple actions: tonight's topics, the note on an
/// answer and Konuş's pins. Every write goes through an RPC that checks the
/// couple on the server; nothing here decides what the partner may see.
abstract interface class TogetherRepository {
  /// Carries a revealed thread to the evening.
  Future<TalkTopic> markTalkTopic(String activityId, {String? itemId});

  /// "Konuşalım mı?": a topic in your words, a time, the result it came
  /// from, or any of them (at least one). Shared with your partner.
  Future<TalkTopic> createTalkTopic({
    String? topic,
    DateTime? at,
    String? activityId,
    String? itemId,
  });

  /// "Konuştuk" ([done] true) or take the topic back.
  Future<void> finishTalkTopic(String id, {required bool done});

  /// Writes, changes or (empty) clears the note on your own answer.
  Future<void> setAnswerNote(String itemId, String note);

  Future<KonusPins> konusPins();
}

class SupabaseTogetherRepository implements TogetherRepository {
  SupabaseTogetherRepository(this._client);

  final SupabaseClient _client;

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<TalkTopic> markTalkTopic(String activityId, {String? itemId}) =>
      _guard(() async {
        final json = await _client.rpc<Object?>(
          'mark_talk_topic',
          params: {'p_activity': activityId, 'p_item': itemId},
        );
        return TalkTopic.fromJson((json! as Map).cast<String, Object?>());
      });

  @override
  Future<TalkTopic> createTalkTopic({
    String? topic,
    DateTime? at,
    String? activityId,
    String? itemId,
  }) => _guard(() async {
    final json = await _client.rpc<Object?>(
      'create_talk_topic',
      params: {
        'p_topic': topic,
        'p_at': at?.toUtc().toIso8601String(),
        'p_activity': activityId,
        'p_item': itemId,
      },
    );
    return TalkTopic.fromJson((json! as Map).cast<String, Object?>());
  });

  @override
  Future<void> finishTalkTopic(String id, {required bool done}) => _guard(
    () => _client.rpc<Object?>(
      'finish_talk_topic',
      params: {'p_id': id, 'p_done': done},
    ),
  );

  @override
  Future<void> setAnswerNote(String itemId, String note) => _guard(
    () => _client.rpc<Object?>(
      'set_answer_note',
      params: {'p_item': itemId, 'p_note': note},
    ),
  );

  @override
  Future<KonusPins> konusPins() => _guard(
    () async => KonusPins.fromJson(await _client.rpc<Object?>('konus_pins')),
  );
}

final togetherRepositoryProvider = Provider<TogetherRepository>(
  (ref) => SupabaseTogetherRepository(ref.watch(supabaseClientProvider)),
);

/// The longest note on an answer (the server enforces the same).
const answerNoteMaxLength = 280;
