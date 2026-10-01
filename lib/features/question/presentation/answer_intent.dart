import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the person meant to do when they opened an item from elsewhere
/// (Today's hero, its secondary line). The answer screen consumes it once,
/// so "Cevapları aç" on Today plays the reveal with one tap instead of two.
enum AnswerIntentKind { reveal, edit, predict }

@immutable
class AnswerIntent {
  const AnswerIntent(this.itemId, this.kind);

  final String itemId;
  final AnswerIntentKind kind;
}

final answerIntentProvider =
    NotifierProvider<AnswerIntentNotifier, AnswerIntent?>(
      AnswerIntentNotifier.new,
    );

class AnswerIntentNotifier extends Notifier<AnswerIntent?> {
  @override
  AnswerIntent? build() => null;

  void set(String itemId, AnswerIntentKind kind) =>
      state = AnswerIntent(itemId, kind);

  /// Returns the intent for [itemId] (if any) and clears it.
  AnswerIntentKind? take(String itemId) {
    final intent = state;
    if (intent == null || intent.itemId != itemId) return null;
    state = null;
    return intent.kind;
  }
}
