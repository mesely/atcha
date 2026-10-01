import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../design/design.dart';
import '../../../../l10n/generated/app_localizations.dart';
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

/// The user's own code, set large so it can be read aloud, with its expiry
/// and a copy action.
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

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    return AtchaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Eyebrow(l10n.connectCodeEyebrow),
          const SizedBox(height: AtchaSpace.lg),
          Semantics(
            label: l10n.connectCodeSemantics(spellInviteCode(invite.code)),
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
                      color: colors.textPrimary,
                      letterSpacing: AtchaSpace.xs / 2,
                    ),
              ),
            ),
          ),
          const SizedBox(height: AtchaSpace.lg),
          Container(height: AtchaSpace.hairline, color: colors.borderSubtle),
          const SizedBox(height: AtchaSpace.xs),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.connectValidUntil(invite.expiresAt),
                  style: type.caption.copyWith(color: colors.textTertiary),
                ),
              ),
              const SizedBox(width: AtchaSpace.sm),
              Transform.translate(
                // Lines the label up with the card's text edge.
                offset: const Offset(AtchaSpace.md, 0),
                child: Semantics(
                  liveRegion: copied,
                  child: AtchaButton.tertiary(
                    label: copied ? l10n.connectCopied : l10n.connectCopy,
                    icon: copied ? AtchaIcons.check : AtchaIcons.copy,
                    compact: true,
                    onPressed: onCopy,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// "Hilal seni davet etti.": recognition before commitment. The mark shows
/// the two of you already overlapping.
class InvitePreviewView extends StatelessWidget {
  const InvitePreviewView({
    super.key,
    required this.yourName,
    required this.preview,
  });

  final String yourName;
  final InvitePreview preview;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final inviter = preview.inviterFirstName;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        PairMark(
          size: AtchaSpace.x3l + AtchaSpace.sm,
          yourName: yourName,
          partnerName: inviter.isEmpty ? null : inviter,
          reserveTravel: false,
        ),
        const SizedBox(height: AtchaSpace.x2l),
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(
            inviter.isEmpty
                ? l10n.connectInvitedYouAnonymous
                : l10n.connectInvitedYou(inviter),
            textScaler: AtchaType.displayScaler(context),
            style: type.display.copyWith(color: colors.textPrimary),
          ),
        ),
        const SizedBox(height: AtchaSpace.md),
        Text(
          l10n.connectJoinBody,
          style: type.body.copyWith(color: colors.textSecondary),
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

/// A full-screen explanation of why joining didn't work. The screen adds
/// the single way forward as its primary action.
class JoinProblemView extends StatelessWidget {
  const JoinProblemView({super.key, required this.problem});

  final JoinProblem problem;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final copy = joinProblemCopy(problem, context.l10n);
    return Semantics(
      liveRegion: true,
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            switch (problem) {
              JoinProblem.offline => AtchaIcons.offline,
              // States of the couple, not failures: no alarm.
              JoinProblem.own || JoinProblem.alreadyConnected => AtchaIcons.us,
              _ => AtchaIcons.failed,
            },
            size: AtchaIcons.scaled(context, AtchaIcons.size),
            color: colors.textSecondary,
          ),
          const SizedBox(height: AtchaSpace.xl),
          Semantics(
            header: true,
            child: Text(
              copy.title,
              textScaler: AtchaType.displayScaler(context),
              style: type.headline.copyWith(color: colors.textPrimary),
            ),
          ),
          const SizedBox(height: AtchaSpace.md),
          Text(
            copy.body,
            style: type.body.copyWith(color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}
