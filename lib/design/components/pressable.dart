import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';
import '../tokens.dart';

/// Interaction state handed to [AtchaPressable.builder].
@immutable
class AtchaPressState {
  const AtchaPressState({
    required this.pressed,
    required this.focused,
    required this.hovered,
    required this.enabled,
  });

  final bool pressed;
  final bool focused;
  final bool hovered;
  final bool enabled;

  /// Pressed or hovered: the moment a tint should show.
  bool get highlighted => enabled && (pressed || hovered);
}

/// The single tap primitive behind every ATCHA control.
///
/// No ink: a press scales the control to 0.98 within `fast` and the builder
/// tints it. Keyboard focus draws a `border.strong` ring. Enter/Space
/// activate. Semantics and the 48 dp minimum target are handled here so no
/// control can forget them.
class AtchaPressable extends StatefulWidget {
  const AtchaPressable({
    super.key,
    required this.onPressed,
    required this.builder,
    this.semanticLabel,
    this.semanticValue,
    this.semanticHint,
    this.excludeChildSemantics = false,
    this.selected,
    this.toggled,
    this.inMutuallyExclusiveGroup = false,
    this.borderRadius = AtchaRadius.mdAll,
    this.focusNode,
    this.autofocus = false,
    this.scaleOnPress = true,
    this.minSize = const Size.square(AtchaSpace.minTarget),
    this.selectionHaptic = false,
  });

  /// Null disables the control.
  final VoidCallback? onPressed;
  final Widget Function(BuildContext context, AtchaPressState state) builder;
  final String? semanticLabel;
  final String? semanticValue;
  final String? semanticHint;

  /// Replace the children's semantics with [semanticLabel].
  final bool excludeChildSemantics;
  final bool? selected;
  final bool? toggled;
  final bool inMutuallyExclusiveGroup;

  /// Shape of the focus ring.
  final BorderRadius borderRadius;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool scaleOnPress;
  final Size minSize;

  /// Emit a light selection tick on press (choices, reactions, toggles).
  final bool selectionHaptic;

  @override
  State<AtchaPressable> createState() => _AtchaPressableState();
}

class _AtchaPressableState extends State<AtchaPressable> {
  bool _pressed = false;
  bool _focused = false;
  bool _hovered = false;

  bool get _enabled => widget.onPressed != null;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  void _activate() {
    if (!_enabled) return;
    if (widget.selectionHaptic) HapticFeedback.selectionClick();
    widget.onPressed!();
  }

  @override
  void didUpdateWidget(AtchaPressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled) {
      _pressed = false;
      _hovered = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    final colors = context.colors;
    final state = AtchaPressState(
      pressed: _pressed,
      focused: _focused,
      hovered: _hovered,
      enabled: _enabled,
    );

    Widget child = widget.builder(context, state);

    // A ring 3 dp outside the control, so it never merges with an outline.
    // The Stack is always present so focusing doesn't rebuild the subtree.
    const gap = 3.0;
    final r = widget.borderRadius;
    child = Stack(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: [
        child,
        if (_focused && _enabled)
          Positioned(
            left: -gap - 2,
            top: -gap - 2,
            right: -gap - 2,
            bottom: -gap - 2,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: r == BorderRadius.zero
                      ? r
                      : r + BorderRadius.circular(gap + 2),
                  border: Border.all(color: colors.borderStrong, width: 2),
                ),
              ),
            ),
          ),
      ],
    );

    if (widget.scaleOnPress) {
      child = AnimatedScale(
        scale: _pressed ? motion.pressScale : 1,
        duration: motion.fast,
        curve: motion.fastCurve,
        child: child,
      );
    }

    child = ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: widget.minSize.width,
        minHeight: widget.minSize.height,
      ),
      child: child,
    );

    // One semantics node per control: the outer container collects both the
    // Focus widget's focus action and the label/tap annotations below it.
    return Semantics(
      container: true,
      child: FocusableActionDetector(
        enabled: _enabled,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        mouseCursor: _enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        onShowHoverHighlight: (v) => setState(() => _hovered = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _activate();
              return null;
            },
          ),
        },
        child: Semantics(
          button: widget.toggled == null,
          enabled: _enabled,
          selected: widget.selected,
          toggled: widget.toggled,
          inMutuallyExclusiveGroup: widget.inMutuallyExclusiveGroup,
          label: widget.semanticLabel,
          value: widget.semanticValue,
          hint: widget.semanticHint,
          excludeSemantics: widget.excludeChildSemantics,
          onTap: _enabled ? _activate : null,
          // Pressed state comes from the raw pointer so feedback starts on
          // touch-down, not after the tap recognizer's 100 ms press timeout.
          // A scroll or drag that steals the gesture cancels it.
          child: Listener(
            onPointerDown: _enabled ? (_) => _setPressed(true) : null,
            onPointerUp: (_) => _setPressed(false),
            onPointerCancel: (_) => _setPressed(false),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTapCancel: () => _setPressed(false),
              onTap: _enabled ? _activate : null,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
