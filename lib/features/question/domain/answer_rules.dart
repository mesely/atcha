import 'activity_item.dart';

/// Client-side limits that mirror `normalize_answer` in SQL. They only
/// prevent errors early; the server stays the authority.
abstract final class AnswerRules {
  static const int maxTextLength = 1000;
  static const int maxNoteLength = 280;
  static const int scaleSteps = 5;

  /// Whether [value] would be accepted for [item].
  static bool isValid(ActivityItem item, AnswerValue? value) {
    return switch (value) {
      null => false,
      TextAnswer(:final text) =>
        item.format == AnswerFormat.text &&
            text.trim().isNotEmpty &&
            text.trim().length <= maxTextLength,
      ChoiceAnswer(:final optionId) =>
        (item.format == AnswerFormat.choice ||
                item.format == AnswerFormat.binary) &&
            item.option(optionId) != null,
      ScaleAnswer(value: final v) =>
        item.format == AnswerFormat.scale &&
            // Kaç Kalp? is 1–5 hearts too since 1.0.6 (no "Hiç").
            v >= 1 &&
            v <= scaleSteps,
      WhoAnswer() => item.format == AnswerFormat.who,
      RankAnswer(:final order) =>
        item.format == AnswerFormat.rank &&
            order.length == item.options.length &&
            order.toSet().length == order.length &&
            order.every((id) => item.option(id) != null),
    };
  }

  /// [value] as it should be sent: text trimmed, everything else as is.
  static AnswerValue normalize(AnswerValue value) => switch (value) {
    TextAnswer(:final text) => TextAnswer(text.trim()),
    _ => value,
  };
}
