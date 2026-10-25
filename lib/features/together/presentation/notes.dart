import 'package:flutter/material.dart';

import '../../../design/design.dart';
import '../data/together_repository.dart';

/// Opens the note editor for one answer. Returns the new note ('' clears
/// it), or null when the sheet was dismissed.
Future<String?> showAnswerNoteSheet(
  BuildContext context, {
  required String partnerName,
  String? initial,
  bool sealed = true,
}) {
  return showAtchaBottomSheet<String>(
    context,
    title: context.l10n.noteSheetTitle,
    builder: (context) =>
        _NoteSheet(initial: initial, partnerName: partnerName, sealed: sealed),
  );
}

class _NoteSheet extends StatefulWidget {
  const _NoteSheet({
    required this.partnerName,
    required this.sealed,
    this.initial,
  });

  final String partnerName;
  final bool sealed;
  final String? initial;

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  late final _controller = TextEditingController(text: widget.initial ?? '');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final had = (widget.initial ?? '').isNotEmpty;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AtchaTextArea(
          controller: _controller,
          maxLength: answerNoteMaxLength,
          minLines: 3,
          hint: l10n.noteHint,
          autofocus: true,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: AtchaSpace.sm),
        Row(
          children: [
            Icon(
              widget.sealed ? AtchaIcons.lock : AtchaIcons.visible,
              size: AtchaIcons.sizeSmall,
              color: colors.textTertiary,
            ),
            const SizedBox(width: AtchaSpace.sm),
            Expanded(
              child: Text(
                widget.sealed
                    ? l10n.noteSealed(widget.partnerName)
                    : l10n.noteVisible(widget.partnerName),
                style: context.type.footnote.copyWith(
                  color: colors.textTertiary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AtchaSpace.xl),
        AtchaButton.primary(
          label: l10n.commonSave,
          onPressed:
              _controller.text.trim().isEmpty && !had ||
                  _controller.text.trim() == (widget.initial ?? '').trim()
              ? null
              : () => Navigator.of(context).pop(_controller.text.trim()),
        ),
        if (had) ...[
          const SizedBox(height: AtchaSpace.sm),
          AtchaButton.tertiary(
            label: l10n.noteRemove,
            onPressed: () => Navigator.of(context).pop(''),
          ),
        ],
      ],
    );
  }
}

/// "Not ekle" / "Notu düzenle": a light link under an answer, never a
/// required step.
class NoteLink extends StatelessWidget {
  const NoteLink({
    super.key,
    required this.hasNote,
    required this.onPressed,
    this.preview,
  });

  final bool hasNote;
  final VoidCallback? onPressed;

  /// The note itself, shown under the link once written (your own only).
  final String? preview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final label = hasNote ? l10n.noteEdit : l10n.noteAdd;
    return AtchaPressable(
      key: const ValueKey('answer-note-link'),
      onPressed: onPressed,
      semanticLabel: hasNote && preview != null
          ? '$label. ${l10n.noteSemantics(preview!)}'
          : label,
      excludeChildSemantics: true,
      builder: (context, state) => Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AtchaSpace.xs,
          vertical: AtchaSpace.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  hasNote ? AtchaIcons.edit : AtchaIcons.add,
                  size: AtchaIcons.sizeSmall,
                  color: state.highlighted ? context.inkSecondary : context.ink,
                ),
                const SizedBox(width: AtchaSpace.sm),
                Text(
                  label,
                  style: context.type.buttonSmall.copyWith(
                    color: state.highlighted
                        ? context.inkSecondary
                        : context.ink,
                  ),
                ),
              ],
            ),
            if (hasNote && preview != null) ...[
              const SizedBox(height: AtchaSpace.xxs),
              Text(
                preview!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.type.footnote.copyWith(
                  color: context.inkSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A revealed note under its answer: who wrote it, then the words in a
/// quiet italic, read aloud as "Not: …".
class AnswerNoteLine extends StatelessWidget {
  const AnswerNoteLine({
    super.key,
    required this.note,
    this.name,
    this.partner = false,
    this.onGlass = false,
  });

  final String note;

  /// Sits on the wine world (under a card), not on paper.
  final bool onGlass;

  /// The writer ("Sen" / the partner's name); null shows the words alone.
  final String? name;
  final bool partner;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = partner
        ? (context.onPaper ? colors.partnerOnPaper : colors.rose)
        : (onGlass ? colors.textSecondary : context.inkTertiary);
    final body = onGlass ? colors.textSecondary : context.inkSecondary;
    return Semantics(
      label: [?name, context.l10n.noteSemantics(note)].join(', '),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(top: AtchaSpace.xs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Icon(AtchaIcons.quote, size: 14, color: accent),
            ),
            const SizedBox(width: AtchaSpace.sm),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    if (name != null)
                      TextSpan(
                        text: '$name  ',
                        style: context.type.caption.copyWith(
                          color: accent,
                          fontStyle: FontStyle.normal,
                        ),
                      ),
                    TextSpan(text: note),
                  ],
                ),
                style: context.type.subhead.copyWith(
                  color: body,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
