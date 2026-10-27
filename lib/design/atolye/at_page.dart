import 'package:flutter/material.dart';

import '../components/feedback.dart' show AtchaRefresh;
import '../components/page.dart' show AtchaPageExit, SliverReadable;
import '../components/pressable.dart';
import '../theme.dart';
import 'at_controls.dart';
import 'at_icon.dart';
import 'at_tokens.dart';
import 'at_type.dart';

/// The frame of a pushed page in the board's language (the board's `_hd`
/// top bar): a round back (or close) button on the left, the page's name as
/// an eyebrow in the middle, the page's own round buttons on the right, then
/// the content on a 24 pt gutter. Tab roots draw their own top row instead.
///
/// The canvas behind it is the route's backdrop; the page itself is
/// transparent.
class AtPage extends StatelessWidget {
  const AtPage({
    super.key,
    this.title,
    this.children = const [],
    this.slivers,
    this.exit = AtchaPageExit.back,
    this.onExit,
    this.exitLabel,
    this.actions = const [],
    this.notice,
    this.bottom,
    this.onRefresh,
    this.maxWidth = 560,
    this.padding = const EdgeInsets.fromLTRB(24, 0, 24, 40),
  });

  /// The eyebrow in the bar's middle (upper-cased for you).
  final String? title;
  final List<Widget> children;

  /// Lazily built content instead of [children].
  final List<Widget>? slivers;
  final AtchaPageExit exit;

  /// Defaults to popping the route.
  final VoidCallback? onExit;

  /// Overrides the exit's accessibility label.
  final String? exitLabel;

  /// Round [AtIconButton]s on the right of the bar.
  final List<Widget> actions;

  /// One quiet live-region line under the bar (a failure in words).
  final String? notice;

  /// Pinned under the content, in thumb reach.
  final Widget? bottom;
  final Future<void> Function()? onRefresh;
  final double maxWidth;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final lazy = slivers;
    Widget content = lazy != null
        ? CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: padding,
                sliver: SliverReadable(
                  maxWidth: maxWidth,
                  sliver: SliverMainAxisGroup(slivers: lazy),
                ),
              ),
            ],
          )
        : ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: padding,
            itemCount: children.length,
            itemBuilder: (context, index) => Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: SizedBox(width: double.infinity, child: children[index]),
              ),
            ),
          );
    if (onRefresh != null) {
      content = AtchaRefresh(onRefresh: onRefresh!, child: content);
    }
    final close = exit == AtchaPageExit.close;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: SizedBox(
                height: 44,
                child: Row(
                  children: [
                    AtIconButton(
                      close ? AtIcons.close : AtIcons.back,
                      semanticLabel:
                          exitLabel ??
                          (close ? l10n.commonClose : l10n.commonBack),
                      onPressed:
                          onExit ?? () => Navigator.of(context).maybePop(),
                    ),
                    Expanded(
                      child: title == null
                          ? const SizedBox.shrink()
                          : Semantics(
                              header: true,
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
                    if (actions.isEmpty)
                      const SizedBox(width: 44)
                    else
                      ...actions,
                  ],
                ),
              ),
            ),
            AnimatedSwitcher(
              duration: context.motion.base,
              child: notice == null
                  ? const SizedBox.shrink()
                  : Semantics(
                      key: ValueKey(notice),
                      liveRegion: true,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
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
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: bottom,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The board's switch: a stadium track (a faint veil when off, the hue's ink
/// when on) and a paper knob. 48 pt to touch, 50 x 30 to see.
class AtSwitch extends StatelessWidget {
  const AtSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.hue = AtHue.saffron,
    this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final AtHue hue;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final motion = context.motion;
    final track = value
        ? at.hue(hue).ink
        : at.ivory.withValues(alpha: at.sun ? .12 : .14);
    return AtchaPressable(
      onPressed: onChanged == null ? null : () => onChanged!(!value),
      semanticLabel: semanticLabel,
      toggled: value,
      borderRadius: BorderRadius.circular(15),
      selectionHaptic: true,
      minSize: const Size(50, 48),
      builder: (context, state) => Center(
        widthFactor: 1,
        child: AnimatedContainer(
          duration: motion.fast,
          curve: motion.curve,
          width: 50,
          height: 30,
          padding: const EdgeInsets.all(3),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          decoration: BoxDecoration(
            color: track,
            borderRadius: BorderRadius.circular(15),
            border: value
                ? null
                : Border.all(
                    color: at.ivory.withValues(alpha: .22),
                    width: 1.2,
                  ),
          ),
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: value ? at.paper : at.ivory.withValues(alpha: .82),
              shape: BoxShape.circle,
              boxShadow: const [
                BoxShadow(
                  color: Color(0x4D14020A),
                  offset: Offset(0, 1.5),
                  blurRadius: 2,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
