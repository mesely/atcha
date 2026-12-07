import 'package:flutter/material.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../discuss/presentation/widgets/konus_row.dart' show KonusTime;
import '../../../notifications/presentation/widgets/activity_nudge.dart';
import '../../../play/domain/together.dart';
import '../../../play/presentation/play_format.dart';
import 'inbox_line.dart';

/// One open activity ("Sıra sende"), in the app's one list grammar: its art
/// on the left, the title in the middle, the time on the title's line and
/// whose move it is below. Only a row that needs you carries the rose dot.
class TogetherRow extends StatelessWidget {
  const TogetherRow({
    super.key,
    required this.activity,
    required this.partnerName,
    required this.onPressed,
  });

  final TogetherActivity activity;
  final String partnerName;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final kind = switch (activity.kind) {
      TogetherKind.quiz => l10n.togetherKindQuiz,
      TogetherKind.game => l10n.togetherKindGame,
      TogetherKind.guide => l10n.togetherKindGuide,
    };
    final status = switch (activity.state) {
      TogetherState.partnerStarted => l10n.togetherPartnerStarted(partnerName),
      TogetherState.yourPartLeft => l10n.togetherYouStarted,
      TogetherState.partnerNext => l10n.togetherPartnerNext(partnerName),
      TogetherState.resultsReady => l10n.togetherResultsReady,
    };
    final title = localized(context, activity.title);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: l10n.togetherSemantics(kind, title, status),
          button: true,
          excludeSemantics: true,
          onTap: onPressed,
          child: InboxLine(
            title: title,
            meta: kind,
            sub: status,
            // Bespoke family/guide art only (never the emoji-like objects);
            // AtchaArt reserves the size while it decodes.
            leading: SizedBox(
              width: 56,
              height: 56,
              child: AtchaArt(
                activity.kind == TogetherKind.guide
                    ? AtchaArtwork.forGuideArt(activity.art)
                    : AtchaArtwork.forGameType(activity.gameTypeId) ??
                          AtchaArtwork.miniQuiz,
                maxHeight: 56,
              ),
            ),
            time: KonusTime(
              key: const ValueKey('together-time'),
              at: activity.at,
              firm: true,
            ),
            dot: activity.needsYou,
            onPressed: onPressed,
          ),
        ),
        if (activity.canNudge)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: ActivityNudge(activityId: activity.id),
          ),
      ],
    );
  }
}
