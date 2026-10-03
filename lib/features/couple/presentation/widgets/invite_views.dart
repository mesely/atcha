import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../onboarding/presentation/widgets/flow_layout.dart';
import '../../domain/invite.dart';
import 'pair_mark.dart';

/// Normalizes as the user types or pastes (see [normalizeInviteCode]).
class InviteCodeInputFormatter extends TextInputFormatter {
  const InviteCodeInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = normalizeInviteCode(newValue.text);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// The user's own code as a share card: the pairing scene leaning over an
/// ivory paper ticket, the code set large in wine ink so it can be read
/// aloud, its expiry and a copy action.
class InviteCodeCard extends StatelessWidget {
  const InviteCodeCard({
    super.key,
    required this.invite,
    required this.onCopy,
    this.copied = false,
  });

  final InviteCode invite;
  final VoidCallback onCopy;

  /// Just copied: the action confirms itself in place.
  final bool copied;

  /// How far the scene overlaps the top of the paper.
  static const double sceneOverlap = AtchaSpace.x2l;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final height = MediaQuery.sizeOf(context).height;
    // The scene gives way on short screens; the code never does.
    final sceneWidth = (height * 0.3).clamp(
      AtchaSpace.x5l * 2,
      AtchaSpace.x5l * 3 + AtchaSpace.xl,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: AtchaArt(
            AtchaArtwork.invite,
            width: sceneWidth,
            maxHeight: sceneWidth * 0.9,
            fallback: AtchaScene(AtchaIllustration.connect, width: sceneWidth),
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -sceneOverlap),
          child: PaperCard(
            stack: 1,
            padding: const EdgeInsets.fromLTRB(
              AtchaSpace.xl,
              AtchaSpace.lg,
              AtchaSpace.lg,
              AtchaSpace.sm,
            ),
            child: Builder(
              builder: (context) {
                final type = context.type;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Eyebrow(l10n.connectCodeEyebrow)),
                        const AtchaScene(
                          AtchaIllustration.markWine,
                          width: AtchaSpace.x2l,
                        ),
                      ],
                    ),
                    const SizedBox(height: AtchaSpace.md),
                    Semantics(
                      label: l10n.connectCodeSemantics(
                        spellInviteCode(invite.code),
                      ),
                      excludeSemantics: true,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          formatInviteCode(invite.code),
                          maxLines: 1,
                          textScaler: AtchaType.displayScaler(context),
                          style: type
                              .tabular(type.display)
                              .copyWith(
                                color: context.ink,
                                letterSpacing: AtchaSpace.xs,
                              ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AtchaSpace.md),
                    Container(
                      height: AtchaSpace.hairline,
                      color: context.hairline,
                    ),
                    const SizedBox(height: AtchaSpace.xs),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final validity = Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 1),
                              child: Icon(
                                AtchaIcons.waiting,
                                size: AtchaIcons.scaled(
                                  context,
                                  AtchaIcons.sizeSmall,
                                ),
                                color: context.inkTertiary,
                              ),
                            ),
                            const SizedBox(width: AtchaSpace.xs),
                            Expanded(
                              child: Text(
                                l10n.connectValidUntil(invite.expiresAt),
                                style: type.caption.copyWith(
                                  color: context.inkTertiary,
                                ),
                              ),
                            ),
                          ],
                        );
                        final copy = Semantics(
                          liveRegion: copied,
                          child: AtchaButton.tertiary(
                            label: copied
                                ? l10n.connectCopied
                                : l10n.connectCopy,
                            icon: copied ? AtchaIcons.check : AtchaIcons.copy,
                            compact: true,
                            haptic: AtchaHaptic.selection,
                            onPressed: onCopy,
                          ),
                        );
                        // Large text or a narrow ticket: the expiry gets
                        // the full line and the action sits under it,
                        // instead of both squeezing into one row.
                        final stacked =
                            MediaQuery.textScalerOf(context).scale(13) > 19.5 ||
                            constraints.maxWidth < 220;
                        if (stacked) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(height: AtchaSpace.xs),
                              validity,
                              const SizedBox(height: AtchaSpace.xs),
                              Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: copy,
                              ),
                            ],
                          );
                        }
                        return Row(
                          children: [
                            Expanded(child: validity),
                            const SizedBox(width: AtchaSpace.sm),
                            copy,
                          ],
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// "Hilal seni davet etti.": recognition before commitment. The two of you
/// already overlap in the mark, lit from behind, and the line is set in
/// the serif: an invitation is one of the story's moments.
class InvitePreviewView extends StatelessWidget {
  const InvitePreviewView({
    super.key,
    required this.yourName,
    required this.preview,
  });

  final String yourName;
  final InvitePreview preview;

  static const double markSize = AtchaSpace.x5l + AtchaSpace.sm;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final inviter = preview.inviterFirstName;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FlowGlow(
          color: colors.champagne,
          strength: 0.22,
          child: Padding(
            padding: const EdgeInsets.all(AtchaSpace.xl),
            child: PairMark(
              size: markSize,
              yourName: yourName,
              partnerName: inviter.isEmpty ? null : inviter,
              lens: 1,
              reserveTravel: false,
            ),
          ),
        ),
        const SizedBox(height: AtchaSpace.lg),
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(
            inviter.isEmpty
                ? l10n.connectInvitedYouAnonymous
                : l10n.connectInvitedYou(inviter),
            textAlign: TextAlign.center,
            textScaler: AtchaType.displayScaler(context),
            style: type.moment.copyWith(color: colors.textPrimary),
          ),
        ),
        const SizedBox(height: AtchaSpace.md),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AtchaSpace.x5l * 4),
          child: Text(
            l10n.connectJoinBody,
            textAlign: TextAlign.center,
            style: type.body.copyWith(color: colors.textSecondary),
          ),
        ),
      ],
    );
  }
}

/// Title and one sentence for each [JoinProblem].
({String title, String body}) joinProblemCopy(
  JoinProblem problem,
  AppLocalizations l10n,
) => switch (problem) {
  JoinProblem.invalid => (
    title: l10n.joinProblemInvalidTitle,
    body: l10n.joinProblemInvalidBody,
  ),
  JoinProblem.malformed => (
    title: l10n.joinProblemMalformedTitle,
    body: l10n.joinProblemMalformedBody,
  ),
  JoinProblem.expired => (
    title: l10n.joinProblemExpiredTitle,
    body: l10n.joinAskNewCode,
  ),
  JoinProblem.own => (
    title: l10n.joinProblemOwnTitle,
    body: l10n.joinProblemOwnBody,
  ),
  JoinProblem.alreadyConnected => (
    title: l10n.joinProblemConnectedTitle,
    body: l10n.joinProblemConnectedBody,
  ),
  JoinProblem.unavailable => (
    title: l10n.joinProblemUnavailableTitle,
    body: l10n.joinAskNewCode,
  ),
  JoinProblem.rateLimited => (
    title: l10n.joinProblemRateLimitedTitle,
    body: l10n.joinProblemRateLimitedBody,
  ),
  JoinProblem.offline => (
    title: l10n.joinProblemOfflineTitle,
    body: l10n.joinProblemOfflineBody,
  ),
  JoinProblem.unknown => (title: l10n.errorTitle, body: l10n.failureUnknown),
};

/// A full-screen explanation of why joining didn't work: one piece of art
/// that sets the tone (an hourglass for an expired code, the two circles
/// for states of the couple, never an alarm), a title and one sentence.
/// The screen adds the single way forward as its primary action.
class JoinProblemView extends StatelessWidget {
  const JoinProblemView({super.key, required this.problem});

  final JoinProblem problem;

  static const double artSize = AtchaSpace.x5l + AtchaSpace.x2l;
  static const double sceneWidth = AtchaSpace.x5l * 3;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final copy = joinProblemCopy(problem, context.l10n);
    final Widget art = switch (problem) {
      JoinProblem.expired || JoinProblem.rateLimited => ArtObject(
        AtchaObject.hourglass,
        size: artSize,
        glowColor: colors.champagne,
      ),
      JoinProblem.invalid || JoinProblem.malformed || JoinProblem.unavailable =>
        const ArtObject(AtchaObject.magnifyingGlass, size: artSize),
      JoinProblem.own => const AtchaScene(
        AtchaIllustration.connect,
        width: sceneWidth,
      ),
      JoinProblem.alreadyConnected => const AtchaScene(
        AtchaIllustration.connected,
        width: sceneWidth,
      ),
      JoinProblem.offline => const AtchaScene(
        AtchaIllustration.offline,
        width: sceneWidth,
      ),
      JoinProblem.unknown => const AtchaScene(
        AtchaIllustration.error,
        width: sceneWidth,
      ),
    };
    return Semantics(
      liveRegion: true,
      container: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          art,
          const SizedBox(height: AtchaSpace.xl),
          Semantics(
            header: true,
            child: Text(
              copy.title,
              textAlign: TextAlign.center,
              textScaler: AtchaType.displayScaler(context),
              style: type.title1.copyWith(color: colors.textPrimary),
            ),
          ),
          const SizedBox(height: AtchaSpace.md),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AtchaSpace.x5l * 4),
            child: Text(
              copy.body,
              textAlign: TextAlign.center,
              style: type.body.copyWith(color: colors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
