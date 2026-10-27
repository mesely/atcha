import 'package:flutter/material.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../discuss/presentation/widgets/konus_row.dart' show KonusTime;
import '../../../notifications/presentation/widgets/activity_nudge.dart';
import '../../../play/domain/together.dart';
import '../../../play/presentation/play_format.dart';

/// One open activity ("Sıra sende"), in the app's one list grammar: its art
/// on the left, the title in the middle, the time at the top right and whose
/// move it is below. Only a row that needs you carries the rose dot.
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
    final at = context.at;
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
          child: AtRow(
            title: title,
            meta: kind,
            sub: status,
            hue: activity.kind == TogetherKind.guide ? AtHue.cini : AtHue.lav,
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
            trailing: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                KonusTime(
                  key: const ValueKey('together-time'),
                  at: activity.at,
                ),
                if (activity.needsYou) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: at.hue(AtHue.rose).deep,
                    ),
                  ),
                ],
              ],
            ),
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
