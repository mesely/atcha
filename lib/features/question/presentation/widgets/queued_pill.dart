import 'package:flutter/material.dart';

import '../../../../design/design.dart';

/// Something you sent is still on this phone: one short line on a quiet felt
/// pill, with the offline glyph (or the send glyph while it is going out).
/// The same pill on the answer page, a round's waiting page and a journey.
class QueuedPill extends StatelessWidget {
  const QueuedPill({super.key, required this.label, this.offline = true});

  final String label;

  /// No connection: the cloud with its line through it; otherwise the paper
  /// plane of something on its way.
  final bool offline;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Semantics(
      liveRegion: true,
      child: AtFelt(
        flat: true,
        radius: 18,
        padding: const EdgeInsets.fromLTRB(12, 8, 14, 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (offline)
              Icon(AtchaIcons.offline, size: 16, color: at.ivory)
            else
              AtIcon(AtIcons.send, size: 16, color: at.ivory),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AtType.cap.copyWith(color: at.ivory),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
