import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../motion.dart';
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
/// No ink. A press sinks the control to [pressScale] within ~110 ms of
/// touch-down; on release it springs back with a hint of bounce
/// ([AtchaPressScale]). The builder tints it. Keyboard focus draws a ring
/// 3 dp outside the control. Enter/Space activate. Semantics and the 48 dp
/// minimum target are handled here so no control can forget them.
///
/// [haptic] plays on activation: [AtchaHaptic.selection] for choices,
/// toggles and reactions; none for plain buttons (screens add a light
/// impact on submit themselves).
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
    this.pressScale,
    this.minSize = const Size.square(AtchaSpace.minTarget),
    this.selectionHaptic = false,
    this.haptic = AtchaHaptic.none,
    this.focusRingColor,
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

  /// Overrides the press scale ([AtchaMotion.pressScale]; large surfaces
  /// pass [AtchaMotion.pressScaleSubtle]).
  final double? pressScale;
  final Size minSize;

  /// Shorthand for `haptic: AtchaHaptic.selection`.
  final bool selectionHaptic;

  /// Haptic played on activation.
  final AtchaHaptic haptic;

  /// Focus ring color; defaults to `border.strong` (ivory). Pass the paper
  /// ink when the control sits on paper.
  final Color? focusRingColor;

  @override
  State<AtchaPressable> createState() => _AtchaPressableState();
}

class _AtchaPressableState extends State<AtchaPressable> {
  bool _pressed = false;
  bool _focused = false;
  bool _hovered = false;

  bool get _enabled => widget.onPressed != null;

  void _setPressed(bool value) {
    // A gesture can end after the control left the tree (a page of a
    // PageView disposed mid-swipe cancels the tap that started on it).
    if (mounted && _pressed != value) setState(() => _pressed = value);
  }

  void _activate() {
    if (!_enabled) return;
    final haptic = widget.selectionHaptic
        ? AtchaHaptic.selection
        : widget.haptic;
    haptic.play();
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
                  border: Border.all(
                    color: widget.focusRingColor ?? colors.borderStrong,
                    width: 2,
                  ),
                ),
              ),
            ),
          ),
      ],
    );

    if (widget.scaleOnPress) {
      child = AtchaPressScale(
        scale: _pressed ? (widget.pressScale ?? motion.pressScale) : 1,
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

/// Animates its child's scale toward [scale]: sinking (a smaller target)
/// eases out in ~110 ms; returning to 1 runs [AtchaMotion.pressSpring], a
/// quick settle with a hint of bounce. Reduced motion: no scale at all.
class AtchaPressScale extends StatefulWidget {
  const AtchaPressScale({super.key, required this.scale, required this.child});

  /// Target scale.
  final double scale;
  final Widget child;

  @override
  State<AtchaPressScale> createState() => _AtchaPressScaleState();
}

class _AtchaPressScaleState extends State<AtchaPressScale>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController.unbounded(
    vsync: this,
    value: widget.scale,
  );

  @override
  void didUpdateWidget(AtchaPressScale oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scale == widget.scale) return;
    if (context.motion.reduced) {
      _c.value = 1;
      return;
    }
    if (widget.scale < _c.value) {
      _c.animateTo(
        widget.scale,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
      );
    } else {
      _c.animateWith(
        SpringSimulation(
          AtchaMotion.pressSpring,
          _c.value,
          widget.scale,
          _c.velocity,
          tolerance: const Tolerance(distance: 0.0005, velocity: 0.01),
        ),
      );
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ScaleTransition(scale: _c, child: widget.child);
}
