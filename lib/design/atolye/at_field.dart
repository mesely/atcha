import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'at_icon.dart';
import 'at_tokens.dart';
import 'at_type.dart';

/// The board's field: a recessed 6 % veil of ink with rounded corners
/// (`.row` with `padding:12px 14px; border-radius:14px` on the invite paper),
/// holding a real [TextField]. It sits on paper ([onPaper], the default) or on
/// the canvas.
///
/// A focused field draws a 1.6 pt line around itself; a problem is told in
/// words under it (icon and text, never colour alone) and announced.
class AtField extends StatelessWidget {
  const AtField({
    super.key,
    required this.controller,
    this.focusNode,
    this.hint,
    this.icon,
    this.trailing,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.inputFormatters,
    this.maxLength,
    this.maxLines = 1,
    this.minLines,
    this.obscureText = false,
    this.autocorrect = true,
    this.enabled = true,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
    this.error,
    this.semanticLabel,
    this.onPaper = true,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final String? hint;

  /// An [AtIcons] name before the text.
  final String? icon;

  /// After the text (a copy icon, a button).
  final Widget? trailing;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final int maxLines;
  final int? minLines;
  final bool obscureText;
  final bool autocorrect;
  final bool enabled;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// A problem with what was typed, in words.
  final String? error;
  final String? semanticLabel;
  final bool onPaper;

  /// A line of text on paper that must stay readable: the board's nar,
  /// darkened (4.7 : 1 on the paper).
  static const Color errorOnPaper = Color(0xFFB4345A);

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final text = onPaper ? at.ink : at.ivory;
    final soft = onPaper ? at.ink2 : at.ivory2;
    final faint = onPaper ? at.ink3 : at.ivory3;
    final problem = onPaper ? errorOnPaper : at.hue(AtHue.nar).deep;
    return _Focusable(
      focusNode: focusNode,
      builder: (context, focus, focused) {
        final lineColor = error != null
            ? problem
            : (focused ? text.withValues(alpha: .55) : Colors.transparent);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: onPaper
                    ? at.ink.withValues(alpha: .06)
                    : at.ivory.withValues(alpha: .08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: lineColor,
                  width: error != null || focused ? 1.6 : 0,
                ),
              ),
              child: Row(
                children: [
                  if (icon != null) ...[
                    AtIcon(icon!, size: 20, color: soft),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Semantics(
                      label: semanticLabel,
                      textField: true,
                      child: TextField(
                        controller: controller,
                        focusNode: focus,
                        enabled: enabled,
                        autofocus: autofocus,
                        keyboardType: keyboardType,
                        textInputAction: textInputAction,
                        textCapitalization: textCapitalization,
                        autofillHints: autofillHints,
                        inputFormatters: inputFormatters,
                        maxLength: maxLength,
                        maxLines: maxLines,
                        minLines: minLines,
                        obscureText: obscureText,
                        autocorrect: autocorrect,
                        enableSuggestions: autocorrect,
                        onChanged: onChanged,
                        onSubmitted: onSubmitted,
                        cursorColor: text,
                        style: AtType.body.copyWith(
                          color: text,
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                          height: 22 / 16,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          errorBorder: InputBorder.none,
                          counterText: '',
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 10,
                          ),
                          hintText: hint,
                          hintStyle: AtType.body.copyWith(
                            color: faint,
                            fontWeight: FontWeight.w400,
                            fontSize: 16,
                            height: 22 / 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 10),
                    trailing!,
                  ],
                ],
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 160),
              alignment: Alignment.topCenter,
              child: error == null
                  ? const SizedBox(width: double.infinity)
                  : Semantics(
                      liveRegion: true,
                      container: true,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 1),
                              child: AtIcon(
                                AtIcons.info,
                                size: 16,
                                color: problem,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                error!,
                                style: AtType.small.copyWith(color: problem),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}

/// Owns a focus node when none is given and tells its builder whether the
/// field has focus.
class _Focusable extends StatefulWidget {
  const _Focusable({required this.focusNode, required this.builder});

  final FocusNode? focusNode;
  final Widget Function(BuildContext, FocusNode, bool) builder;

  @override
  State<_Focusable> createState() => _FocusableState();
}

class _FocusableState extends State<_Focusable> {
  FocusNode? _own;
  FocusNode get _node => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _node.addListener(_changed);
  }

  @override
  void didUpdateWidget(_Focusable old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _own)?.removeListener(_changed);
      _node.addListener(_changed);
    }
  }

  @override
  void dispose() {
    _node.removeListener(_changed);
    _own?.dispose();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _node, _node.hasFocus);
}
