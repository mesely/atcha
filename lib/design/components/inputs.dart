import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../icons.dart';
import '../theme.dart';
import '../tokens.dart';
import 'pressable.dart';
import 'selection.dart';
import 'surfaces.dart';

/// Shell shared by text inputs: a faint veil with a hairline edge; on
/// focus the edge brightens and a soft halo appears; on error a terracotta
/// edge plus an icon and a line of text. Paper-aware: on a paper card the
/// veil and edges switch to the wine ink.
class _FieldShell extends StatefulWidget {
  const _FieldShell({
    required this.focusNode,
    required this.child,
    this.label,
    this.error,
    this.footer,
    this.enabled = true,
    this.leading,
  });

  final FocusNode focusNode;
  final Widget child;
  final String? label;
  final String? error;
  final Widget? footer;
  final bool enabled;
  final IconData? leading;

  @override
  State<_FieldShell> createState() => _FieldShellState();
}

class _FieldShellState extends State<_FieldShell> {
  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(_FieldShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode.removeListener(_onFocus);
      widget.focusNode.addListener(_onFocus);
    }
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocus);
    super.dispose();
  }

  void _onFocus() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final onPaper = context.onPaper;
    final ink = context.ink;
    final focused = widget.focusNode.hasFocus;
    final hasError = widget.error != null;
    final danger = onPaper ? colors.roseDeep : colors.error;
    final borderColor = hasError
        ? danger
        : focused
        ? ink.withValues(alpha: onPaper ? 0.55 : 0.6)
        : (onPaper
              ? colors.paperBorder.withValues(alpha: 0.14)
              : colors.glassBorder);

    return Opacity(
      opacity: widget.enabled ? 1 : 0.45,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.label != null) ...[
            Text(
              widget.label!,
              style: type.subhead.copyWith(
                color: context.inkSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: AtchaSpace.sm),
          ],
          AnimatedContainer(
            duration: context.motion.fast,
            padding: const EdgeInsets.symmetric(
              horizontal: AtchaSpace.lg,
              vertical: AtchaSpace.md + 2,
            ),
            constraints: const BoxConstraints(
              minHeight: AtchaSpace.buttonHeight,
            ),
            decoration: BoxDecoration(
              color: ink.withValues(
                alpha: onPaper
                    ? (focused ? 0.06 : 0.045)
                    : (focused ? 0.1 : 0.065),
              ),
              borderRadius: AtchaRadius.mdAll,
              border: Border.all(color: borderColor),
              boxShadow: focused && !hasError
                  ? [
                      BoxShadow(
                        color: ink.withValues(alpha: 0.08),
                        spreadRadius: 4,
                      ),
                    ]
                  : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.leading == null)
                  widget.child
                else
                  Row(
                    children: [
                      Icon(
                        widget.leading,
                        size: AtchaIcons.scaled(context, 20),
                        color: context.inkTertiary,
                      ),
                      const SizedBox(width: AtchaSpace.md),
                      Expanded(child: widget.child),
                    ],
                  ),
                if (widget.footer != null) ...[
                  const SizedBox(height: AtchaSpace.sm),
                  widget.footer!,
                ],
              ],
            ),
          ),
          if (hasError) ...[
            const SizedBox(height: AtchaSpace.sm),
            Semantics(
              liveRegion: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Icon(
                      AtchaIcons.failed,
                      size: AtchaIcons.scaled(context, 15),
                      color: danger,
                    ),
                  ),
                  const SizedBox(width: AtchaSpace.sm),
                  Expanded(
                    child: Text(
                      widget.error!,
                      style: type.footnote.copyWith(color: danger),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Decoration for a [TextField] that sits inside a shell drawing its own
/// fill and outline (`AtchaTextField`, `AtchaTextArea`, code slots).
///
/// `InputDecoration.collapsed` is not enough: it only clears `border`, so
/// the theme's `focusedBorder`/`errorBorder` and fill still apply and a
/// second outline appears inside the shell on focus. Every border is set
/// explicitly here, and the fill is off.
InputDecoration atchaBareInputDecoration(BuildContext context, {String? hint}) {
  final type = context.type;
  return InputDecoration(
    isCollapsed: true,
    isDense: true,
    filled: false,
    contentPadding: EdgeInsets.zero,
    hintText: hint,
    hintStyle: type.body.copyWith(color: context.inkTertiary),
    border: InputBorder.none,
    enabledBorder: InputBorder.none,
    focusedBorder: InputBorder.none,
    disabledBorder: InputBorder.none,
    errorBorder: InputBorder.none,
    focusedErrorBorder: InputBorder.none,
    counterText: '',
  );
}

/// Owns a [FocusNode] when the caller doesn't pass one.
mixin _OwnedFocus<T extends StatefulWidget> on State<T> {
  FocusNode? get externalFocusNode;
  FocusNode? _owned;

  FocusNode get focusNode => externalFocusNode ?? (_owned ??= FocusNode());

  @override
  void dispose() {
    _owned?.dispose();
    super.dispose();
  }
}

/// Single-line text input, on wine or on paper.
class AtchaTextField extends StatefulWidget {
  const AtchaTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hint,
    this.error,
    this.enabled = true,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.maxLength,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.leading,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? label;
  final String? hint;
  final String? error;
  final bool enabled;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;

  /// A leading glyph inside the field (search, mail).
  final IconData? leading;

  @override
  State<AtchaTextField> createState() => _AtchaTextFieldState();
}

class _AtchaTextFieldState extends State<AtchaTextField>
    with _OwnedFocus<AtchaTextField> {
  @override
  FocusNode? get externalFocusNode => widget.focusNode;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final colors = context.colors;
    return _FieldShell(
      focusNode: focusNode,
      label: widget.label,
      error: widget.error,
      enabled: widget.enabled,
      leading: widget.leading,
      child: TextField(
        controller: widget.controller,
        focusNode: focusNode,
        enabled: widget.enabled,
        obscureText: widget.obscureText,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        textCapitalization: widget.textCapitalization,
        autofillHints: widget.autofillHints,
        autofocus: widget.autofocus,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        cursorColor: context.onPaper ? colors.roseDeep : colors.rose,
        inputFormatters: [
          if (widget.maxLength != null)
            LengthLimitingTextInputFormatter(widget.maxLength),
        ],
        style: type.body.copyWith(color: context.ink),
        decoration: atchaBareInputDecoration(context, hint: widget.hint),
      ),
    );
  }
}

/// Multi-line composer: grows with its content, counts characters. On
/// wine or on paper.
class AtchaTextArea extends StatefulWidget {
  const AtchaTextArea({
    super.key,
    required this.controller,
    required this.maxLength,
    this.focusNode,
    this.label,
    this.hint,
    this.error,
    this.enabled = true,
    this.minLines = 4,
    this.onChanged,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final int maxLength;
  final FocusNode? focusNode;
  final String? label;
  final String? hint;
  final String? error;
  final bool enabled;
  final int minLines;
  final ValueChanged<String>? onChanged;
  final bool autofocus;

  @override
  State<AtchaTextArea> createState() => _AtchaTextAreaState();
}

class _AtchaTextAreaState extends State<AtchaTextArea>
    with _OwnedFocus<AtchaTextArea> {
  @override
  FocusNode? get externalFocusNode => widget.focusNode;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return _FieldShell(
      focusNode: focusNode,
      label: widget.label,
      error: widget.error,
      enabled: widget.enabled,
      footer: ValueListenableBuilder<TextEditingValue>(
        valueListenable: widget.controller,
        builder: (context, value, _) {
          final count = value.text.characters.length;
          final remaining = widget.maxLength - count;
          final near = count >= widget.maxLength * 0.9;
          return Semantics(
            label: context.l10n.charactersRemaining(
              remaining.clamp(0, widget.maxLength),
            ),
            excludeSemantics: true,
            child: Text(
              '$count / ${widget.maxLength}',
              textAlign: TextAlign.end,
              style: type
                  .tabular(type.caption)
                  .copyWith(color: near ? context.ink : context.inkTertiary),
            ),
          );
        },
      ),
      child: TextField(
        controller: widget.controller,
        focusNode: focusNode,
        enabled: widget.enabled,
        autofocus: widget.autofocus,
        minLines: widget.minLines,
        maxLines: null,
        keyboardType: TextInputType.multiline,
        textCapitalization: TextCapitalization.sentences,
        onChanged: widget.onChanged,
        cursorColor: context.onPaper ? colors.roseDeep : colors.rose,
        inputFormatters: [LengthLimitingTextInputFormatter(widget.maxLength)],
        style: type.body.copyWith(color: context.ink),
        decoration: atchaBareInputDecoration(context, hint: widget.hint),
      ),
    );
  }
}

/// One-time code entry: [length] boxes over one hidden field, so typing,
/// deleting, pasting and SMS autofill all work as in a normal field.
///
/// The active box brightens; filled boxes show the character in the code
/// face (tabular, slashed zero). [error] shakes nothing: it tints the boxes
/// terracotta and says what happened underneath.
class AtchaCodeField extends StatefulWidget {
  const AtchaCodeField({
    super.key,
    this.length = 6,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onCompleted,
    this.error,
    this.autofocus = false,
    this.enabled = true,
    this.keyboardType = TextInputType.number,
    this.semanticLabel,
  });

  final int length;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;

  /// Called once every box is filled.
  final ValueChanged<String>? onCompleted;
  final String? error;
  final bool autofocus;
  final bool enabled;
  final TextInputType keyboardType;
  final String? semanticLabel;

  @override
  State<AtchaCodeField> createState() => _AtchaCodeFieldState();
}

class _AtchaCodeFieldState extends State<AtchaCodeField>
    with _OwnedFocus<AtchaCodeField> {
  TextEditingController? _ownedController;

  TextEditingController get _controller =>
      widget.controller ?? (_ownedController ??= TextEditingController());

  @override
  FocusNode? get externalFocusNode => widget.focusNode;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_changed);
    focusNode.addListener(_changed);
  }

  @override
  void dispose() {
    _controller.removeListener(_changed);
    focusNode.removeListener(_changed);
    _ownedController?.dispose();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final onPaper = context.onPaper;
    final ink = context.ink;
    final text = _controller.text;
    final focused = focusNode.hasFocus;
    final danger = onPaper ? colors.roseDeep : colors.error;
    final hasError = widget.error != null;

    final field = Opacity(
      opacity: 0,
      child: TextField(
        controller: _controller,
        focusNode: focusNode,
        enabled: widget.enabled,
        autofocus: widget.autofocus,
        keyboardType: widget.keyboardType,
        autofillHints: const [AutofillHints.oneTimeCode],
        showCursor: false,
        enableInteractiveSelection: false,
        inputFormatters: [LengthLimitingTextInputFormatter(widget.length)],
        onChanged: (v) {
          widget.onChanged?.call(v);
          if (v.length == widget.length) widget.onCompleted?.call(v);
        },
        decoration: atchaBareInputDecoration(context),
        style: const TextStyle(color: Colors.transparent),
      ),
    );

    final boxes = LayoutBuilder(
      builder: (context, constraints) {
        const gap = AtchaSpace.sm;
        final width =
            ((constraints.maxWidth - gap * (widget.length - 1)) / widget.length)
                .clamp(36.0, 56.0);
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < widget.length; i++) ...[
              if (i > 0) const SizedBox(width: gap),
              _CodeBox(
                width: width,
                char: i < text.length ? text[i] : null,
                active:
                    focused &&
                    (i == text.length ||
                        (i == widget.length - 1 &&
                            text.length == widget.length)),
                error: hasError,
                ink: ink,
                danger: danger,
                onPaper: onPaper,
                style: type.code,
              ),
            ],
          ],
        );
      },
    );

    return Opacity(
      opacity: widget.enabled ? 1 : 0.45,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            label: widget.semanticLabel,
            value: text,
            textField: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.enabled ? focusNode.requestFocus : null,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  ExcludeSemantics(child: boxes),
                  Positioned.fill(child: field),
                ],
              ),
            ),
          ),
          if (hasError) ...[
            const SizedBox(height: AtchaSpace.md),
            Semantics(
              liveRegion: true,
              child: Text(
                widget.error!,
                textAlign: TextAlign.center,
                style: type.footnote.copyWith(color: danger),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CodeBox extends StatelessWidget {
  const _CodeBox({
    required this.width,
    required this.char,
    required this.active,
    required this.error,
    required this.ink,
    required this.danger,
    required this.onPaper,
    required this.style,
  });

  final double width;
  final String? char;
  final bool active;
  final bool error;
  final Color ink;
  final Color danger;
  final bool onPaper;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final border = error
        ? danger
        : active
        ? ink.withValues(alpha: 0.7)
        : (onPaper
              ? colors.paperBorder.withValues(alpha: 0.14)
              : colors.glassBorder);
    return AnimatedContainer(
      duration: context.motion.fast,
      width: width,
      height: width * 1.22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: ink.withValues(alpha: char != null || active ? 0.1 : 0.055),
        borderRadius: BorderRadius.circular(width * 0.28),
        border: Border.all(color: border, width: active ? 1.5 : 1),
      ),
      child: char != null
          ? Text(
              char!,
              textScaler: TextScaler.noScaling,
              style: style.copyWith(
                color: error ? danger : ink,
                letterSpacing: 0,
                fontSize: width * 0.52,
                height: 1,
              ),
            )
          : active
          ? Container(
              width: 2,
              height: width * 0.5,
              decoration: BoxDecoration(
                color: onPaper ? colors.roseDeep : colors.rose,
                borderRadius: AtchaRadius.pillAll,
              ),
            )
          : null,
    );
  }
}

/// Full-width selectable answer row (legacy API; renders an
/// [AnswerOptionTile]).
class ChoiceOption extends StatelessWidget {
  const ChoiceOption({
    super.key,
    required this.label,
    required this.selected,
    required this.onPressed,
    this.detail,
    this.leading,
  });

  final String label;
  final bool selected;
  final VoidCallback? onPressed;

  /// Optional quiet line under the label.
  final String? detail;
  final Widget? leading;

  @override
  Widget build(BuildContext context) => AnswerOptionTile(
    label: label,
    selected: selected,
    onPressed: onPressed,
    detail: detail,
    leading: leading,
  );
}

/// 1–[steps] scale with large circular targets and end labels. The chosen
/// step becomes an ivory coin with a spring.
class ScalePicker extends StatelessWidget {
  const ScalePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.minLabel,
    required this.maxLabel,
    this.steps = 5,
  });

  final int? value;
  final ValueChanged<int>? onChanged;
  final String minLabel;
  final String maxLabel;
  final int steps;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final motion = context.motion;
    final l10n = context.l10n;
    final onPaper = context.onPaper;
    final ink = context.ink;
    final labelStyle = type.caption.copyWith(color: context.inkTertiary);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 1; i <= steps; i++)
              AtchaPressable(
                onPressed: onChanged == null ? null : () => onChanged!(i),
                selected: value == i,
                inMutuallyExclusiveGroup: true,
                selectionHaptic: true,
                borderRadius: AtchaRadius.pillAll,
                semanticLabel: [
                  l10n.scaleValueLabel(i, steps),
                  if (i == 1) minLabel,
                  if (i == steps) maxLabel,
                ].join(', '),
                excludeChildSemantics: true,
                builder: (context, state) {
                  final selected = value == i;
                  final fill = onPaper ? colors.wine900 : colors.paperHighlight;
                  return AnimatedScale(
                    duration: motion.slow,
                    curve: motion.snapCurve,
                    scale: selected ? 1.08 : 1,
                    child: AnimatedContainer(
                      duration: motion.base,
                      curve: motion.curve,
                      width: 52,
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected
                            ? fill
                            : ink.withValues(
                                alpha: state.highlighted ? 0.12 : 0.06,
                              ),
                        border: Border.all(
                          color: selected
                              ? fill
                              : (onPaper
                                    ? colors.paperBorder
                                    : colors.glassBorder),
                        ),
                      ),
                      child: Text(
                        '$i',
                        textScaler: TextScaler.noScaling,
                        style: type.title3.copyWith(
                          color: selected
                              ? (onPaper
                                    ? colors.paperHighlight
                                    : colors.wine900)
                              : ink,
                          height: 1,
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
        const SizedBox(height: AtchaSpace.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ExcludeSemantics(child: Text(minLabel, style: labelStyle)),
            ),
            const SizedBox(width: AtchaSpace.lg),
            Expanded(
              child: ExcludeSemantics(
                child: Text(
                  maxLabel,
                  style: labelStyle,
                  textAlign: TextAlign.end,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
