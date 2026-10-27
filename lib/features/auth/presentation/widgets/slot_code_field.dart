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

  /// Tallest a slot gets: roomy enough for the glyph at 1.3× text.
  static const double slotHeight = 56;

  /// Narrow slots (8 on a small phone) stay at least this tall.
  static const double minSlotHeight = 52;

  /// Height to width of a slot.
  static const double slotAspect = 1.25;

  /// The glyph grows with the user's text size up to here; the slots are a
  /// fixed grid.
  static const double maxGlyphScale = 1.3;

  /// Outline of the slot that takes the next character (as a selected
  /// `ChoiceOption`).
  static const double activeStroke = 1.6;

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
    final at = context.at;
    final motion = context.motion;
    final ink = at.ink;
    final text = widget.controller.text;
    final focused = _focus.hasFocus;
    final hasError = widget.error != null;
    final active = text.length.clamp(0, widget.length - 1);
    const danger = AtField.errorOnPaper;

    Widget slot(int i, double height) {
      final char = i < text.length ? text[i] : '';
      final isActive = focused && widget.enabled && i == active;
      final border = hasError
          ? danger.withValues(alpha: 0.85)
          : isActive
          ? ink.withValues(alpha: 0.55)
          : Colors.transparent;
      return AnimatedContainer(
        duration: motion.fast,
        curve: motion.fastCurve,
        height: height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: ink.withValues(
            alpha: char.isNotEmpty || isActive ? 0.1 : 0.06,
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: border,
            width: isActive || hasError ? SlotCodeField.activeStroke : 0,
          ),
        ),
        child: AnimatedSwitcher(
          duration: motion.fast,
          switchInCurve: motion.snapCurve,
          transitionBuilder: (child, animation) => ScaleTransition(
            scale: Tween(
              begin: motion.reduced ? 1.0 : 0.6,
              end: 1.0,
            ).animate(animation),
            child: FadeTransition(opacity: animation, child: child),
          ),
          child: char.isEmpty
              ? (isActive
                    ? _Caret(key: const ValueKey('caret'), color: ink)
                    : const SizedBox.shrink())
              : Text(
                  char,
                  key: ValueKey('$i$char'),
                  textScaler: MediaQuery.textScalerOf(context)
                      .clamp(maxScaleFactor: SlotCodeField.maxGlyphScale),
                  style: AtType.h3.copyWith(
                    color: hasError ? danger : ink,
                    fontSize: 24,
                    height: 1,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
        ),
      );
    }

    final group = widget.groupSize;
    final groups = group == null ? 1 : (widget.length / group).ceil();
    final gaps = widget.length - groups;
    final slotsRow = LayoutBuilder(
      builder: (context, constraints) {
        final slotWidth =
            (constraints.maxWidth - gaps * 6 - (groups - 1) * 14) /
            widget.length;
        final height = (slotWidth * SlotCodeField.slotAspect).clamp(
          SlotCodeField.minSlotHeight,
          SlotCodeField.slotHeight,
        );
        final slots = <Widget>[];
        for (var i = 0; i < widget.length; i++) {
          if (i > 0) {
            final groupBreak = group != null && i % group == 0;
            slots.add(
              groupBreak
                  ? SizedBox(
                      width: 14,
                      child: Center(
                        child: Container(
                          width: 6,
                          height: 2,
                          decoration: BoxDecoration(
                            color: ink.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(1),
                          ),
                        ),
                      ),
                    )
                  : const SizedBox(width: 6),
            );
          }
          slots.add(Expanded(child: slot(i, height)));
        }
        return SizedBox(
          height: height,
          child: Row(children: slots),
        );
      },
    );

    return Opacity(
      opacity: widget.enabled ? 1 : SlotCodeField.disabledOpacity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            children: [
              ExcludeSemantics(child: slotsRow),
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
                      style: AtType.body.copyWith(color: Colors.transparent),
                      decoration: atchaBareInputDecoration(context),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (hasError) ...[
            const SizedBox(height: 12),
            PaperNote(widget.error!, problem: true),
          ],
        ],
      ),
    );
  }
}

/// A static caret in the active slot: no blinking, nothing perpetual.
class _Caret extends StatelessWidget {
  const _Caret({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 2,
    height: 24,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(1),
    ),
  );
}
