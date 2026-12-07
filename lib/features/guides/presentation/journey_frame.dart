import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design/design.dart';

/// The frame of the step player in the board's language (`_hd` and `_step` of
/// the "Bu Ay Biz" frames): a round back on the left while there is a step to
/// go back to, the journey's name as an eyebrow in the middle, the round
/// close on the right on every page, thin segments of progress (one per
/// step), then the content on a 24 pt gutter and the action pinned in thumb
/// reach.
///
/// The canvas behind it is the route's backdrop; the page itself is
/// transparent.
class JourneyFrame extends StatelessWidget {
  const JourneyFrame({
    super.key,
    required this.children,
    this.title,
    this.onBack,
    this.onClose,
    this.steps,
    this.filled = 0,
    this.hue = AtHue.cini,
    this.stepsLabel,
    this.bottom,
    this.notice,
    this.onRefresh,
    this.maxWidth = 560,
    this.center = false,
  });

  final List<Widget> children;

  /// The eyebrow in the bar's middle (upper-cased for you).
  final String? title;

  /// One step back; no button (the same room) when null.
  final VoidCallback? onBack;

  /// Leaves the journey; no button when null.
  final VoidCallback? onClose;

  /// How many segments the progress line has (none when null or 0) and how
  /// many of them are filled.
  final int? steps;
  final int filled;
  final AtHue hue;

  /// What the line says to a screen reader ("Adım 2 / 4").
  final String? stepsLabel;

  /// Pinned under the content.
  final Widget? bottom;

  /// One quiet live-region line (a failure in words).
  final String? notice;
  final Future<void> Function()? onRefresh;
  final double maxWidth;

  /// The content sits in the middle of the room between the progress and
  /// the action (a pause page, short on purpose); taller content scrolls.
  final bool center;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final inset = MediaQuery.paddingOf(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    final segments = steps != null && steps! > 0;
    const padding = EdgeInsets.fromLTRB(24, 0, 24, 24);
    final column = [
      for (final c in children)
        Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: SizedBox(width: double.infinity, child: c),
          ),
        ),
    ];
    Widget content = center
        ? LayoutBuilder(
            builder: (context, viewport) => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: padding,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: math.max(
                      0,
                      viewport.maxHeight - padding.vertical,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: column,
                  ),
                ),
              ],
            ),
          )
        : ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: padding,
            children: column,
          );
    if (onRefresh != null) {
      content = AtchaRefresh(onRefresh: onRefresh!, child: content);
    }
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(24, 0, 24, segments ? 0 : 16),
              child: SizedBox(
                height: 44,
                child: Row(
                  children: [
                    if (onBack case final back?)
                      AtIconButton(
                        AtIcons.back,
                        semanticLabel: l10n.commonBack,
                        onPressed: back,
                      )
                    else
                      const SizedBox(width: 44),
                    Expanded(
                      child: title == null
                          ? const SizedBox.shrink()
                          : Semantics(
                              header: true,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                child: Text(
                                  atEyebrow(title!),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AtType.eyebrow.copyWith(
                                    color: at.ivory2,
                                  ),
                                ),
                              ),
                            ),
                    ),
                    if (onClose case final close?)
                      AtIconButton(
                        AtIcons.close,
                        semanticLabel: l10n.commonClose,
                        onPressed: close,
                      )
                    else
                      const SizedBox(width: 44),
                  ],
                ),
              ),
            ),
            if (segments)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 14),
                child: JourneySegments(
                  count: steps!,
                  filled: filled,
                  hue: hue,
                  label: stepsLabel,
                ),
              ),
            AnimatedSwitcher(
              duration: context.motion.base,
              child: notice == null
                  ? const SizedBox(width: double.infinity)
                  : Semantics(
                      key: ValueKey(notice),
                      liveRegion: true,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 10),
                        child: Text(
                          notice!,
                          textAlign: TextAlign.center,
                          style: AtType.cap.copyWith(color: at.ivory2),
                        ),
                      ),
                    ),
            ),
            Expanded(child: content),
            if (bottom != null)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  24,
                  12,
                  24,
                  keyboard ? 12 : math.max(inset.bottom, 24) + 10,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: bottom,
                  ),
                ),
              )
            else
              SizedBox(height: keyboard ? 0 : inset.bottom),
          ],
        ),
      ),
    );
  }
}

/// One thin segment per step (`_step`: 4 pt high, 5 pt apart), the first
/// [filled] of them in the journey's hue. The fill moves with the standard
/// motion (none when reduced).
class JourneySegments extends StatelessWidget {
  const JourneySegments({
    super.key,
    required this.count,
    required this.filled,
    this.hue = AtHue.cini,
    this.label,
  });

  final int count;
  final int filled;
  final AtHue hue;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final motion = context.motion;
    final ink = at.hue(hue).ink;
    final track = at.ivory.withValues(alpha: .16);
    final gap = count > 10 ? 3.0 : 5.0;
    return Semantics(
      container: true,
      label: label,
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: Row(
            children: [
              for (var i = 0; i < count; i++) ...[
                if (i > 0) SizedBox(width: gap),
                Expanded(
                  child: AnimatedContainer(
                    duration: motion.durationStandard,
                    curve: motion.curveFunctional,
                    height: 4,
                    decoration: BoxDecoration(
                      color: i < filled ? ink : track,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
