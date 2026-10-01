import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import 'timeline_row_views.dart';

/// Placeholder shapes: a month label and a day numeral.
const double _skeletonMonthWidth = AtchaSpace.x4l + AtchaSpace.x2l;
const double _skeletonDayWidth = AtchaSpace.x2l;
const double _skeletonDayHeight = AtchaSpace.xl + AtchaSpace.xs;

/// First-load placeholder: a month header and three entries in the same
/// geometry the real rows use, so nothing jumps when they arrive.
class TimelineSkeleton extends StatelessWidget {
  const TimelineSkeleton({super.key, this.entries = 3});

  final int entries;

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AtchaSpace.x3l),
          const SkeletonBox(width: _skeletonMonthWidth, height: AtchaSpace.md),
          for (var i = 0; i < entries; i++) const _SkeletonEntry(),
        ],
      ),
    );
  }
}

class _SkeletonEntry extends StatelessWidget {
  const _SkeletonEntry();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AtchaSpace.x2l),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(
            width: timelineGutterWidth,
            child: Align(
              alignment: AlignmentDirectional.topStart,
              child: SkeletonBox(
                width: _skeletonDayWidth,
                height: _skeletonDayHeight,
              ),
            ),
          ),
          const SizedBox(width: AtchaSpace.lg),
          Expanded(child: SkeletonBox.lines(3)),
        ],
      ),
    );
  }
}

/// The end of the loaded list while older pages exist: asks for the next
/// page as soon as it is built (it is built only near the viewport), and
/// shows a quiet placeholder entry meanwhile.
class TimelineLoadMore extends StatefulWidget {
  const TimelineLoadMore({
    super.key,
    required this.onLoadMore,
    required this.loadedCount,
  });

  final VoidCallback onLoadMore;

  /// Changes when a page lands, so a still-visible footer asks again.
  final int loadedCount;

  @override
  State<TimelineLoadMore> createState() => _TimelineLoadMoreState();
}

class _TimelineLoadMoreState extends State<TimelineLoadMore> {
  @override
  void initState() {
    super.initState();
    _request();
  }

  @override
  void didUpdateWidget(TimelineLoadMore oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.loadedCount != widget.loadedCount) _request();
  }

  void _request() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onLoadMore();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.timelineLoadingOlder,
      liveRegion: true,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AtchaSpace.x2l),
            Eyebrow(context.l10n.timelineLoadingOlder),
            const Skeleton(child: _SkeletonEntry()),
          ],
        ),
      ),
    );
  }
}
