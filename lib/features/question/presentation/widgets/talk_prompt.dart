import 'package:flutter/material.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';

/// "Bunu konuşun": the curated follow-up handed out after a reveal, as a
/// warm invitation to keep talking. Glass, so it sits beside the paper
/// without competing with it; the speech balloon leans in from the corner.
class TalkPromptCard extends StatelessWidget {
  const TalkPromptCard({super.key, required this.question});

  final String question;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    const art = AtchaSpace.x5l;
    return Semantics(
      container: true,
      label: '${l10n.talkTitle}. $question',
      excludeSemantics: true,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: AtchaSpace.lg),
            child: GlassSurface(
              padding: const EdgeInsets.fromLTRB(
                AtchaSpace.xl,
                AtchaSpace.xl,
                AtchaSpace.xl,
                AtchaSpace.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: art * 0.7),
                    child: Row(
                      children: [
                        Icon(
                          AtchaIcons.talk,
                          size: AtchaIcons.scaled(
                            context,
                            AtchaIcons.sizeSmall,
                          ),
                          color: colors.rose,
                        ),
                        const SizedBox(width: AtchaSpace.sm),
                        Flexible(
                          child: Eyebrow(l10n.talkTitle, color: colors.rose),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AtchaSpace.md),
                  Text(
                    question,
                    style: type.quote.copyWith(color: colors.textPrimary),
                  ),
                  const SizedBox(height: AtchaSpace.md),
                  Text(
                    l10n.talkHint,
                    style: type.footnote.copyWith(color: colors.textTertiary),
                  ),
                ],
              ),
            ),
          ),
          const PositionedDirectional(
            top: -AtchaSpace.md,
            end: AtchaSpace.sm,
            child: ArtObject(AtchaObject.speechBalloon, size: art, tilt: 10),
          ),
        ],
      ),
    );
  }
}
