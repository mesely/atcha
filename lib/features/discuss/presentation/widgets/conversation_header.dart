import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../../together/presentation/talk_later_chip.dart';

/// The head of a conversation under a result: its name on the left, the
/// quiet "Sonra konuşalım mı?" on the right (it wraps under the name at
/// large text instead of squeezing either). The same on the thread screen
/// and under an answer.
class ConversationHeader extends StatelessWidget {
  const ConversationHeader({super.key, required this.activityId});

  final String activityId;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          Semantics(
            header: true,
            child: Text(
              context.l10n.discussThreadLabel,
              style: AtType.section.copyWith(color: context.at.ivory),
            ),
          ),
          TalkLaterChip(activityId: activityId),
        ],
      ),
    );
  }
}
