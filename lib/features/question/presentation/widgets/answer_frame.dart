import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../question_accent.dart';

/// The top row of a pushed answer page (the board's `_hd`): a round back
/// (or close) button on the left, a small centred eyebrow, and round actions
/// on the right. The eyebrow is centred on the page whatever the actions
/// take; a [notice] (a failure in words) takes its place as a live region.
class AnswerTopBar extends StatelessWidget {
  const AnswerTopBar({
    super.key,
    required this.onBack,
    required this.backLabel,
    this.close = false,
    this.title,
    this.notice,
    this.trailing = const [],
  });

  final VoidCallback onBack;
  final String backLabel;

  /// A cross instead of the back chevron (leaving an edit).
  final bool close;
  final String? title;
  final String? notice;

  /// Round buttons at the trailing edge.
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final Widget centre;
    if (notice != null) {
      centre = Semantics(
        key: ValueKey(notice),
        liveRegion: true,
        child: Text(
          notice!,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AtType.cap.copyWith(color: at.ivory2),
        ),
      );
    } else if (title != null) {
      centre = Semantics(
        header: true,
        child: Text(
          atEyebrow(title!),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AtType.eyebrow.copyWith(color: at.ivory2),
        ),
      );
    } else {
      centre = const SizedBox.shrink();
    }
    return SizedBox(
      height: 44,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 44.0 * (trailing.isEmpty ? 1 : trailing.length) + 14,
            ),
            child: AnimatedSwitcher(
              duration: context.motion.base,
              child: centre,
            ),
          ),
          Row(
            children: [
              AtIconButton(
                close ? AtIcons.close : AtIcons.back,
                onPressed: onBack,
                semanticLabel: backLabel,
              ),
              const Spacer(),
              for (final (i, w) in trailing.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                w,
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// A pushed page's chrome: [child] (a scroll view that starts under the bar)
/// and [bar] pinned over it. At rest nothing sits behind the bar, so a bust
/// may look over the page's top edge as on the board; once the page scrolls,
/// a fade of the canvas rises behind the bar so its buttons stay legible.
class AnswerChrome extends StatefulWidget {
  const AnswerChrome({super.key, required this.bar, required this.child});

  final Widget bar;
  final Widget child;

  @override
  State<AnswerChrome> createState() => _AnswerChromeState();
}

class _AnswerChromeState extends State<AnswerChrome> {
  final _fade = ValueNotifier<double>(0);

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    final v = (n.metrics.pixels / 24).clamp(0.0, 1.0);
    if (v != _fade.value) _fade.value = v;
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final wine = context.at.wine2;
    return Stack(
      children: [
        Positioned.fill(
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: widget.child,
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: ValueListenableBuilder<double>(
            valueListenable: _fade,
            builder: (context, fade, child) => DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    wine.withValues(alpha: .96 * fade),
                    wine.withValues(alpha: .86 * fade),
                    wine.withValues(alpha: 0),
                  ],
                  stops: const [0, .7, 1],
                ),
              ),
              child: child,
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AtchaSpace.gutter,
                MediaQuery.paddingOf(context).top + 4,
                AtchaSpace.gutter,
                12,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AtchaSpace.readable,
                  ),
                  child: widget.bar,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A round 44 px bar button that can be switched on (the bookmark once the
/// answers are kept): the same felt circle as [AtIconButton], filled with its
/// hue when [active].
class AnswerBarButton extends StatelessWidget {
  const AnswerBarButton(
    this.icon, {
    super.key,
    required this.onPressed,
    required this.semanticLabel,
    this.active = false,
    this.hue = AtHue.nar,
  });

  final String icon;
  final VoidCallback? onPressed;
  final String semanticLabel;
  final bool active;
  final AtHue hue;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final tone = at.hue(hue);
    return AtchaPressable(
      onPressed: onPressed,
      borderRadius: BorderRadius.circular(22),
      semanticLabel: semanticLabel,
      excludeChildSemantics: true,
      selected: active,
      haptic: AtchaHaptic.selection,
      minSize: const Size(44, 44),
      builder: (context, state) => AnimatedContainer(
        duration: context.motion.base,
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: active
              ? tone.ink
              : at.ivory.withValues(alpha: at.sun ? .06 : .07),
          border: Border.all(
            color: active ? tone.ink : at.ivory.withValues(alpha: .12),
            width: 1.2,
          ),
        ),
        alignment: Alignment.center,
        child: AtIcon(
          icon,
          size: 22,
          color: active
              ? (at.sun ? at.paper : const Color(0xFF2B0B17))
              : at.ivory,
        ),
      ),
    );
  }
}

/// The page under an answer top bar: scrolling content in a reading column
/// with the board's 24 px gutter, and an optional action pinned in the thumb
/// zone (above the keyboard).
class AnswerPage extends StatelessWidget {
  const AnswerPage({
    super.key,
    required this.children,
    this.bottom,
    this.top = 16,
    this.tight = false,
    this.scrollKey,
    this.controller,
    this.centerLast = false,
    this.lastHigh = false,
    this.lift = 2,
    this.spread = true,
  });

  /// With [centerLast]: whether the free height is shared out at all; when
  /// false the page is laid out the same way (same tree) with none to share.
  final bool spread;

  final List<Widget> children;

  /// With [centerLast]: the free height goes one part above the last child
  /// and [lift] parts below it, so it reads with what comes before it.
  final bool lastHigh;

  /// How many parts of the free height go under the last child when
  /// [lastHigh] (one goes above it).
  final int lift;

  /// The last child sits in the middle of the room the others leave above
  /// the pinned [bottom] (it only scrolls when the page is taller).
  final bool centerLast;
  final Widget? bottom;

  /// Space above the first child, under the top bar.
  final double top;

  /// Little air under the content (the keyboard is up and the page is short).
  final bool tight;
  final Key? scrollKey;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.paddingOf(context).bottom;
    // The bar floats over the page: the content starts under it.
    final barHeight = MediaQuery.paddingOf(context).top + 4 + 44;
    final padding = EdgeInsets.fromLTRB(
      AtchaSpace.gutter,
      barHeight + top,
      AtchaSpace.gutter,
      (tight ? AtchaSpace.md : AtchaSpace.x2l) + (bottom == null ? inset : 0),
    );
    Widget column(double minHeight) => Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: AtchaSpace.readable,
          minHeight: minHeight,
        ),
        child: centerLast && children.isNotEmpty
            // The free height is shared out evenly above and below the last
            // child; there is none to share once the page scrolls.
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children.sublist(0, children.length - 1),
                  ),
                  children.last,
                  for (var i = 0; i < (lastHigh ? lift : 1); i++)
                    const SizedBox.shrink(),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, viewport) => SingleChildScrollView(
              key: scrollKey,
              controller: controller,
              physics: const AlwaysScrollableScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: padding,
              child: column(
                centerLast && spread
                    ? (viewport.maxHeight - padding.vertical).clamp(
                        0.0,
                        double.infinity,
                      )
                    : 0,
              ),
            ),
          ),
        ),
        if (bottom != null)
          Padding(
            padding: EdgeInsets.fromLTRB(
              AtchaSpace.gutter,
              AtchaSpace.md,
              AtchaSpace.gutter,
              AtchaSpace.md + inset,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AtchaSpace.readable,
                ),
                child: bottom,
              ),
            ),
          ),
      ],
    );
  }
}

/// A question as the board sets it: serif light on the canvas with its
/// question word in the italic. [size] / [line] are the board's pair (28/34
/// on the answer page, 22/28 over the opened answers).
class QuestionText extends StatelessWidget {
  const QuestionText(
    this.prompt, {
    super.key,
    this.size = 28,
    this.line = 34,
    this.color,
    this.maxWidth = double.infinity,
    this.textAlign = TextAlign.start,
    this.accent = true,
  });

  final String prompt;
  final double size;
  final double line;
  final Color? color;
  final double maxWidth;
  final TextAlign textAlign;

  /// Set the question word in the italic (a round's name has none).
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final style = AtType.h3.copyWith(
      fontSize: size,
      height: line / size,
      color: color ?? at.ivory,
    );
    final marked = accent ? accentQuestion(prompt) : prompt;
    return Semantics(
      header: true,
      label: atPlain(marked),
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Text.rich(
          atRich(marked, style),
          textAlign: textAlign,
          textScaler: AtchaType.wordSafeDisplayScaler(
            context,
            text: atPlain(marked),
            style: style,
            maxWidth: maxWidth.isFinite
                ? maxWidth
                : MediaQuery.sizeOf(context).width - AtchaSpace.gutter * 2,
          ),
        ),
      ),
    );
  }
}
