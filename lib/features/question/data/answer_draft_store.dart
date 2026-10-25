import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/storage/preferences.dart';
import '../domain/activity_item.dart';

/// What the composer held when the user left: never lose typed text.
@immutable
class AnswerDraft {
  const AnswerDraft({this.value, this.prediction, this.note});

  final AnswerValue? value;
  final AnswerValue? prediction;

  /// The optional note (1.0.9), kept with the pick until the round is sent.
  final String? note;

  bool get isEmpty =>
      value == null && prediction == null && (note == null || note!.isEmpty);
}

/// Local, per-user drafts. Written on every change, cleared on submit.
class AnswerDraftStore {
  AnswerDraftStore(this._prefs);

  final SharedPreferences _prefs;

  static String key(String userId, String itemId) =>
      'answer.draft.v1.$userId.$itemId';

  AnswerDraft? read(String userId, String itemId) {
    final raw = _prefs.getString(key(userId, itemId));
    if (raw == null) return null;
    try {
      final json = (jsonDecode(raw) as Map).cast<String, Object?>();
      final draft = AnswerDraft(
        value: AnswerValue.fromJson(json['value']),
        prediction: AnswerValue.fromJson(json['prediction']),
        note: json['note'] as String?,
      );
      return draft.isEmpty ? null : draft;
    } on Object {
      return null;
    }
  }

  Future<void> write(String userId, String itemId, AnswerDraft draft) {
    if (draft.isEmpty) return clear(userId, itemId);
    return _prefs.setString(
      key(userId, itemId),
      jsonEncode({
        'value': draft.value?.toJson(),
        'prediction': draft.prediction?.toJson(),
        'note': ?draft.note,
      }),
    );
  }

  Future<void> clear(String userId, String itemId) =>
      _prefs.remove(key(userId, itemId));
}

final answerDraftStoreProvider = Provider<AnswerDraftStore>(
  (ref) => AnswerDraftStore(ref.watch(sharedPreferencesProvider)),
);
