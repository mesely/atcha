import 'dart:async';

import 'package:flutter/material.dart';

import '../../../design/design.dart';
import '../data/together_repository.dart';

/// "Not ekle", as a box you type in: a quiet rounded field right under the
/// answer, no sheet and no extra tap. One tap puts the cursor in it; the
/// round check or the keyboard's return key saves, and leaving the field
/// saves what you wrote. The note stays optional and rides with the answer.
class NoteBox extends StatefulWidget {
  const NoteBox({
    super.key,
    required this.sealed,
    required this.partnerName,
    required this.onChanged,
    required this.onSave,
    this.initial,
    this.onFocus,
    this.enabled = true,
  });

  /// What is already written (from the server or a draft).
  final String? initial;

  /// Sealed until your partner answered (a lock), or visible at once.
  final bool sealed;
  final String partnerName;

  /// Every keystroke, so the note always rides with the answer.
  final ValueChanged<String> onChanged;

  /// The note, trimmed, once it is committed ('' removes it). True when it
  /// was kept; false leaves the box dirty so the check can try again.
  final Future<bool> Function(String note) onSave;

  /// The field was entered (a round screen stops its auto-advance).
  final VoidCallback? onFocus;
  final bool enabled;

  @override
  State<NoteBox> createState() => _NoteBoxState();
}

class _NoteBoxState extends State<NoteBox> {
  late final _controller = TextEditingController(text: widget.initial ?? '');
  final _focus = FocusNode();
  late String _saved = (widget.initial ?? '').trim();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(NoteBox old) {
    super.didUpdateWidget(old);
    // A note that arrives later (the server's copy) fills the box, never
    // over what you are typing.
    final next = (widget.initial ?? '').trim();
    if (!_focus.hasFocus && next != old.initial?.trim() && next != _saved) {
      _saved = next;
      _controller.text = next;
    }
  }

  @override
  void dispose() {
    _focus
      ..removeListener(_onFocus)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onFocus() {
    if (_focus.hasFocus) {
      widget.onFocus?.call();
    } else {
      unawaited(_commit());
    }
    setState(() {});
  }

  bool get _dirty => _controller.text.trim() != _saved;

  bool _saving = false;

  Future<void> _commit() async {
    final text = _controller.text.trim();
    if (text == _saved || _saving) return;
    _saving = true;
    final kept = await widget.onSave(text);
    _saving = false;
    if (!kept) return;
    _saved = text;
    if (text.isNotEmpty) unawaited(AtchaHaptics.light());
    if (mounted) setState(() {});
  }

  void _send() {
    unawaited(_commit());
    _focus.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final focused = _focus.hasFocus;
    final hasText = _controller.text.trim().isNotEmpty;
    final dirty = _dirty;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedContainer(
          duration: context.motion.fast,
          padding: const EdgeInsetsDirectional.fromSTEB(
            AtchaSpace.md,
            AtchaSpace.xs,
            AtchaSpace.xs,
            AtchaSpace.xs,
          ),
          decoration: BoxDecoration(
            color: context.veil(focused ? 0.12 : 0.07),
            borderRadius: AtchaRadius.lgAll,
            border: Border.all(
              color: focused
                  ? colors.textSecondary.withValues(alpha: 0.55)
                  : context.veil(0.1),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Icon(
                  AtchaIcons.quote,
                  size: AtchaIcons.sizeSmall,
                  color: colors.textTertiary,
                ),
              ),
              const SizedBox(width: AtchaSpace.sm),
              Expanded(
                child: TextField(
                  key: const ValueKey('answer-note-field'),
                  controller: _controller,
                  focusNode: _focus,
                  enabled: widget.enabled,
                  minLines: 1,
                  maxLines: 4,
                  maxLength: answerNoteMaxLength,
                  buildCounter: (
                    _, {
                    required currentLength,
                    required isFocused,
                    maxLength,
                  }) => null,
                  keyboardType: TextInputType.text,
                  textInputAction: TextInputAction.done,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (v) {
                    widget.onChanged(v.trim());
                    setState(() {});
                  },
                  onSubmitted: (_) => _send(),
                  cursorColor: colors.textPrimary,
                  style: type.callout.copyWith(color: colors.textPrimary),
                  decoration: InputDecoration(
                    isDense: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    hintText: l10n.noteAdd,
                    hintStyle: type.callout.copyWith(
                      color: colors.textTertiary,
                    ),
                  ),
                ),
              ),
              AnimatedSwitcher(
                duration: context.motion.fast,
                child: dirty
                    ? AtchaIconButton(
                        key: const ValueKey('answer-note-save'),
                        icon: AtchaIcons.checkFill,
                        semanticLabel: l10n.commonSave,
                        style: AtchaIconButtonStyle.glass,
                        onPressed: _send,
                      )
                    : SizedBox(
                        key: const ValueKey('answer-note-idle'),
                        width: AtchaSpace.x2l,
                        height: AtchaSpace.x2l,
                        child: hasText
                            ? Icon(
                                AtchaIcons.check,
                                size: AtchaIcons.sizeSmall,
                                color: colors.sage,
                              )
                            : null,
                      ),
              ),
            ],
          ),
        ),
        if (focused || hasText) ...[
          const SizedBox(height: AtchaSpace.xs),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.xs),
            child: Row(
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
                    style: type.footnote.copyWith(color: colors.textTertiary),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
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

/// The card's own conversation line under a revealed item (1.2 Neşter II:
/// every Hangi Bayrak? card has one). An invitation, never a task: it turns
/// the two answers toward "us".
class TalkLine extends StatelessWidget {
  const TalkLine({super.key, required this.text, this.onGlass = false});

  final String text;

  /// Sits on the wine world (under a card), not on paper.
  final bool onGlass;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = onGlass ? colors.textSecondary : context.inkSecondary;
    final body = onGlass ? colors.textPrimary : context.ink;
    return Padding(
      padding: const EdgeInsets.only(top: AtchaSpace.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(AtchaIcons.talk, size: 15, color: accent),
          ),
          const SizedBox(width: AtchaSpace.sm),
          Expanded(
            child: Text(
              text,
              style: context.type.subhead.copyWith(
                color: body,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
