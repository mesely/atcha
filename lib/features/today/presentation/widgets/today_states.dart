import 'package:flutter/material.dart';

import '../../../../design/design.dart';

/// Placeholder while Today loads: the day's own shape (a paper and two
/// rows), so nothing jumps when content arrives. Never a spinner.
class TodaySkeleton extends StatelessWidget {
  const TodaySkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 84),
      child: Skeleton(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AtPaper(
              radius: 24,
              padding: const EdgeInsets.fromLTRB(26, 28, 26, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SkeletonBox(width: 110, height: 12),
                  const SizedBox(height: 18),
                  SkeletonBox.lines(3, height: 22),
                  const SizedBox(height: 24),
                  const SkeletonBox(height: 54, radius: AtchaRadius.pillAll),
                ],
              ),
            ),
            const SizedBox(height: 28),
            for (var i = 0; i < 2; i++)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    SkeletonBox(
                      width: 46,
                      height: 46,
                      radius: AtchaRadius.mdAll,
                    ),
                    SizedBox(width: 12),
                    Expanded(child: SkeletonBox(height: 38)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A calm paper for the moments with nothing to show: the day's question is
/// on its way, or Today could not be read (with a way to try again).
class TodayNotice extends StatelessWidget {
  const TodayNotice({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.object = 'sunset',
    this.hue = AtHue.saffron,
  });

  final String? title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String object;
  final AtHue hue;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Padding(
      padding: const EdgeInsets.only(top: 56),
      child: AtPaper(
        padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
        tapes: [AtTapeSpec(hue, right: 30, tilt: 4)],
        child: Semantics(
          liveRegion: true,
          container: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AtObject(object, hue, size: 54),
              const SizedBox(height: 16),
              if (title != null) ...[
                Text(title!, style: AtType.h3.copyWith(color: at.ink)),
                const SizedBox(height: 8),
              ],
              Text(message, style: AtType.small.copyWith(color: at.ink2)),
              if (actionLabel != null) ...[
                const SizedBox(height: 20),
                AtButton(label: actionLabel!, onPressed: onAction),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
