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
        item.format == AnswerFormat.scale && v >= 1 && v <= scaleSteps,
      WhoAnswer() => item.format == AnswerFormat.who,
    };
  }

  /// [value] as it should be sent: text trimmed, everything else as is.
  static AnswerValue normalize(AnswerValue value) => switch (value) {
    TextAnswer(:final text) => TextAnswer(text.trim()),
    _ => value,
  };
}
