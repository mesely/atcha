import 'package:atcha/features/discuss/data/discussion_repository.dart';
import 'package:atcha/features/discuss/domain/discussion.dart';

class FakeDiscussionRepository implements DiscussionRepository {
  final details = <String, DiscussionDetail>{};
  final rows = <DiscussionSummary>[];
  final messages = <DiscussionMessage>[];
  List<ReactionSummary> reactions = [];
  bool failSend = false, failReaction = false;

  /// How many of the partner's messages were unread when the thread opened.
  int unread = 0;
  int gets = 0;
  final reads = <String>[];
  @override
  Future<void> markRead(String activityId) async => reads.add(activityId);
  @override
  Future<DiscussionDetail> get(String id) async {
    gets++;
    if (details.containsKey(id)) return details[id]!;
    return DiscussionDetail.fromJson({
      'id': id,
      'kind': 'custom',
      'category': 'question',
      'title': const {'tr': 'Birlikte bir gün', 'en': 'A day together'},
      'total': 1,
      'my_answered': 1,
      'partner_answered': 1,
      'revealed': 1,
      'can_discuss': true,
      'message_count': messages.length,
      'items': const [],
      'messages': const [],
    }).copyWith(
      messages: messages
          .skip(messages.length > 40 ? messages.length - 40 : 0)
          .toList(),
      summary: DiscussionSummary.fromJson({
        'id': id,
        'kind': 'custom',
        'category': 'question',
        'total': 1,
        'my_answered': 1,
        'partner_answered': 1,
        'revealed': 1,
        'title': const {'tr': 'Birlikte bir gün'},
        'message_count': messages.length,
        'unread_count': unread,
      }).copyWith(reactions: reactions),
    );
  }

  @override
  Future<List<DiscussionSummary>> history({
    DiscussionFilter filter = DiscussionFilter.all,
    DiscussionCursor? cursor,
    int limit = 30,
  }) async => rows;

  /// Edits and deletes as the server sees them: your own messages only.
  final edits = <(String, String)>[];
  final deletes = <String>[];
  bool failEdit = false;

  @override
  Future<DiscussionMessage> edit(String messageId, String body) async {
    final at = messages.indexWhere((m) => m.id == messageId);
    if (failEdit || at < 0 || !messages[at].mine) throw StateError('not_found');
    edits.add((messageId, body));
    return messages[at] = messages[at].edited(body);
  }

  @override
  Future<void> delete(String messageId) async {
    final at = messages.indexWhere((m) => m.id == messageId);
    if (at < 0 || !messages[at].mine) throw StateError('not_found');
    deletes.add(messageId);
    messages.removeAt(at);
  }

  @override
  Future<List<DiscussionMessage>> messagePage(
    String id, {
    DateTime? before,
    String? beforeId,
  }) async {
    final older = messages
        .where(
          (m) =>
              before == null ||
              m.createdAt.isBefore(before) ||
              (m.createdAt == before &&
                  beforeId != null &&
                  m.id.compareTo(beforeId) < 0),
        )
        .toList();
    return older.skip(older.length > 40 ? older.length - 40 : 0).toList();
  }

  @override
  Future<DiscussionMessage> send(
    String id,
    String body, {
    required String clientId,
    String? replyTo,
  }) async {
    if (failSend) throw StateError('offline');
    final existing = messages.where((m) => m.clientId == clientId).firstOrNull;
    if (existing != null) return existing;
    final quoted = messages.where((m) => m.id == replyTo).firstOrNull;
    final m = DiscussionMessage(
      id: 'msg-${messages.length}',
      activityId: id,
      userId: 'user-me',
      body: body,
      clientId: clientId,
      createdAt: DateTime.now(),
      mine: true,
      replyTo: quoted == null
          ? null
          : MessageQuote(
              id: quoted.id,
              userId: quoted.userId,
              body: quoted.body,
            ),
    );
    messages.add(m);
    return m;
  }

  @override
  Future<List<ReactionSummary>> toggleReaction(
    String id,
    String emoji, {
    required bool on,
  }) async {
    if (failReaction) throw StateError('offline');
    reactions = toggledReactions(reactions, emoji, on: on, userId: 'user-me');
    return reactions;
  }

  /// What each message carries, by message id.
  final messageReactions = <String, List<ReactionSummary>>{};

  @override
  Future<List<ReactionSummary>> toggleMessageReaction(
    String messageId,
    String emoji, {
    required bool on,
  }) async {
    if (failReaction) throw StateError('offline');
    return messageReactions[messageId] = toggledReactions(
      messageReactions[messageId] ?? const [],
      emoji,
      on: on,
      userId: 'user-me',
    );
  }
}
