import 'dart:async';

import 'package:flutter/material.dart';

import '../icons.dart';
import '../theme.dart';
import '../tokens.dart';
import 'atcha_button.dart';
import 'pressable.dart';

/// Delivery state of something the user sent.
enum StatusKind { sending, sent, waiting, failed, offline }

/// One quiet line with an icon: never color alone.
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
    final (IconData icon, String text, Color color) = switch (kind) {
      StatusKind.sending => (
        AtchaIcons.sending,
        l10n.statusSending,
        colors.textTertiary,
      ),
      StatusKind.sent => (
        AtchaIcons.sent,
        l10n.statusSent,
        colors.textTertiary,
      ),
      StatusKind.waiting => (
        AtchaIcons.waiting,
        l10n.statusWaiting,
        colors.textSecondary,
      ),
      StatusKind.failed => (AtchaIcons.failed, l10n.statusFailed, colors.error),
      StatusKind.offline => (
        AtchaIcons.offline,
        l10n.statusOffline,
        colors.textSecondary,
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
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                              decorationColor: colors.textPrimary,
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
                      color: colors.textSecondary,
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

/// Slim strip shown while the device is offline. Animates its own height.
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
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: AtchaSpace.gutter,
                  vertical: AtchaSpace.md,
                ),
                decoration: BoxDecoration(
                  color: colors.backgroundSecondary,
                  border: Border(
                    bottom: BorderSide(color: colors.borderSubtle),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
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
                        style: context.type.caption.copyWith(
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

/// One serif line, one sentence, one action.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AtchaSpace.readable),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: AtchaSpace.x2l,
            height: AtchaSpace.hairline,
            color: colors.borderStrong,
          ),
          const SizedBox(height: AtchaSpace.xl),
          Semantics(
            header: true,
            child: Text(
              title,
              style: type.headline.copyWith(color: colors.textPrimary),
            ),
          ),
          const SizedBox(height: AtchaSpace.md),
          Text(message, style: type.body.copyWith(color: colors.textSecondary)),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AtchaSpace.xl),
            AtchaButton.secondary(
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

/// A failed load: what happened, and a way to try again.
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

    if (compact) {
      return Semantics(
        liveRegion: true,
        container: true,
        child: Container(
          padding: const EdgeInsets.all(AtchaSpace.lg),
          decoration: BoxDecoration(
            borderRadius: AtchaRadius.mdAll,
            border: Border.all(color: colors.borderSubtle),
          ),
          child: Row(
            children: [
              Icon(
                AtchaIcons.failed,
                size: AtchaIcons.scaled(context, 18),
                color: colors.textSecondary,
              ),
              const SizedBox(width: AtchaSpace.md),
              Expanded(
                child: Text(
                  message,
                  style: type.bodySmall.copyWith(color: colors.textSecondary),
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
            Icon(AtchaIcons.failed, size: 28, color: colors.textSecondary),
            const SizedBox(height: AtchaSpace.xl),
            Text(
              title ?? l10n.errorTitle,
              style: type.headline.copyWith(color: colors.textPrimary),
            ),
            const SizedBox(height: AtchaSpace.md),
            Text(
              message,
              style: type.body.copyWith(color: colors.textSecondary),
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

/// Loading placeholder: a slow, shimmer-free opacity pulse over
/// [SkeletonBox]es. Static under reduced motion.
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
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.motion.reduced) {
      _c
        ..stop()
        ..value = 1;
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.commonLoading,
      container: true,
      child: ExcludeSemantics(
        child: FadeTransition(
          opacity: _c.drive(
            Tween<double>(
              begin: 0.55,
              end: 1,
            ).chain(CurveTween(curve: Curves.easeInOut)),
          ),
          child: widget.child,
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
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: colors.isDark ? colors.surfaceSecondary : colors.borderSubtle,
        borderRadius: radius,
      ),
    );
  }
}

enum ToastKind { neutral, success, error }

/// The visual of a toast: an inverse floating pill. Use [Toast.show].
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
    final icon = switch (kind) {
      ToastKind.neutral => null,
      ToastKind.success => AtchaIcons.success,
      ToastKind.error => AtchaIcons.failed,
    };
    final textStyle = context.type.bodySmall.copyWith(
      color: colors.textOnInverse,
    );
    // Toasts live in the root overlay, above any Material: without its own
    // DefaultTextStyle the text would inherit Flutter's fallback (yellow
    // double underline).
    return Semantics(
      liveRegion: true,
      container: true,
      child: DefaultTextStyle(
        style: textStyle,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AtchaSpace.lg,
            vertical: AtchaSpace.md,
          ),
          decoration: BoxDecoration(
            color: colors.surfaceInverse,
            borderRadius: AtchaRadius.mdAll,
            boxShadow: colors.floatingShadow,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: AtchaIcons.scaled(context, 18),
                  color: colors.textOnInverse,
                ),
                const SizedBox(width: AtchaSpace.md),
              ],
              Flexible(child: Text(message, style: textStyle)),
            ],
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
      _c.duration = context.motion.base;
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
    final curved = CurvedAnimation(parent: _c, curve: motion.curve);
    return Positioned(
      left: AtchaSpace.gutter,
      right: AtchaSpace.gutter,
      bottom: bottom,
      child: SafeArea(
        top: false,
        bottom: false,
        child: Center(
          child: FadeTransition(
            opacity: curved,
            child: AnimatedBuilder(
              animation: curved,
              builder: (context, child) => Transform.translate(
                offset: Offset(0, (1 - curved.value) * motion.fadeUpDistance),
                child: child,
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

/// A neutral count. Never red: ATCHA doesn't manufacture urgency.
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
            color: colors.textPrimary,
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
        padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.sm),
        decoration: BoxDecoration(
          color: colors.surfaceInverse,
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
                  color: colors.textOnInverse,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      ),
    );
  }
}

/// Pull-to-refresh in ATCHA ink: a thin primary-text arc on a flat
/// elevated disc (no Material shadow, no theme-blue). Adaptive, so iOS gets
/// its native activity indicator.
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

  /// Stroke of the arc: the weight of the Lucide icons beside it.
  static const double strokeWidth = AtchaSpace.hairline * 1.5;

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
