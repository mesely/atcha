import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/together.dart';

/// The 1.0.9 couple actions: Günün hâli, tonight's topics, the note on an
/// answer and Konuş's pins. Every write goes through an RPC that checks the
/// couple on the server; nothing here decides what the partner may see.
abstract interface class TogetherRepository {
  /// Your state for today; a null [mood] takes it back.
  Future<DailyMoods> setMood(Mood? mood, {MoodNeed? need});

  /// Your one-tap answer to your partner's state; null takes it back.
  Future<DailyMoods> replyMood(MoodReply? reply);

  /// Carries a revealed thread to the evening.
  Future<TalkTopic> markTalkTopic(String activityId, {String? itemId});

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
  Future<DailyMoods> setMood(Mood? mood, {MoodNeed? need}) => _guard(
    () async => DailyMoods.fromJson(
      await _client.rpc<Object?>(
        'set_daily_mood',
        params: {'p_mood': mood?.wire, 'p_need': need?.wire},
      ),
    ),
  );

  @override
  Future<DailyMoods> replyMood(MoodReply? reply) => _guard(
    () async => DailyMoods.fromJson(
      await _client.rpc<Object?>(
        'reply_daily_mood',
        params: {'p_reply': reply?.wire},
      ),
    ),
  );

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
