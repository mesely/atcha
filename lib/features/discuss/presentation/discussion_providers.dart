import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/analytics/analytics.dart';
import '../../../core/realtime/couple_pulse.dart';
import '../../../core/supabase/failure.dart';
import '../../session/presentation/session_controller.dart';
import '../data/discussion_repository.dart';
import '../domain/discussion.dart';

/// One activity's result and conversation. Sending and reacting are
/// optimistic: the screen moves at once and the server catches up; a
/// failed message stays on screen with a retry.
final discussionProvider = AsyncNotifierProvider.autoDispose
    .family<DiscussionController, DiscussionDetail, String>(
      DiscussionController.new,
      retry: (_, _) => null,
    );

class DiscussionController extends AsyncNotifier<DiscussionDetail> {
  DiscussionController(this.activityId);

  final String activityId;

  DiscussionRepository get _repo => ref.read(discussionRepositoryProvider);

  @override
  Future<DiscussionDetail> build() async {
    ref.watch(sessionProvider.select((s) => s.value?.couple?.id));
    ref.listen(
      pulseProvider(PulseTopic.threads),
      (_, _) => unawaited(refresh()),
    );
    final detail = await _repo.get(activityId);
    _markRead();
    return detail;
  }

  /// The thread is on screen: Konuş's unread dot for it goes away. Best
  /// effort; a failure only leaves the dot until the next open.
  void _markRead() {
    if (activityId.startsWith('memory:')) return;
    unawaited(
      _repo
          .markRead(activityId)
          .then((_) {
            if (!ref.mounted) return;
            // Konuş's row stops saying "new" at once, not on its next fetch.
            for (final filter in DiscussionFilter.values) {
              if (ref.exists(discussionHistoryProvider(filter))) {
                ref
                    .read(discussionHistoryProvider(filter).notifier)
                    .markRead(activityId);
              }
            }
          })
          .catchError((Object _) {}),
    );
  }

  /// Bumped by every refresh; only the newest may write.
  int _generation = 0;

  /// Re-reads the thread (polling, pull to refresh). Messages still on
  /// their way (or failed) stay where they are.
  Future<void> refresh() async {
    final generation = ++_generation;
    try {
      final fresh = await _repo.get(activityId);
      if (!ref.mounted || generation != _generation) return;
      _markRead();
      final current = state.value;
      if (current == null) {
        state = AsyncData(fresh);
        return;
      }
      final known = {for (final m in fresh.messages) m.clientId};
      final local = [
        for (final m in current.messages)
          if (!known.contains(m.clientId) &&
              (m.status != MessageStatus.sent ||
                  (fresh.messages.isNotEmpty &&
                      _compareMessages(m, fresh.messages.first) < 0)))
            m,
      ];
      state = AsyncData(
        fresh.copyWith(
          messages: [...fresh.messages, ...local]..sort(_compareMessages),
          summary: _reactionsInFlight > 0
              ? fresh.summary.copyWith(reactions: current.summary.reactions)
              : null,
        ),
      );
    } on Object catch (e) {
      if (!ref.mounted || generation != _generation) return;
      if (state.value == null) {
        state = AsyncError(mapError(e), StackTrace.current);
      }
    }
  }

  bool loadingOlder = false;
  bool hasOlder = true;
  Future<void> loadOlder() async {
    final current = state.value;
    final repo = _repo;
    if (current == null ||
        current.messages.isEmpty ||
        loadingOlder ||
        !hasOlder) {
      return;
    }
    loadingOlder = true;
    try {
      final first = current.messages.first;
      final older = await repo.messagePage(
        activityId,
        before: first.createdAt,
        beforeId: first.id,
      );
      if (!ref.mounted) return;
      hasOlder = older.length == 40;
      final latest = state.value ?? current;
      final ids = {for (final m in latest.messages) m.id};
      state = AsyncData(
        latest.copyWith(
          messages: [
            ...older.where((m) => !ids.contains(m.id)),
            ...latest.messages,
          ],
        ),
      );
    } finally {
      loadingOlder = false;
    }
  }

  /// Sends [text]; the message shows at once as "sending". [replyTo] is the
  /// message being answered.
  Future<void> send(String text, {DiscussionMessage? replyTo}) async {
    final body = text.trim();
    final current = state.value;
    final userId = ref.read(sessionProvider).value?.userId;
    if (body.isEmpty || current == null || userId == null) return;
    final message = DiscussionMessage(
      id: 'local-${const Uuid().v4()}',
      activityId: activityId,
      userId: userId,
      body: body,
      clientId: const Uuid().v4(),
      createdAt: DateTime.now(),
      mine: true,
      status: MessageStatus.sending,
      replyTo: replyTo == null
          ? null
          : MessageQuote(
              id: replyTo.id,
              userId: replyTo.userId,
              body: replyTo.body,
            ),
    );
    _put(message);
    await _deliver(message);
  }

  /// Sends a failed message again (same client id: never a duplicate).
  Future<void> retry(String clientId) async {
    final message = state.value?.messages
        .where((m) => m.clientId == clientId)
        .firstOrNull;
    if (message == null || message.status != MessageStatus.failed) return;
    _put(message.withStatus(MessageStatus.sending));
    await _deliver(message);
  }

  Future<void> _deliver(DiscussionMessage message) async {
    try {
      final stored = await _repo.send(
        activityId,
        message.body,
        clientId: message.clientId,
        replyTo: message.replyTo?.id,
      );
      if (!ref.mounted) return;
      _put(stored);
      final detail = state.value;
      if (detail != null) {
        final summary = detail.summary.copyWith(
          messageCount: detail.summary.messageCount + 1,
        );
        state = AsyncData(detail.copyWith(summary: summary));
        _touchHistory(summary);
      }
      unawaited(
        ref
            .read(analyticsProvider)
            .track(
              activityId.startsWith('memory:')
                  ? AnalyticsEvent.memoryCommentSent
                  : AnalyticsEvent.discussionMessageSent,
              props: {
                AnalyticsProp.category: detail?.summary.category.wire ?? '',
              },
            ),
      );
    } on Object {
      if (!ref.mounted) return;
      _put(message.withStatus(MessageStatus.failed));
    }
  }

  /// Changes the text of your own [message]; shown at once, put back (and
  /// rethrown) if the server refuses.
  Future<void> edit(DiscussionMessage message, String text) async {
    final body = text.trim();
    if (!message.mine || body.isEmpty || body == message.body) return;
    _put(message.edited(body));
    try {
      final stored = await _repo.edit(message.id, body);
      if (ref.mounted) _put(stored);
    } on Object {
      if (ref.mounted) _put(message);
      rethrow;
    }
  }

  /// Deletes your own [message] for both of you; replies to it keep their
  /// place without the quote. Put back (and rethrown) if the server refuses.
  Future<void> delete(DiscussionMessage message) async {
    final before = state.value;
    if (!message.mine || before == null) return;
    state = AsyncData(
      before.copyWith(
        messages: [
          for (final m in before.messages)
            if (m.clientId != message.clientId)
              m.replyTo?.id == message.id ? m.withoutQuote() : m,
        ],
        summary: before.summary.copyWith(
          messageCount: math.max(0, before.summary.messageCount - 1),
        ),
      ),
    );
    try {
      await _repo.delete(message.id);
    } on Object {
      if (ref.mounted) state = AsyncData(before);
      rethrow;
    }
  }

  /// Puts [message] in place of the one with its client id, or at the end.
  void _put(DiscussionMessage message) {
    final current = state.value;
    if (current == null) return;
    final messages = [...current.messages];
    final at = messages.indexWhere((m) => m.clientId == message.clientId);
    if (at >= 0) {
      messages[at] = message;
    } else {
      messages.add(message);
    }
    messages.sort(_compareMessages);
    state = AsyncData(current.copyWith(messages: messages));
  }

  int _reactionsInFlight = 0;

  /// Turns your [emoji] on or off on one [message]; shown at once, put back
  /// (and rethrown) if the server refuses.
  Future<void> toggleMessageReaction(
    DiscussionMessage message,
    String emoji,
  ) async {
    final userId = ref.read(sessionProvider).value?.userId;
    if (userId == null || message.status != MessageStatus.sent) return;
    final on = !message.reactions.any((r) => r.emoji == emoji && r.mine);
    _put(
      message.withReactions(
        toggledReactions(message.reactions, emoji, on: on, userId: userId),
      ),
    );
    try {
      final after = await _repo.toggleMessageReaction(
        message.id,
        emoji,
        on: on,
      );
      final latest = state.value?.messages.where(
        (m) => m.clientId == message.clientId,
      );
      if (ref.mounted && latest != null && latest.isNotEmpty) {
        _put(latest.first.withReactions(after));
      }
    } on Object {
      final latest = state.value?.messages.where(
        (m) => m.clientId == message.clientId,
      );
      if (ref.mounted && latest != null && latest.isNotEmpty) {
        _put(latest.first.withReactions(message.reactions));
      }
      rethrow;
    }
  }

  static int _compareMessages(DiscussionMessage a, DiscussionMessage b) {
    final order = a.createdAt.compareTo(b.createdAt);
    return order == 0 ? a.id.compareTo(b.id) : order;
  }

  /// Turns your [emoji] on or off; reverted (and rethrown) on failure.
  Future<void> toggleReaction(String emoji, {required bool on}) async {
    final current = state.value;
    final userId = ref.read(sessionProvider).value?.userId;
    if (current == null || userId == null) return;
    final before = current.summary.reactions;
    _setReactions(toggledReactions(before, emoji, on: on, userId: userId));
    _reactionsInFlight++;
    try {
      final after = await _repo.toggleReaction(activityId, emoji, on: on);
      if (!ref.mounted) return;
      _setReactions(after);
      unawaited(
        ref
            .read(analyticsProvider)
            .track(
              on
                  ? AnalyticsEvent.reactionAdded
                  : AnalyticsEvent.reactionRemoved,
              props: {AnalyticsProp.category: current.summary.category.wire},
            ),
      );
    } on Object {
      if (ref.mounted) _setReactions(before);
      rethrow;
    } finally {
      _reactionsInFlight--;
    }
  }

  void _setReactions(List<ReactionSummary> reactions) {
    final current = state.value;
    if (current == null) return;
    final summary = current.summary.copyWith(reactions: reactions);
    state = AsyncData(current.copyWith(summary: summary));
    _touchHistory(summary);
  }

  /// Keeps the Konuş list in step without refetching it.
  void _touchHistory(DiscussionSummary summary) {
    for (final filter in DiscussionFilter.values) {
      if (ref.exists(discussionHistoryProvider(filter))) {
        ref.read(discussionHistoryProvider(filter).notifier).patch(summary);
      }
    }
  }
}

/// The Konuş list for one filter.
@immutable
class DiscussionHistory {
  const DiscussionHistory({
    required this.rows,
    required this.hasMore,
    required this.fetchedAt,
    this.loadingMore = false,
    this.moreError,
  });

  final List<DiscussionSummary> rows;
  final bool hasMore;
  final DateTime fetchedAt;
  final bool loadingMore;
  final AppFailure? moreError;

  DiscussionHistory copyWith({
    List<DiscussionSummary>? rows,
    bool? hasMore,
    bool? loadingMore,
    AppFailure? moreError,
    bool clearMoreError = false,
  }) => DiscussionHistory(
    rows: rows ?? this.rows,
    hasMore: hasMore ?? this.hasMore,
    fetchedAt: fetchedAt,
    loadingMore: loadingMore ?? this.loadingMore,
    moreError: clearMoreError ? null : (moreError ?? this.moreError),
  );
}

/// Konuş keeps each filter's list while the app runs (tab switches and
/// filter switches never refetch); it re-reads when shown again after
/// [discussionHistoryMaxAge] or when pulled.
const discussionHistoryMaxAge = Duration(seconds: 45);
const discussionPageSize = 25;

final discussionHistoryProvider =
    AsyncNotifierProvider.family<
      DiscussionHistoryController,
      DiscussionHistory,
      DiscussionFilter
    >(DiscussionHistoryController.new, retry: (_, _) => null);

class DiscussionHistoryController extends AsyncNotifier<DiscussionHistory> {
  DiscussionHistoryController(this.filter);

  final DiscussionFilter filter;

  DiscussionRepository get _repo => ref.read(discussionRepositoryProvider);

  @override
  Future<DiscussionHistory> build() async {
    ref.watch(sessionProvider.select((s) => s.value?.couple?.id));
    for (final topic in [
      PulseTopic.today,
      PulseTopic.sessions,
      PulseTopic.threads,
      PulseTopic.memories,
    ]) {
      ref.listen(pulseProvider(topic), (_, _) => unawaited(refresh()));
    }
    return _first();
  }

  Future<DiscussionHistory> _first() async {
    final rows = await _repo.history(filter: filter, limit: discussionPageSize);
    return DiscussionHistory(
      rows: rows,
      hasMore: rows.length >= discussionPageSize,
      fetchedAt: DateTime.now(),
    );
  }

  /// Pull to refresh, or a stale list shown again.
  Future<void> refresh() async {
    try {
      final fresh = await _first();
      if (ref.mounted) state = AsyncData(fresh);
    } on Object catch (e) {
      if (!ref.mounted) return;
      if (state.value == null) {
        state = AsyncError(mapError(e), StackTrace.current);
      }
    }
  }

  Future<void> refreshIfStale() async {
    final current = state.value;
    if (current == null ||
        DateTime.now().difference(current.fetchedAt) <
            discussionHistoryMaxAge) {
      return;
    }
    await refresh();
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) return;
    final last = current.rows.lastOrNull;
    if (last == null || last.at == null) return;
    state = AsyncData(
      current.copyWith(loadingMore: true, clearMoreError: true),
    );
    try {
      final page = await _repo.history(
        filter: filter,
        cursor: DiscussionCursor(last.at!, last.id),
        limit: discussionPageSize,
      );
      if (!ref.mounted) return;
      final seen = {for (final r in current.rows) r.id};
      state = AsyncData(
        current.copyWith(
          rows: [
            ...current.rows,
            for (final r in page)
              if (!seen.contains(r.id)) r,
          ],
          hasMore: page.length >= discussionPageSize,
          loadingMore: false,
        ),
      );
    } on Object catch (e) {
      if (!ref.mounted) return;
      state = AsyncData(
        current.copyWith(loadingMore: false, moreError: mapError(e)),
      );
    }
  }

  /// The thread was opened: its row no longer has anything new.
  void markRead(String activityId) {
    final current = state.value;
    if (current == null) return;
    final at = current.rows.indexWhere((r) => r.id == activityId);
    if (at < 0 ||
        (!current.rows[at].unread && current.rows[at].unreadCount == 0)) {
      return;
    }
    final rows = [...current.rows];
    rows[at] = rows[at].copyWith(unread: false, unreadCount: 0);
    state = AsyncData(current.copyWith(rows: rows));
  }

  /// Replaces a row's reactions and message count after a change made on
  /// its conversation screen.
  void patch(DiscussionSummary summary) {
    final current = state.value;
    if (current == null) return;
    final at = current.rows.indexWhere((r) => r.id == summary.id);
    if (at < 0) return;
    final rows = [...current.rows];
    rows[at] = rows[at].copyWith(
      reactions: summary.reactions,
      messageCount: summary.messageCount,
    );
    state = AsyncData(current.copyWith(rows: rows));
  }
}
