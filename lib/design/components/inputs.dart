import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../icons.dart';
import '../theme.dart';
import '../tokens.dart';
import 'pressable.dart';

/// Quiet filled shell shared by text inputs: `surface.secondary`, radius md,
/// a `border.strong` hairline on focus, `error` with icon + text on error.
class _FieldShell extends StatefulWidget {
  const _FieldShell({
    required this.focusNode,
    required this.child,
    this.label,
    this.error,
    this.footer,
    this.enabled = true,
  });

  final FocusNode focusNode;
  final Widget child;
  final String? label;
  final String? error;
  final Widget? footer;
  final bool enabled;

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
    final focused = widget.focusNode.hasFocus;
    final hasError = widget.error != null;
    final borderColor = hasError
        ? colors.error
        : (focused ? colors.borderStrong : colors.surfaceSecondary);

    return Opacity(
      opacity: widget.enabled ? 1 : 0.38,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.label != null) ...[
            Text(
              widget.label!,
              style: type.bodySmall.copyWith(color: colors.textSecondary),
            ),
            const SizedBox(height: AtchaSpace.sm),
          ],
          AnimatedContainer(
            duration: context.motion.fast,
            padding: const EdgeInsets.symmetric(
              horizontal: AtchaSpace.lg,
              vertical: AtchaSpace.md,
            ),
            constraints: const BoxConstraints(
              minHeight: AtchaSpace.buttonHeight,
            ),
            decoration: BoxDecoration(
              color: colors.surfaceSecondary,
              borderRadius: AtchaRadius.mdAll,
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                widget.child,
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
                      size: AtchaIcons.scaled(context, 14),
                      color: colors.error,
                    ),
                  ),
                  const SizedBox(width: AtchaSpace.sm),
                  Expanded(
                    child: Text(
                      widget.error!,
                      style: type.caption.copyWith(color: colors.error),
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
    hintStyle: type.body.copyWith(color: context.colors.textTertiary),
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

/// Single-line text input.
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

  @override
  State<AtchaTextField> createState() => _AtchaTextFieldState();
}

class _AtchaTextFieldState extends State<AtchaTextField>
    with _OwnedFocus<AtchaTextField> {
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
        inputFormatters: [
          if (widget.maxLength != null)
            LengthLimitingTextInputFormatter(widget.maxLength),
        ],
        style: type.body.copyWith(color: colors.textPrimary),
        decoration: atchaBareInputDecoration(context, hint: widget.hint),
      ),
    );
  }
}

/// Multi-line answer composer: grows with its content, counts characters.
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
                  .copyWith(
                    color: near ? colors.textPrimary : colors.textTertiary,
                  ),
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
        inputFormatters: [LengthLimitingTextInputFormatter(widget.maxLength)],
        style: type.body.copyWith(color: colors.textPrimary),
        decoration: atchaBareInputDecoration(context, hint: widget.hint),
      ),
    );
  }
}

/// Full-width selectable row with a radio-like indicator. 56 dp minimum.
class ChoiceOption extends StatelessWidget {
  const ChoiceOption({
    super.key,
    required this.label,
    required this.selected,
    required this.onPressed,
    this.detail,
  });

  final String label;
  final bool selected;
  final VoidCallback? onPressed;

  /// Optional quiet line under the label.
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final motion = context.motion;
    return AtchaPressable(
      onPressed: onPressed,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      selectionHaptic: true,
      semanticLabel: detail == null ? label : '$label. $detail',
      excludeChildSemantics: true,
      minSize: const Size(double.infinity, AtchaSpace.buttonHeight),
      builder: (context, state) => AnimatedOpacity(
        duration: motion.fast,
        opacity: state.enabled ? 1 : 0.38,
        child: AnimatedContainer(
          duration: motion.fast,
          curve: motion.fastCurve,
          constraints: const BoxConstraints(minHeight: AtchaSpace.buttonHeight),
          padding: const EdgeInsets.symmetric(
            horizontal: AtchaSpace.lg,
            vertical: AtchaSpace.md,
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
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: (selected ? type.bodyStrong : type.body).copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    if (detail != null)
                      Text(
                        detail!,
                        style: type.bodySmall.copyWith(
                          color: colors.textTertiary,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AtchaSpace.lg),
              _RadioMark(selected: selected),
            ],
          ),
        ),
      ),
    );
  }
}

class _RadioMark extends StatelessWidget {
  const _RadioMark({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final motion = context.motion;
    return AnimatedContainer(
      duration: motion.fast,
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? colors.surfaceInverse : null,
        border: Border.all(
          color: selected ? colors.surfaceInverse : colors.textTertiary,
          width: 1.5,
        ),
      ),
      alignment: Alignment.center,
      child: AnimatedScale(
        duration: motion.fast,
        scale: selected ? 1 : 0,
        child: Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.textOnInverse,
          ),
        ),
      ),
    );
  }
}

/// 1–[steps] scale with large circular targets and end labels.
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
    final labelStyle = type.caption.copyWith(color: colors.textTertiary);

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
                  return AnimatedContainer(
                    duration: motion.fast,
                    width: 52,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected
                          ? colors.surfaceInverse
                          : (state.highlighted ? colors.pressOverlay : null),
                      border: Border.all(
                        color: selected
                            ? colors.surfaceInverse
                            : colors.borderSubtle,
                      ),
                    ),
                    child: Text(
                      '$i',
                      textScaler: TextScaler.noScaling,
                      style: type.quote.copyWith(
                        color: selected
                            ? colors.textOnInverse
                            : colors.textPrimary,
                        height: 1,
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
