import 'package:flutter/foundation.dart';

import '../../question/domain/activity_item.dart';

/// Formats a partner can ask in ("Kendi sorunu sor").
enum AskFormat {
  text,

  /// 2–4 options.
  choice,

  /// Exactly two options, shown as a split.
  binary,

  /// "Kaç Kalp?": a statement, each of you gives it 0–5 hearts.
  hearts,

  /// "Sırala": 3–5 things, each of you puts them in order.
  rank;

  String get wire => name;

  /// Answered with the options written under the question.
  bool get hasOptions => this == choice || this == binary || this == rank;

  int get minOptions => this == rank ? 3 : 2;

  int get maxOptions => switch (this) {
    binary => 2,
    rank => 5,
    _ => 4,
  };
}

/// Why a draft can't be sent. Mirrors `ask_partner`, which answers every
/// one of these with `invalid_request`; checking here keeps the button
/// honest without a round trip.
enum AskProblem {
  promptTooShort,
  promptTooLong,

  /// `<` or `>`: no markup of any kind.
  markup,
  tooFewOptions,
  tooManyOptions,
  optionEmpty,
  optionTooLong,
  duplicateOptions,
}

/// The server's limits, in characters (Unicode code points).
const askPromptMin = 3;
const askPromptMax = 200;
const askOptionMax = 60;

/// How many questions a couple can ask per day (`rate_limited` beyond).
const askPerDay = 10;

final _controls = RegExp(r'[\u0000-\u001F\u007F]');
final _spaces = RegExp(r'\s+');
final _markup = RegExp('[<>]');

/// What the server stores: control characters become spaces, whitespace
/// runs fold to one space, ends are trimmed.
String cleanAskLine(String raw) =>
    raw.replaceAll(_controls, ' ').replaceAll(_spaces, ' ').trim();

int _chars(String s) => s.runes.length;

@immutable
class AskDraft {
  const AskDraft({
    required this.prompt,
    this.format = AskFormat.text,
    this.options = const [],
  });

  final String prompt;
  final AskFormat format;
  final List<String> options;

  String get cleanedPrompt => cleanAskLine(prompt);

  List<String> get cleanedOptions => [for (final o in options) cleanAskLine(o)];

  /// The first rule this draft breaks, or null when it can be sent.
  AskProblem? get problem {
    final p = cleanedPrompt;
    if (_chars(p) < askPromptMin) return AskProblem.promptTooShort;
    if (_chars(p) > askPromptMax) return AskProblem.promptTooLong;
    if (_markup.hasMatch(p)) return AskProblem.markup;
    if (!format.hasOptions) return null;
    final opts = cleanedOptions;
    final min = format.minOptions;
    final max = format.maxOptions;
    if (opts.length < min) return AskProblem.tooFewOptions;
    if (opts.length > max) return AskProblem.tooManyOptions;
    for (final o in opts) {
      if (o.isEmpty) return AskProblem.optionEmpty;
      if (_chars(o) > askOptionMax) return AskProblem.optionTooLong;
      if (_markup.hasMatch(o)) return AskProblem.markup;
    }
    if ({for (final o in opts) o.toLowerCase()}.length != opts.length) {
      return AskProblem.duplicateOptions;
    }
    return null;
  }

  bool get isValid => problem == null;

  /// Parameters of `ask_partner`.
  Map<String, Object?> toParams(String clientId) => {
    'p_prompt': cleanedPrompt,
    'p_format': format.wire,
    'p_options': format.hasOptions ? cleanedOptions : null,
    'p_client_id': clientId,
  };
}

/// What `ask_partner` returns: the new activity and its single item (open
/// it with the answer screen like any other item).
@immutable
class AskResult {
  const AskResult({required this.activityId, required this.itemId});

  factory AskResult.fromJson(Map<String, Object?> json) => AskResult(
    activityId: json['activity_id']! as String,
    itemId: json['item_id']! as String,
  );

  final String activityId;
  final String itemId;
}

/// A custom question of the couple (`list_sessions(p_kind: 'custom')`).
@immutable
class AskedQuestion {
  const AskedQuestion({
    required this.activityId,
    required this.item,
    required this.askedByMe,
    required this.createdAt,
    this.completedAt,
  });

  factory AskedQuestion.fromJson(Map<String, Object?> json) {
    final id = json['id']! as String;
    final item = (json['item'] as Map?)?.cast<String, Object?>() ?? const {};
    return AskedQuestion(
      activityId: id,
      item: ActivityItem.fromJson({
        ...item,
        'activity_id': id,
        'mode': 'match',
        'id': item['id'] ?? '',
      }),
      askedByMe: json['created_by_me'] == true,
      createdAt: _date(json['created_at']) ?? DateTime.now(),
      completedAt: _date(json['completed_at']),
    );
  }

  final String activityId;

  /// The question with its live status (booleans only before the reveal).
  final ActivityItem item;
  final bool askedByMe;
  final DateTime createdAt;
  final DateTime? completedAt;

  bool get revealed => item.status.revealed || completedAt != null;

  /// Still needs your answer.
  bool get yourTurn => !revealed && !item.status.myAnswered;
}

DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v) : null;
