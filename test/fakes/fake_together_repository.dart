import 'package:atcha/features/together/data/together_repository.dart';
import 'package:atcha/features/together/domain/together.dart';

/// "Konuşalım mı?" and the notes, in memory: what was asked of the server is
/// in [calls]; [pins] is what Konuş pins; [failCreate] / [failFinish] make
/// the next write fail the way the server would.
class FakeTogetherRepository implements TogetherRepository {
  final calls = <String>[];
  KonusPins pins = const KonusPins();
  Object? failCreate;
  Object? failFinish;
  int _n = 0;

  /// The last topic created, to look at what was sent.
  TalkTopic? created;

  @override
  Future<TalkTopic> markTalkTopic(String activityId, {String? itemId}) async {
    calls.add('mark:$activityId');
    return created = TalkTopic(
      id: 'mark-${_n++}',
      activityId: activityId,
      createdByMe: true,
    );
  }

  @override
  Future<TalkTopic> createTalkTopic({
    String? topic,
    DateTime? at,
    String? activityId,
    String? itemId,
  }) async {
    calls.add(
      'create:${topic ?? '-'}:${at == null ? '-' : '${at.day}.${at.hour}'}:'
      '${activityId ?? '-'}:${itemId ?? '-'}',
    );
    if (failCreate != null) throw failCreate!;
    return created = TalkTopic(
      id: 'new-${_n++}',
      createdByMe: true,
      topicText: topic,
      atTime: at,
      activityId: activityId,
      itemId: itemId,
    );
  }

  @override
  Future<void> finishTalkTopic(String id, {required bool done}) async {
    calls.add('finish:$id:$done');
    if (failFinish != null) throw failFinish!;
    pins = KonusPins(
      turn: pins.turn,
      tonight: [
        for (final t in pins.tonight)
          if (t.id != id) t,
      ],
    );
  }

  @override
  Future<void> setAnswerNote(String itemId, String note) async =>
      calls.add('note:$itemId');

  @override
  Future<KonusPins> konusPins() async => pins;
}
