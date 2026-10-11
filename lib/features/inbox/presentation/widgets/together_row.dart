import 'package:flutter/material.dart';

import '../../../../core/time/relative_activity_time.dart';
import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../notifications/presentation/widgets/activity_nudge.dart';
import '../../../play/domain/together.dart';
import '../../../play/presentation/play_format.dart';

/// One open activity ("Sıra sende"): its art, the title, whose move and
/// when the partner last really acted.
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
    final type = context.type;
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
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: l10n.togetherSemantics(kind, title, status),
      borderRadius: AtchaRadius.lgAll,
      builder: (context, state) => Container(
        padding: const EdgeInsets.fromLTRB(
          AtchaSpace.md,
          AtchaSpace.md,
          AtchaSpace.sm,
          AtchaSpace.md,
        ),
        decoration: BoxDecoration(
          color: colors.surfaceElevated.withValues(alpha: 0.55),
          borderRadius: AtchaRadius.lgAll,
          border: Border.all(
            color: activity.needsYou
                ? colors.rose.withValues(alpha: 0.45)
                : colors.borderSubtle,
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 64,
              height: 56,
              // Bespoke family/guide art only (never the emoji-like objects);
              // AtchaArt reserves the size while it decodes.
              child: AtchaArt(
                activity.kind == TogetherKind.guide
                    ? AtchaArtwork.forGuideArt(activity.art)
                    : AtchaArtwork.forGameType(activity.gameTypeId) ??
                          AtchaArtwork.miniQuiz,
                maxHeight: 56,
              ),
            ),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    kind,
                    style: type.caption.copyWith(color: colors.textTertiary),
                  ),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: type.headline.copyWith(color: colors.textPrimary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    status,
                    style: type.footnote.copyWith(
                      color: activity.needsYou
                          ? colors.rose
                          : colors.textSecondary,
                    ),
                  ),
                  if (activity.partnerActionAt != null)
                    RelativeActivityLabel(at: activity.partnerActionAt!),
                  if (activity.canNudge) ActivityNudge(activityId: activity.id),
                ],
              ),
            ),
            Icon(
              AtchaIcons.chevron,
              size: AtchaIcons.scaled(context, 18),
              color: colors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}
