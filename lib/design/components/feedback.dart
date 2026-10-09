import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../art/atcha_state_motif.dart';
import '../icons.dart';
import '../theme.dart';
import '../tokens.dart';
import 'atcha_button.dart';
import 'motif.dart';
import 'pressable.dart';
import 'surfaces.dart';

/// Delivery state of something the user sent.
enum StatusKind { sending, sent, waiting, failed, offline }

/// One quiet line with an icon: never color alone. Paper-aware.
///
/// [detail] adds a second, secondary line under the label (aligned with the
/// label's text, not the icon): what went wrong after "Gönderilemedi".
class StatusLine extends StatelessWidget {
  const StatusLine({
    super.key,
    required this.kind,
    this.label,
    this.detail,
    this.onRetry,
  });

  final StatusKind kind;

  /// Overrides the default copy for [kind].
  final String? label;

  /// A second line explaining the state, e.g. the failure's message.
  final String? detail;

  /// Shown as an inline action when [kind] is [StatusKind.failed].
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final danger = context.onPaper ? colors.roseDeep : colors.error;
    final (IconData icon, String text, Color color) = switch (kind) {
      StatusKind.sending => (
        AtchaIcons.sending,
        l10n.statusSending,
        context.inkTertiary,
      ),
      StatusKind.sent => (
        AtchaIcons.sent,
        l10n.statusSent,
        context.inkTertiary,
      ),
      StatusKind.waiting => (
        AtchaIcons.waiting,
        l10n.statusWaiting,
        context.inkSecondary,
      ),
      StatusKind.failed => (AtchaIcons.failed, l10n.statusFailed, danger),
      StatusKind.offline => (
        AtchaIcons.offline,
        l10n.statusOffline,
        context.inkSecondary,
      ),
    };

    Widget glyph = Icon(
      icon,
      size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
      color: color,
    );
    if (kind == StatusKind.sending && !context.motion.reduced) {
      glyph = _Spin(child: glyph);
    }

    final iconSize = AtchaIcons.scaled(context, AtchaIcons.sizeSmall);
    final retry = kind == StatusKind.failed && onRetry != null;
    final labelText = Text(
      label ?? text,
      style: context.type.caption.copyWith(color: color),
    );
    // With a retry action the label and the action share a wrapping run:
    // at large text the action drops to the next line instead of squeezing
    // the label until it breaks mid-word.
    final line = Row(
      children: [
        glyph,
        const SizedBox(width: AtchaSpace.sm),
        Flexible(
          child: !retry
              ? labelText
              : Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AtchaSpace.xs,
                  children: [
                    labelText,
                    AtchaPressable(
                      onPressed: onRetry,
                      semanticLabel: l10n.commonRetry,
                      excludeChildSemantics: true,
                      borderRadius: AtchaRadius.smAll,
                      builder: (context, state) => Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AtchaSpace.sm,
                        ),
                        child: Center(
                          widthFactor: 1,
                          child: Text(
                            l10n.commonRetry,
                            style: context.type.caption.copyWith(
                              color: context.ink,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                              decorationColor: context.ink.withValues(
                                alpha: 0.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );

    return Semantics(
      liveRegion: true,
      child: detail == null
          ? line
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                line,
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: iconSize + AtchaSpace.sm,
                  ),
                  child: Text(
                    detail!,
                    style: context.type.caption.copyWith(
                      color: context.inkSecondary,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _Spin extends StatefulWidget {
  const _Spin({required this.child});

  final Widget child;

  @override
  State<_Spin> createState() => _SpinState();
}

class _SpinState extends State<_Spin> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      RotationTransition(turns: _c, child: widget.child);
}

/// Slim glass strip shown while the device is offline. Animates its own
/// height.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final motion = context.motion;
    return AnimatedSize(
      duration: motion.base,
      curve: motion.curve,
      alignment: Alignment.topCenter,
      child: !visible
          ? const SizedBox(width: double.infinity)
          : Semantics(
              liveRegion: true,
              container: true,
              child: GlassBar(
                edge: GlassEdge.bottom,
                padding: const EdgeInsets.symmetric(
                  horizontal: AtchaSpace.gutter,
                  vertical: AtchaSpace.md,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Icon(
                        AtchaIcons.offline,
                        size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: AtchaSpace.md),
                    Expanded(
                      child: Text(
                        context.l10n.offlineBanner,
                        style: context.type.footnote.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

/// A badge for an empty state or a feature tile: a duotone glyph on a soft
/// glow disc.
class IconBadge extends StatelessWidget {
  const IconBadge({super.key, required this.icon, this.color, this.size = 72});

  final IconData icon;

  /// The glyph's hue (rose by default; a family world's ink).
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hue = color ?? (context.onPaper ? colors.roseDeep : colors.rose);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [hue.withValues(alpha: 0.2), hue.withValues(alpha: 0.05)],
          ),
          border: Border.all(color: hue.withValues(alpha: 0.18)),
        ),
        child: AtchaIcon(
          icon,
          variant: AtchaIconVariant.duotone,
          size: size * 0.46,
          color: hue,
        ),
      ),
    );
  }
}

/// How an [AtchaIcon] is drawn.
enum AtchaIconVariant { regular, fill, duotone }

/// A vocabulary icon in one of Phosphor's three styles. Duotone draws the
/// background layer at [duotoneOpacity] of [color] (or in [secondaryColor]).
class AtchaIcon extends StatelessWidget {
  const AtchaIcon(
    this.icon, {
    super.key,
    this.variant = AtchaIconVariant.regular,
    this.size,
    this.color,
    this.secondaryColor,
    this.duotoneOpacity = 0.3,
    this.semanticLabel,
  });

  final IconData icon;
  final AtchaIconVariant variant;
  final double? size;
  final Color? color;
  final Color? secondaryColor;
  final double duotoneOpacity;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = color ?? IconTheme.of(context).color ?? context.ink;
    switch (variant) {
      case AtchaIconVariant.regular:
        return Icon(icon, size: size, color: c, semanticLabel: semanticLabel);
      case AtchaIconVariant.fill:
        return Icon(
          AtchaIcons.fillOf(icon),
          size: size,
          color: c,
          semanticLabel: semanticLabel,
        );
      case AtchaIconVariant.duotone:
        final duo = AtchaIcons.duotoneOf(icon);
        if (duo == null) {
          return Icon(icon, size: size, color: c, semanticLabel: semanticLabel);
        }
        return Semantics(
          label: semanticLabel,
          child: ExcludeSemantics(
            child: Stack(
              children: [
                if (duo.background case final background?)
                  Icon(
                    background,
                    size: size,
                    color:
                        secondaryColor ??
                        c.withValues(alpha: c.a * duotoneOpacity),
                  ),
                Icon(duo.foreground, size: size, color: c),
              ],
            ),
          ),
        );
    }
  }
}

/// An empty state: an art slot, a title, one sentence, one action.
///
/// [art] takes any widget (an illustration from the art set, a 3D object);
/// without it, [motif] draws a state motif ([AtchaStateMotif]: missing,
/// all done, saved, …) or [icon] an [IconBadge]; without any, the
/// two-circle motif stands in.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.art,
    this.motif,
    this.icon,
    this.centered = false,
    this.primaryAction = false,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// The illustration slot (≤ 160 dp tall).
  final Widget? art;

  /// A drawn state motif when there is no [art].
  final AtchaStateKind? motif;

  /// A duotone badge when there is no [art] or [motif].
  final IconData? icon;

  /// Centre-aligned (a full-screen empty state) instead of start-aligned (a
  /// section).
  final bool centered;

  /// The action as the screen's primary button instead of a quiet one.
  final bool primaryAction;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final align = centered
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start;
    final textAlign = centered ? TextAlign.center : TextAlign.start;
    final visual =
        art ??
        switch ((motif, icon)) {
          (final AtchaStateKind m, _) => AtchaStateMotif(
            m,
            size: AtchaStateMotifSize.state,
          ),
          (_, final IconData i) => IconBadge(icon: i),
          _ => const AtchaMotif(),
        };
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AtchaSpace.readable),
      child: Column(
        crossAxisAlignment: align,
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 160),
            child: visual,
          ),
          const SizedBox(height: AtchaSpace.xl),
          Semantics(
            header: true,
            child: Text(
              title,
              textAlign: textAlign,
              style: type.title3.copyWith(color: context.ink),
            ),
          ),
          const SizedBox(height: AtchaSpace.sm),
          Text(
            message,
            textAlign: textAlign,
            style: type.callout.copyWith(color: context.inkSecondary),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AtchaSpace.xl),
            AtchaButton(
              variant: primaryAction
                  ? AtchaButtonVariant.primary
                  : AtchaButtonVariant.secondary,
              label: actionLabel!,
              onPressed: onAction,
              expand: false,
              compact: true,
            ),
          ],
        ],
      ),
    );
  }
}

/// A failed load: what happened, and a way to try again. Calm: terracotta
/// marks it, nothing flashes.
///
/// [compact] is the inline variant for a failed section inside a screen.
class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    required this.message,
    required this.onRetry,
    this.title,
    this.compact = false,
  });

  final String message;
  final VoidCallback? onRetry;
  final String? title;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final danger = context.onPaper ? colors.roseDeep : colors.error;

    if (compact) {
      return Semantics(
        liveRegion: true,
        container: true,
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            AtchaSpace.lg,
            AtchaSpace.sm,
            AtchaSpace.xs,
            AtchaSpace.sm,
          ),
          constraints: const BoxConstraints(minHeight: AtchaSpace.buttonHeight),
          decoration: BoxDecoration(
            borderRadius: AtchaRadius.mdAll,
            color: danger.withValues(alpha: 0.07),
            border: Border.all(color: danger.withValues(alpha: 0.22)),
          ),
          child: Row(
            children: [
              Icon(
                AtchaIcons.failed,
                size: AtchaIcons.scaled(context, 18),
                color: danger,
              ),
              const SizedBox(width: AtchaSpace.md),
              Expanded(
                child: Text(
                  message,
                  style: type.subhead.copyWith(color: context.inkSecondary),
                ),
              ),
              if (onRetry != null)
                AtchaButton.tertiary(
                  label: l10n.commonRetry,
                  onPressed: onRetry,
                  compact: true,
                ),
            ],
          ),
        ),
      );
    }

    return Semantics(
      liveRegion: true,
      container: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AtchaSpace.readable),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const AtchaStateMotif(
              AtchaStateKind.error,
              size: AtchaStateMotifSize.state,
            ),
            const SizedBox(height: AtchaSpace.xl),
            Text(
              title ?? l10n.errorTitle,
              style: type.title3.copyWith(color: context.ink),
            ),
            const SizedBox(height: AtchaSpace.sm),
            Text(
              message,
              style: type.callout.copyWith(color: context.inkSecondary),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AtchaSpace.xl),
              AtchaButton.secondary(
                label: l10n.commonRetry,
                icon: AtchaIcons.retry,
                onPressed: onRetry,
                expand: false,
                compact: true,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Loading placeholder: [SkeletonBox]es under a slow wine shimmer (a soft
/// light band sweeping across). Static under reduced motion.
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, required this.child});

  final Widget child;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.motion.reduced) {
      _c
        ..stop()
        ..value = 0.5;
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = context.motion.reduced;
    return Semantics(
      label: context.l10n.commonLoading,
      container: true,
      child: ExcludeSemantics(
        child: reduced
            ? widget.child
            : AnimatedBuilder(
                animation: _c,
                child: widget.child,
                builder: (context, child) => ShaderMask(
                  blendMode: BlendMode.srcATop,
                  shaderCallback: (bounds) {
                    final t = _c.value * 2 - 0.5;
                    return LinearGradient(
                      begin: Alignment(-1 + t * 2 - 0.6, -0.3),
                      end: Alignment(-1 + t * 2 + 0.6, 0.3),
                      colors: const [
                        Color(0x00FBF5EE),
                        Color(0x14FBF5EE),
                        Color(0x00FBF5EE),
                      ],
                    ).createShader(bounds);
                  },
                  child: child,
                ),
              ),
      ),
    );
  }
}

/// A placeholder shape inside a [Skeleton].
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius = AtchaRadius.smAll,
  });

  /// A run of text-like lines; the last one shorter.
  static Widget lines(int count, {double height = 12}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < count; i++)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AtchaSpace.sm),
          child: FractionallySizedBox(
            widthFactor: i == count - 1 && count > 1 ? 0.6 : 1,
            child: SkeletonBox(height: height, radius: AtchaRadius.pillAll),
          ),
        ),
    ],
  );

  final double? width;
  final double height;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: context.ink.withValues(alpha: context.onPaper ? 0.07 : 0.08),
      borderRadius: radius,
    ),
  );
}

enum ToastKind { neutral, success, error }

/// The visual of a toast: a floating glass pill. Use [Toast.show].
class AtchaToast extends StatelessWidget {
  const AtchaToast({
    super.key,
    required this.message,
    this.kind = ToastKind.neutral,
  });

  final String message;
  final ToastKind kind;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (IconData? icon, Color? tint) = switch (kind) {
      ToastKind.neutral => (null, null),
      ToastKind.success => (AtchaIcons.successFill, colors.sage),
      ToastKind.error => (AtchaIcons.failed, colors.error),
    };
    final textStyle = context.type.subhead.copyWith(
      color: colors.textPrimary,
      fontWeight: FontWeight.w500,
    );
    // Toasts live in the root overlay, above any Material: without its own
    // DefaultTextStyle the text would inherit Flutter's fallback (yellow
    // double underline).
    return Semantics(
      liveRegion: true,
      container: true,
      child: DefaultTextStyle(
        style: textStyle,
        child: ClipRRect(
          borderRadius: AtchaRadius.pillAll,
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AtchaSpace.lg + 2,
                vertical: AtchaSpace.md,
              ),
              decoration: BoxDecoration(
                color: colors.isLight
                    ? colors.paperHighlight.withValues(alpha: 0.96)
                    : colors.wine700.withValues(alpha: 0.9),
                borderRadius: AtchaRadius.pillAll,
                border: Border.all(color: colors.glassBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(
                      icon,
                      size: AtchaIcons.scaled(context, 18),
                      color: tint,
                    ),
                    const SizedBox(width: AtchaSpace.sm + 2),
                  ],
                  Flexible(child: Text(message, style: textStyle)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Transient confirmation at the bottom of the screen, above the nav bar.
/// One at a time; a new toast replaces the current one.
abstract final class Toast {
  static OverlayEntry? _current;

  static const Duration defaultDuration = Duration(milliseconds: 3200);

  static void show(
    BuildContext context,
    String message, {
    ToastKind kind = ToastKind.neutral,
    Duration duration = defaultDuration,
    double bottomOffset = AtchaSpace.navBarHeight + AtchaSpace.lg,
  }) {
    final overlay = Overlay.of(context, rootOverlay: true);
    _current?.remove();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _ToastPresenter(
        message: message,
        kind: kind,
        duration: duration,
        bottomOffset: bottomOffset,
        onDone: () {
          if (_current == entry) _current = null;
          if (entry.mounted) entry.remove();
        },
      ),
    );
    _current = entry;
    overlay.insert(entry);
  }
}

class _ToastPresenter extends StatefulWidget {
  const _ToastPresenter({
    required this.message,
    required this.kind,
    required this.duration,
    required this.bottomOffset,
    required this.onDone,
  });

  final String message;
  final ToastKind kind;
  final Duration duration;
  final double bottomOffset;
  final VoidCallback onDone;

  @override
  State<_ToastPresenter> createState() => _ToastPresenterState();
}

class _ToastPresenterState extends State<_ToastPresenter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this);
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.status == AnimationStatus.dismissed && _timer == null) {
      _c.duration = context.motion.slow;
      _c.forward();
      _timer = Timer(widget.duration, _dismiss);
    }
  }

  Future<void> _dismiss() async {
    if (!mounted) return;
    await _c.reverse();
    widget.onDone();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    final bottom =
        MediaQuery.viewPaddingOf(context).bottom + widget.bottomOffset;
    final curved = CurvedAnimation(
      parent: _c,
      curve: motion.reduced ? Curves.linear : motion.snapCurve,
      reverseCurve: Curves.easeIn,
    );
    return Positioned(
      left: AtchaSpace.gutter,
      right: AtchaSpace.gutter,
      bottom: bottom,
      child: SafeArea(
        top: false,
        bottom: false,
        child: Center(
          child: FadeTransition(
            opacity: CurvedAnimation(parent: _c, curve: Curves.easeOut),
            child: AnimatedBuilder(
              animation: curved,
              builder: (context, child) => Transform.translate(
                offset: Offset(0, (1 - curved.value) * motion.entranceDistance),
                child: Transform.scale(
                  scale: motion.reduced ? 1 : 0.94 + 0.06 * curved.value,
                  child: child,
                ),
              ),
              child: GestureDetector(
                onTap: _dismiss,
                child: AtchaToast(message: widget.message, kind: widget.kind),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A neutral count: an ivory pill with wine figures. Never red: ATCHA
/// doesn't manufacture urgency. [CountBadge.dot] is a small rose dot.
class CountBadge extends StatelessWidget {
  const CountBadge({super.key, required this.count}) : dot = false;

  /// A bare 8 dp dot: "something new", no number.
  const CountBadge.dot({super.key}) : count = 0, dot = true;

  final int count;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (dot) {
      return Semantics(
        label: context.l10n.badgeNew,
        child: Container(
          width: AtchaSpace.sm,
          height: AtchaSpace.sm,
          decoration: BoxDecoration(
            color: context.onPaper ? colors.roseDeep : colors.rose,
            shape: BoxShape.circle,
          ),
        ),
      );
    }
    return Semantics(
      label: context.l10n.countBadgeLabel(count),
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
        padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.xs + 2),
        decoration: BoxDecoration(
          color: context.onPaper ? colors.paperSelection : colors.selectedFill,
          borderRadius: AtchaRadius.pillAll,
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            count > 99 ? '99+' : '$count',
            textScaler: MediaQuery.textScalerOf(context)
                .clamp(maxScaleFactor: 1.4),
            style: context.type
                .tabular(context.type.caption)
                .copyWith(
                  color: context.onPaper
                      ? colors.onPaperSelection
                      : colors.onSelected,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      ),
    );
  }
}

/// Pull-to-refresh in ATCHA ink: a fine ivory arc on a raised wine disc
/// (no Material shadow, no theme-blue). Adaptive, so iOS gets its native
/// activity indicator.
class AtchaRefresh extends StatelessWidget {
  const AtchaRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
    this.edgeOffset = 0,
  });

  final RefreshCallback onRefresh;
  final Widget child;

  /// Distance from the top of the scrollable to where the indicator starts,
  /// e.g. below a pinned header.
  final double edgeOffset;

  /// Stroke of the arc.
  static const double strokeWidth = 2;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return RefreshIndicator.adaptive(
      onRefresh: onRefresh,
      color: colors.textPrimary,
      backgroundColor: colors.surfaceElevated,
      strokeWidth: strokeWidth,
      elevation: 0,
      edgeOffset: edgeOffset,
      semanticsLabel: context.l10n.commonLoading,
      child: child,
    );
  }
}
