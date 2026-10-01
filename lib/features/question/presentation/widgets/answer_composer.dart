import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../domain/activity_item.dart';
import '../../domain/answer_rules.dart';

/// The input for one answer, chosen by the item's format. Used for your own
/// answer and, with [predicting], for a guess of your partner's.
///
/// * text: a growing text area with a counter (max 1000), focused on open
/// * choice / binary: one selectable row per option
/// * scale: 1–5 with the item's end labels
/// * who: two large person tiles, you and your partner
class AnswerComposer extends StatelessWidget {
  const AnswerComposer({
    super.key,
    required this.item,
    required this.value,
    required this.onChanged,
    required this.textController,
    required this.yourName,
    required this.partnerName,
    this.predicting = false,
    this.autofocus = false,
  });

  final ActivityItem item;
  final AnswerValue? value;

  /// Raw composer value (text untrimmed, so the draft keeps exactly what was
  /// typed); null while nothing valid is chosen.
  final ValueChanged<AnswerValue?> onChanged;
  final TextEditingController textController;
  final String yourName;
  final String partnerName;
  final bool predicting;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    switch (item.format) {
      case AnswerFormat.text:
        return AtchaTextArea(
          controller: textController,
          maxLength: AnswerRules.maxTextLength,
          autofocus: autofocus,
          minLines: 5,
          hint: predicting ? l10n.predictionHint : l10n.answerTextHint,
          onChanged: (text) =>
              onChanged(text.trim().isEmpty ? null : TextAnswer(text)),
        );
      case AnswerFormat.choice:
      case AnswerFormat.binary:
        final selected = switch (value) {
          ChoiceAnswer(:final optionId) => optionId,
          _ => null,
        };
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, option) in item.options.indexed) ...[
              if (i > 0) const SizedBox(height: AtchaSpace.sm),
              ChoiceOption(
                label: option.label.resolve(lang),
                selected: option.id == selected,
                onPressed: () => onChanged(ChoiceAnswer(option.id)),
              ),
            ],
          ],
        );
      case AnswerFormat.scale:
        return ScalePicker(
          value: switch (value) {
            ScaleAnswer(value: final v) => v,
            _ => null,
          },
          onChanged: (v) => onChanged(ScaleAnswer(v)),
          minLabel: item.scaleMin?.resolve(lang) ?? '',
          maxLabel: item.scaleMax?.resolve(lang) ?? '',
        );
      case AnswerFormat.who:
        final pick = switch (value) {
          WhoAnswer(:final pick) => pick,
          _ => null,
        };
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _WhoTile(
                label: l10n.answerWhoMe,
                avatarName: yourName,
                role: AvatarRole.you,
                selected: pick == WhoPick.me,
                onPressed: () => onChanged(const WhoAnswer(WhoPick.me)),
              ),
            ),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: _WhoTile(
                label: partnerName,
                avatarName: partnerName,
                role: AvatarRole.partner,
                selected: pick == WhoPick.partner,
                onPressed: () => onChanged(const WhoAnswer(WhoPick.partner)),
              ),
            ),
          ],
        );
    }
  }
}

/// One of the two people in a "who" question: a tall tile with the
/// person's mark and name. Selection is an outline, never a color.
class _WhoTile extends StatelessWidget {
  const _WhoTile({
    required this.label,
    required this.avatarName,
    required this.role,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final String avatarName;
  final AvatarRole role;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final motion = context.motion;
    return AtchaPressable(
      onPressed: onPressed,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      selectionHaptic: true,
      semanticLabel: label,
      excludeChildSemantics: true,
      minSize: const Size(double.infinity, AtchaSpace.buttonHeight),
      builder: (context, state) => AnimatedContainer(
        duration: motion.fast,
        curve: motion.fastCurve,
        padding: const EdgeInsets.symmetric(
          horizontal: AtchaSpace.lg,
          vertical: AtchaSpace.xl,
        ),
        decoration: BoxDecoration(
          color: state.highlighted
              ? Color.alphaBlend(colors.pressOverlay, colors.surfacePrimary)
              : colors.surfacePrimary,
          borderRadius: AtchaRadius.mdAll,
          border: Border.all(
            color: selected ? colors.borderStrong : colors.borderSubtle,
            width: selected ? 1.5 : AtchaSpace.hairline,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AtchaAvatar(name: avatarName, role: role, size: AtchaSpace.x3l),
            const SizedBox(height: AtchaSpace.md),
            Text(
              label,
              textAlign: TextAlign.center,
              style: (selected ? context.type.bodyStrong : context.type.body)
                  .copyWith(color: colors.textPrimary),
            ),
          ],
        ),
      ),
    );
  }
}
