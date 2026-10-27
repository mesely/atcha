import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../design/design.dart';
import '../../domain/review_items.dart';
import '../../domain/review_models.dart';

/// Five hearts, each with a word and no number: Hiç … Hemen hep. A heart is
/// one person's appraisal of one named thing this month; it is a place to
/// stand, never a score. The chosen heart rises, the ones before it fill, and
/// the word is said underneath in the serif.
class HeartWordScale extends StatelessWidget {
  const HeartWordScale({
    super.key,
    required this.value,
    required this.onChanged,
  });

  /// 1…5, or null before a choice.
  final int? value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final motion = context.motion;
    final chosen = value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 84,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 1; i <= 5; i++) ...[
                if (i > 1) const SizedBox(width: AtchaSpace.sm),
                Expanded(
                  child: AtchaPressable(
                    key: ValueKey('monthly-heart-$i'),
                    onPressed: () => onChanged(i),
                    selected: chosen == i,
                    inMutuallyExclusiveGroup: true,
                    selectionHaptic: true,
                    semanticLabel: heartWords[i - 1],
                    excludeChildSemantics: true,
                    minSize: const Size(0, AtchaSpace.minTarget),
                    builder: (context, state) {
                      final lit = chosen != null && i <= chosen;
                      final picked = chosen == i;
                      return AnimatedContainer(
                        duration: motion.durationSmall,
                        curve: motion.curveExpressive,
                        height: picked ? 78 : 62,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: AtchaRadius.mdAll,
                          color: picked
                              ? colors.selectedFill
                              : context.veil(state.highlighted ? 0.13 : 0.075),
                        ),
                        child: Icon(
                          lit ? AtchaIcons.heartFill : AtchaIcons.heart,
                          size: AtchaIcons.scaled(context, picked ? 28 : 22),
                          color: picked
                              ? colors.roseDeep
                              : lit
                              ? colors.rose
                              : colors.textTertiary,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AtchaSpace.lg),
        SizedBox(
          height: 40,
          child: Center(
            child: AnimatedSwitcher(
              duration: motion.durationSmall,
              child: Text(
                chosen == null ? '' : heartWords[chosen - 1],
                key: ValueKey(chosen),
                style: type.moment.copyWith(
                  color: colors.textPrimary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A choice among a few options, one per row.
class ChoiceList extends StatelessWidget {
  const ChoiceList({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final List<String> options;
  final int? value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, o) in options.indexed) ...[
        if (i > 0) const SizedBox(height: AtchaSpace.sm),
        AnswerOptionTile(
          key: ValueKey('monthly-choice-$i'),
          label: o,
          selected: value == i,
          onPressed: () => onChanged(i),
        ),
      ],
    ],
  );
}

/// Words on a sheet of paper: a sentence or two, or one big word. The count
/// only speaks near the limit. The [controller] belongs to the caller, which
/// keeps one per step.
class TextComposer extends StatelessWidget {
  const TextComposer({
    super.key,
    required this.item,
    required this.controller,
    this.hint,
    this.autofocus = false,
  });

  final ReviewItem item;
  final TextEditingController controller;
  final String? hint;
  final bool autofocus;

  /// Appends a starter to what is written ("Bana çay yaptı, beni güldürdü").
  static void insert(
    TextEditingController controller,
    String text, {
    required int maxChars,
  }) {
    final current = controller.text.trim();
    final next = current.isEmpty ? text : '$current, ${text.toLowerCase()}';
    final capped = next.characters.take(maxChars).toString();
    controller
      ..text = capped
      ..selection = TextSelection.collapsed(offset: capped.length);
  }

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final colors = context.colors;
    final isWord = item.modality == ReviewModality.word;
    return PaperCard(
      padding: EdgeInsets.fromLTRB(
        AtchaSpace.xl,
        isWord ? AtchaSpace.x2l : AtchaSpace.lg,
        AtchaSpace.xl,
        AtchaSpace.md,
      ),
      child: Builder(
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const ValueKey('monthly-input'),
              controller: controller,
              autofocus: autofocus,
              minLines: isWord ? 1 : 4,
              maxLines: isWord ? 1 : null,
              textAlign: isWord ? TextAlign.center : TextAlign.start,
              keyboardType: isWord
                  ? TextInputType.text
                  : TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              cursorColor: colors.roseDeep,
              inputFormatters: [
                LengthLimitingTextInputFormatter(item.maxChars),
              ],
              style: (isWord ? type.moment : type.questionCompact).copyWith(
                color: context.ink,
                fontSize: isWord ? 40 : null,
                height: isWord ? 1.2 : 1.5,
                fontStyle: isWord ? FontStyle.italic : null,
              ),
              decoration: atchaBareInputDecoration(context, hint: hint)
                  .copyWith(
                    hintStyle: (isWord ? type.moment : type.questionCompact)
                        .copyWith(
                          color: context.inkTertiary,
                          fontSize: isWord ? 28 : null,
                          fontStyle: FontStyle.italic,
                        ),
                  ),
            ),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (context, value, _) {
                final count = value.text.characters.length;
                final near = count >= item.maxChars * 0.8;
                return AnimatedSize(
                  duration: context.motion.durationSmall,
                  child: near
                      ? Padding(
                          padding: const EdgeInsets.only(top: AtchaSpace.sm),
                          child: Text(
                            '$count / ${item.maxChars}',
                            textAlign: TextAlign.end,
                            style: type
                                .tabular(type.caption)
                                .copyWith(color: context.inkTertiary),
                          ),
                        )
                      : const SizedBox(width: double.infinity),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// What a step's answer looks like once given: true when it counts as
/// answered (a heart, a choice, or a non-empty text).
bool hasAnswer(ReviewItem item, ReviewAnswer? a) => a != null && a.hasValue;
