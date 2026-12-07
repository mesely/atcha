import 'package:flutter/material.dart';

import '../components/pressable.dart';
import 'at_icon.dart';
import 'at_tokens.dart';
import 'at_type.dart';

/// A tab's top: stays on screen while the page scrolls under it. On the left
/// the bell (or whatever [leading] is), on the right the page's own button,
/// and the title: big under the bar at the top of the page, then, as the page
/// scrolls, small in the middle of the bar (the way a timeline keeps its
/// title). With [large] false there is no big title: the bar's own title is
/// always there.
///
/// A sliver: put it first in the page's [CustomScrollView].
class AtTabHeader extends StatelessWidget {
  const AtTabHeader({
    super.key,
    required this.title,
    this.leading,
    this.trailing,
    this.large = true,
    this.side = 24,
    this.titleGap = 0,
  });

  final String title;

  /// A button on the left (the bell, round or as a pill). A 44 pt gap when
  /// null.
  final Widget? leading;

  /// The page's own button on the right. A 44 pt gap when null.
  final Widget? trailing;

  /// The big title under the bar, shrinking into the bar as the page moves.
  final bool large;

  /// The horizontal inset of the bar and the big title.
  final double side;

  /// Extra room between the bar's buttons and the big title (a page whose
  /// title would otherwise sit right under its round buttons).
  final double titleGap;

  /// Height of the bar itself (a 44 pt button and 4 pt above and below).
  static const double bar = 52;

  /// Height the big title adds under the bar.
  static const double bigTitle = 50;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return SliverPersistentHeader(
      pinned: true,
      delegate: _TabHeaderDelegate(
        title: title,
        leading: leading,
        trailing: trailing,
        large: large,
        side: side,
        titleGap: large ? titleGap : 0,
        top: top,
        at: context.at,
        displayScaler: MediaQuery.textScalerOf(context),
      ),
    );
  }
}

class _TabHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _TabHeaderDelegate({
    required this.title,
    required this.leading,
    required this.trailing,
    required this.large,
    required this.side,
    required this.titleGap,
    required this.top,
    required this.at,
    required this.displayScaler,
  });

  final String title;
  final Widget? leading;
  final Widget? trailing;
  final bool large;
  final double side;
  final double titleGap;
  final double top;
  final AtColors at;
  final TextScaler displayScaler;

  @override
  double get minExtent => top + AtTabHeader.bar;

  @override
  double get maxExtent =>
      top + AtTabHeader.bar + (large ? AtTabHeader.bigTitle + titleGap : 0);

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    // 0 at the top of the page, 1 once the big title has left.
    final t = large
        ? (shrinkOffset / (AtTabHeader.bigTitle + titleGap)).clamp(0.0, 1.0)
        : 1.0;
    // The ground shows once the page is under the bar.
    final wash = large
        ? Curves.easeOut.transform(t)
        : (overlapsContent ? 1.0 : 0.0);
    final style = AtType.h1.copyWith(
      fontSize: 38,
      height: 44 / 38,
      color: at.ivory,
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // The bar's own ground: clear at the top of the page, the canvas's
        // top colour once it moves. (No backdrop blur: under a ground this
        // opaque it shows nothing, and it costs a raster pass on every frame
        // of every scroll.)
        Positioned.fill(
          child: IgnorePointer(
            child: wash == 0
                ? const SizedBox.shrink()
                : DecoratedBox(
                    decoration: BoxDecoration(
                      color: at.wine2.withValues(alpha: .96 * wash),
                      border: Border(
                        bottom: BorderSide(
                          color: at.ivory.withValues(alpha: .08 * wash),
                        ),
                      ),
                    ),
                  ),
          ),
        ),
        Positioned(
          left: side,
          right: side,
          top: top,
          height: AtTabHeader.bar,
          // A pill never takes more than its half of the bar: its label gives
          // way (an ellipsis) before the row overflows.
          child: LayoutBuilder(
            builder: (context, bar) => Row(
              children: [
                // A round button is 44 wide; a labeled pill sets its own width.
                if (leading == null)
                  const SizedBox(width: 44)
                else
                  Flexible(
                    flex: 0,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: leading,
                    ),
                  ),
                Expanded(
                  // The small title is there only once the big one has begun to
                  // leave (one title on screen at a time, for the eye and for a
                  // screen reader alike).
                  child: t == 0
                      ? const SizedBox.shrink()
                      : Opacity(
                          opacity: t,
                          child: Semantics(
                            header: !large || t >= 1,
                            child: Text(
                              title,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AtType.lead.copyWith(
                                fontSize: 20,
                                height: 24 / 20,
                                color: at.ivory,
                              ),
                              textScaler: displayScaler.clamp(
                                maxScaleFactor: 1.3,
                              ),
                            ),
                          ),
                        ),
                ),
                if (trailing == null)
                  const SizedBox(width: 44)
                else
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: bar.maxWidth / 2 - 4),
                    child: Align(
                      alignment: Alignment.centerRight,
                      widthFactor: 1,
                      child: trailing,
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (large && t < 1)
          Positioned(
            left: side,
            right: side,
            top: top + AtTabHeader.bar - 6 + titleGap,
            height: AtTabHeader.bigTitle,
            child: Opacity(
              opacity: 1 - t,
              child: Transform.translate(
                offset: Offset(0, -10 * t),
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: style,
                    textScaler: displayScaler.clamp(maxScaleFactor: 1.3),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  bool shouldRebuild(_TabHeaderDelegate old) =>
      title != old.title ||
      leading != old.leading ||
      trailing != old.trailing ||
      large != old.large ||
      side != old.side ||
      titleGap != old.titleGap ||
      top != old.top ||
      at != old.at ||
      displayScaler != old.displayScaler;
}

/// A round button that says what it is: the icon and a word, as a pill (the
/// top of Biz, where a bare cog did not read as "Ayarlar"). 40 pt to see, 48
/// to touch.
class AtPillButton extends StatelessWidget {
  const AtPillButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.semanticLabel,
    this.dot = false,
  });

  final String icon;
  final String label;
  final VoidCallback? onPressed;
  final String? semanticLabel;

  /// The small unread dot on the icon.
  final bool dot;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel ?? label,
      excludeChildSemantics: true,
      borderRadius: BorderRadius.circular(22),
      builder: (context, state) => Center(
        widthFactor: 1,
        child: Container(
          height: 40,
          padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 14, 0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: at.ivory.withValues(alpha: at.sun ? .06 : .07),
            border: Border.all(
              color: at.ivory.withValues(alpha: .12),
              width: 1.2,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AtIcon(icon, size: 20, color: at.ivory),
                  if (dot)
                    Positioned(
                      top: -1,
                      right: -2,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: at.hue(AtHue.nar).ink,
                          border: Border.all(color: at.wine1, width: 1.5),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AtType.cap.copyWith(
                    color: at.ivory,
                    fontWeight: FontWeight.w600,
                    height: 1,
                  ),
                  textScaler: MediaQuery.textScalerOf(context)
                      .clamp(maxScaleFactor: 1.3),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
