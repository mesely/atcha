import 'package:flutter/material.dart';

import '../../../../core/time/relative_activity_time.dart';
import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../notifications/presentation/widgets/activity_nudge.dart';
import '../../../play/domain/together.dart';
import '../../../play/presentation/play_format.dart';

/// One open activity ("Sıra sende"), in the app's one list grammar: its art
/// on the left, the title in the middle, the time at the top right and whose
/// move it is below. Only a row that needs you takes the tonal ground.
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
    final colors = context.colors;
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
    final family = AtchaFamily.fromKey(activity.gameTypeId);
    final accent = activity.kind == TogetherKind.guide
        ? colors.hue(AtchaHue.journey).ink
        : family == null
        ? colors.hue(AtchaHue.play).ink
        : colors.family(family).ink;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InboxRow(
          onPressed: onPressed,
          semanticLabel: l10n.togetherSemantics(kind, title, status),
          highlighted: activity.needsYou,
          emphasis: activity.needsYou,
          last: true,
          overline: kind,
          overlineColor: accent,
          time: RelativeActivityLabel(
            key: const ValueKey('together-time'),
            at: activity.at,
          ),
          title: title,
          preview: status,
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
