import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../design/design.dart';
import '../../../onboarding/presentation/widgets/flow_layout.dart';

/// A short code shown one character per slot: the 6-digit sign-in code and
/// the 8-character invite code.
///
/// One real [TextField] spans the slots (transparent text), so the platform
/// keeps everything users expect: one-time-code autofill, paste from a long
/// press, hardware keyboards and screen readers. The slots are only its
/// picture. Composed here because `AtchaTextField` has no slot layout or
/// input formatters.
class SlotCodeField extends StatefulWidget {
  const SlotCodeField({
    super.key,
    required this.controller,
    required this.length,
    required this.semanticLabel,
    this.focusNode,
    this.groupSize,
    this.keyboardType = TextInputType.text,
    this.inputFormatters = const [],
    this.autofillHints,
    this.textCapitalization = TextCapitalization.none,
    this.error,
    this.enabled = true,
    this.autofocus = false,
    this.onChanged,
    this.onCompleted,
  });

  final TextEditingController controller;
  final int length;
  final String semanticLabel;
  final FocusNode? focusNode;

  /// Adds a wider gap after every [groupSize] slots (`K7QM 2XAB`).
  final int? groupSize;
  final TextInputType keyboardType;
  final List<TextInputFormatter> inputFormatters;
  final Iterable<String>? autofillHints;
  final TextCapitalization textCapitalization;
  final String? error;
  final bool enabled;
  final bool autofocus;
  final ValueChanged<String>? onChanged;

  /// Called when the last slot fills.
  final ValueChanged<String>? onCompleted;

  /// Slot height: roomy enough for the serif glyph at 1.3× text.
  static const double slotHeight = AtchaSpace.x4l;

  /// The glyph grows with the user's text size up to here; the slots are a
  /// fixed grid.
  static const double maxGlyphScale = 1.3;

  /// Outline of the slot that takes the next character (as a selected
  /// `ChoiceOption`).
  static const double activeStroke = 1.5;

  /// Same dimming as a disabled `AtchaButton`.
  static const double disabledOpacity = 0.38;

  @override
  State<SlotCodeField> createState() => _SlotCodeFieldState();
}

class _SlotCodeFieldState extends State<SlotCodeField> {
  FocusNode? _ownedFocus;
  FocusNode get _focus => widget.focusNode ?? (_ownedFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_rebuild);
    widget.controller.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(SlotCodeField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_rebuild);
      widget.controller.addListener(_rebuild);
    }
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownedFocus)?.removeListener(_rebuild);
      _focus.addListener(_rebuild);
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_rebuild);
    widget.controller.removeListener(_rebuild);
    _ownedFocus?.dispose();
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  void _onChanged(String value) {
    widget.onChanged?.call(value);
    if (value.length == widget.length) widget.onCompleted?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final text = widget.controller.text;
    final focused = _focus.hasFocus;
    final hasError = widget.error != null;
    final active = text.length.clamp(0, widget.length - 1);

    Widget slot(int i) {
      final char = i < text.length ? text[i] : '';
      final isActive = focused && widget.enabled && i == active;
      final border = hasError
          ? colors.error
          : (isActive ? colors.borderStrong : colors.surfaceSecondary);
      return AnimatedContainer(
        duration: context.motion.fast,
        curve: context.motion.fastCurve,
        height: SlotCodeField.slotHeight,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colors.surfaceSecondary,
          borderRadius: AtchaRadius.smAll,
          border: Border.all(
            color: border,
            width: isActive ? SlotCodeField.activeStroke : AtchaSpace.hairline,
          ),
        ),
        child: char.isEmpty
            ? (isActive ? _Caret(color: colors.textPrimary) : null)
            : Text(
                char,
                textScaler: MediaQuery.textScalerOf(context)
                    .clamp(maxScaleFactor: SlotCodeField.maxGlyphScale),
                style: type
                    .tabular(type.headline)
                    .copyWith(color: colors.textPrimary, height: 1),
              ),
      );
    }

    final group = widget.groupSize;
    final slots = <Widget>[];
    for (var i = 0; i < widget.length; i++) {
      if (i > 0) {
        final groupBreak = group != null && i % group == 0;
        slots.add(SizedBox(width: groupBreak ? AtchaSpace.lg : AtchaSpace.sm));
      }
      slots.add(Expanded(child: slot(i)));
    }

    return Opacity(
      opacity: widget.enabled ? 1 : SlotCodeField.disabledOpacity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: SlotCodeField.slotHeight,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ExcludeSemantics(child: Row(children: slots)),
                ),
                Positioned.fill(
                  child: TextSelectionTheme(
                    data: const TextSelectionThemeData(
                      selectionColor: Colors.transparent,
                    ),
                    child: Semantics(
                      label: widget.semanticLabel,
                      child: TextField(
                        controller: widget.controller,
                        focusNode: _focus,
                        enabled: widget.enabled,
                        autofocus: widget.autofocus,
                        keyboardType: widget.keyboardType,
                        textCapitalization: widget.textCapitalization,
                        textInputAction: TextInputAction.done,
                        autofillHints: widget.autofillHints,
                        autocorrect: false,
                        enableSuggestions: false,
                        showCursor: false,
                        expands: true,
                        maxLines: null,
                        inputFormatters: [
                          ...widget.inputFormatters,
                          LengthLimitingTextInputFormatter(widget.length),
                        ],
                        onChanged: _onChanged,
                        style: type.body.copyWith(color: Colors.transparent),
                        // Every border spelled out: a collapsed decoration
                        // would still pick up the theme's focus outline.
                        decoration: const InputDecoration(
                          isCollapsed: true,
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          errorBorder: InputBorder.none,
                          focusedErrorBorder: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (hasError) ...[
            const SizedBox(height: AtchaSpace.md),
            FieldMessage(widget.error!),
          ],
        ],
      ),
    );
  }
}

/// A static caret in the active slot: no blinking, nothing perpetual.
class _Caret extends StatelessWidget {
  const _Caret({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: SlotCodeField.activeStroke,
    height: AtchaSpace.x2l,
    decoration: BoxDecoration(color: color, borderRadius: AtchaRadius.pillAll),
  );
}
