import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../domain/answer_rules.dart';

/// What the note sheet returns: the new note, or a removal.
@immutable
class NoteSheetResult {
  const NoteSheetResult(this.note);

  /// Null removes the note.
  final String? note;
}

/// Opens the one optional short note a partner can leave after a reveal.
Future<NoteSheetResult?> showNoteSheet(
  BuildContext context, {
  String? initial,
}) {
  return showAtchaBottomSheet<NoteSheetResult>(
    context,
    title: context.l10n.revealNoteTitle,
    builder: (context) => NoteSheet(initial: initial),
  );
}

/// The note composer: one line that grows to 280 characters.
class NoteSheet extends StatefulWidget {
  const NoteSheet({super.key, this.initial});

  final String? initial;

  @override
  State<NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<NoteSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial ?? '',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final text = _controller.text.trim();
    final hadNote = (widget.initial ?? '').trim().isNotEmpty;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AtchaTextField(
          controller: _controller,
          hint: l10n.revealNoteHint,
          maxLength: AnswerRules.maxNoteLength,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() {}),
          onSubmitted: text.isEmpty
              ? null
              : (_) => Navigator.of(context).pop(NoteSheetResult(text)),
        ),
        const SizedBox(height: AtchaSpace.sm),
        Semantics(
          label: l10n.charactersRemaining(
            AnswerRules.maxNoteLength - _controller.text.characters.length,
          ),
          excludeSemantics: true,
          child: Text(
            '${_controller.text.characters.length} / '
            '${AnswerRules.maxNoteLength}',
            textAlign: TextAlign.end,
            style: type
                .tabular(type.caption)
                .copyWith(color: colors.textTertiary),
          ),
        ),
        const SizedBox(height: AtchaSpace.xl),
        AtchaButton.primary(
          label: l10n.revealNoteSave,
          onPressed: text.isEmpty
              ? null
              : () => Navigator.of(context).pop(NoteSheetResult(text)),
        ),
        if (hadNote) ...[
          const SizedBox(height: AtchaSpace.sm),
          AtchaButton.tertiary(
            label: l10n.revealNoteRemove,
            expand: true,
            onPressed: () =>
                Navigator.of(context).pop(const NoteSheetResult(null)),
          ),
        ],
      ],
    );
  }
}
