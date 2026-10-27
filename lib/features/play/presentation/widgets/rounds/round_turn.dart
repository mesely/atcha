import 'package:flutter/material.dart';

import '../../../../../design/design.dart';
import '../../../../question/domain/activity_item.dart';
import '../../../../question/domain/answer_rules.dart';
import '../../play_format.dart';
import 'round_look.dart';

/// What a family's composer needs for one item.
@immutable
class RoundTurn {
  const RoundTurn({
    required this.look,
    required this.item,
    required this.value,
    required this.onChanged,
    required this.textController,
    required this.myName,
    required this.partnerName,
    required this.index,
    required this.total,
    this.onCommit,
  });

  final RoundLook look;
  final ActivityItem item;

  /// Your answer so far.
  final AnswerValue? value;
  final ValueChanged<AnswerValue?> onChanged;
  final TextEditingController textController;
  final String myName;
  final String partnerName;

  /// The card you are on, 1-based, and the round's size.
  final int index;
  final int total;

  /// Quick-fire families send without a button; null when a button sends.
  final VoidCallback? onCommit;

  /// What this person reads: their own wording, or the wording about the
  /// partner, with their name, when the item is about the partner.
  String prompt(BuildContext context) => item.target == ItemTarget.partner
      ? personalizePrompt(
          localized(context, item.promptForMe),
          partnerName,
          Localizations.localeOf(context).languageCode,
        )
      : localized(context, item.promptForMe);

  /// Whether this card asks about the partner (Bizim Quizimiz) rather than
  /// about you.
  bool get aboutPartner => item.target == ItemTarget.partner;

  String? get choice => switch (value) {
    ChoiceAnswer(:final optionId) => optionId,
    _ => null,
  };

  int? get scale => switch (value) {
    ScaleAnswer(value: final v) => v,
    _ => null,
  };

  List<String>? get rank => switch (value) {
    RankAnswer(:final order) => order,
    _ => null,
  };

  WhoPick? get who => switch (value) {
    WhoAnswer(:final pick) => pick,
    _ => null,
  };

  String optionLabel(BuildContext context, ItemOption option) {
    final label = option.label.resolve(
      Localizations.localeOf(context).languageCode,
    );
    return look.grammar == RoundGrammar.flags
        ? label
              .replaceAll(
                RegExp(
                  r'[\u{1F6A9}\u{1F7E2}\u{1F7E9}\u{1F7E5}\u{1F534}\u{FE0F}]',
                  unicode: true,
                ),
                '',
              )
              .trim()
        : label;
  }

  String scaleLabel(BuildContext context, {required bool max}) =>
      (max ? item.scaleMax : item.scaleMin)?.resolve(
        Localizations.localeOf(context).languageCode,
      ) ??
      '';
}

/// The letter of the [index]-th option (A, B, C…).
String optionLetter(int index) => String.fromCharCode(0x41 + index);

/// A text answer: the area, its hint and the counter. [onPaper] callers
/// wrap it in paper themselves.
class RoundTextInput extends StatelessWidget {
  const RoundTextInput({super.key, required this.turn, this.minLines = 4});

  final RoundTurn turn;
  final int minLines;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AtchaTextArea(
      controller: turn.textController,
      maxLength: AnswerRules.maxTextLength,
      minLines: minLines,
      hint: l10n.answerTextHint,
      onChanged: (text) =>
          turn.onChanged(text.trim().isEmpty ? null : TextAnswer(text)),
    );
  }
}
