import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../../design/design.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../onboarding/presentation/widgets/flow_layout.dart';
import '../../domain/invite.dart';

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

/// The user's own link as the board draws it on the invite paper: a recessed
/// veil with the link in medium ink and a copy icon at its end. The whole row
/// copies; once copied it says so in place for a moment.
class InviteLinkField extends StatelessWidget {
  const InviteLinkField({
    super.key,
    required this.invite,
    required this.onCopy,
    this.copied = false,
  });

  final InviteCode invite;
  final VoidCallback onCopy;

  /// Just copied: the row confirms itself in place.
  final bool copied;

  /// `atcha.app/i/K7QM2XAB`: the link without its scheme.
  static String display(String code) {
    final link = inviteLink(code);
    return '${link.host}${link.path}';
  }

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    return AtchaPressable(
      onPressed: onCopy,
      borderRadius: BorderRadius.circular(14),
      semanticLabel: copied ? l10n.connectCopied : l10n.connectCopyLink,
      excludeChildSemantics: true,
      pressScale: 0.99,
      minSize: const Size(44, 44),
      focusRingColor: at.ink,
      builder: (context, state) => Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: at.ink.withValues(alpha: .06),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Expanded(
              // The whole link, always: large text shrinks it to fit (a link
              // has nowhere to break).
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  copied ? l10n.connectCopied : display(invite.code),
                  maxLines: 1,
                  textScaler: MediaQuery.textScalerOf(context)
                      .clamp(maxScaleFactor: 1.4),
                  style: AtType.small.copyWith(
                    color: at.ink,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            AtIcon(
              copied ? AtIcons.check : AtIcons.copy,
              size: 20,
              color: at.ink2,
            ),
          ],
        ),
      ),
    );
  }
}

/// The small right-hand line of the invite paper's head: the last day the
/// link works.
class InviteExpiry extends StatelessWidget {
  const InviteExpiry({super.key, required this.expiresAt});

  final DateTime expiresAt;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final day = DateFormat.MMMMd(Localizations.localeOf(context).toString())
        .format(expiresAt);
    return Text(
      l10n.connectValidUntilShort(day),
      style: AtType.cap.copyWith(color: context.at.ink3),
    );
  }
}

/// "Hilal size bir soru bıraktı.": recognition before commitment. The
/// inviter's name in the serif, the invite on its taped paper with the pair
/// looking over its edge, "Katıl" and the way out under it.
class InvitePreviewView extends StatelessWidget {
  const InvitePreviewView({
    super.key,
    required this.preview,
    required this.onJoin,
    required this.otherLabel,
    required this.onOther,
    this.joining = false,
    this.joinEnabled = true,
    this.problem,
  });

  final InvitePreview preview;
  final VoidCallback onJoin;
  final bool joining;
  final bool joinEnabled;

  /// The way out: another code, or the day's page.
  final String otherLabel;
  final VoidCallback? onOther;

  /// Why joining did not work, in words, under the button.
  final JoinProblem? problem;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final inviter = preview.inviterFirstName;
    final failure = problem == null ? null : joinProblemCopy(problem!, l10n);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        FlowHeader(
          title: inviter.isEmpty
              ? l10n.connectInvitedYouAnonymous
              : l10n.connectInvitedYou(inviter),
          body: l10n.connectJoinBody,
          bodyMaxWidth: 320,
        ),
        SizedBox(height: flowCardGap(context)),
        FlowCard(
          eyebrow: l10n.connectInviterEyebrow,
          peekAlt: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: at.ink.withValues(alpha: .06),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    AtIcon(AtIcons.heart, size: 20, color: at.ink2),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        inviter.isEmpty ? l10n.appName : inviter,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AtType.body.copyWith(
                          color: at.ink,
                          fontWeight: FontWeight.w500,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              if (failure != null) ...[
                PaperNote('${failure.title} ${failure.body}', problem: true),
                const SizedBox(height: 14),
              ],
              FlowButton(
                label: l10n.connectJoin,
                onPressed: joinEnabled && !joining ? onJoin : null,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Center(child: AtLink(otherLabel, onPressed: joining ? null : onOther)),
      ],
    );
  }
}

/// A join problem under a field on paper.
class PaperProblem extends StatelessWidget {
  const PaperProblem({super.key, required this.problem});

  final JoinProblem problem;

  @override
  Widget build(BuildContext context) {
    final copy = joinProblemCopy(problem, context.l10n);
    return PaperNote('${copy.title} ${copy.body}', problem: true);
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

/// A full-screen explanation of why joining did not work: one paper-cut
/// object that sets the tone (a moon for "a little later", a key that does
/// not fit; never an alarm), a title and one sentence, on the taped paper, and
/// the single way forward as the paper's button ([action]) with the others
/// under it ([links]).
class JoinProblemView extends StatelessWidget {
  const JoinProblemView({
    super.key,
    required this.problem,
    required this.action,
    this.links = const [],
  });

  final JoinProblem problem;
  final Widget action;
  final List<Widget> links;

  static const double objectSize = 72;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final copy = joinProblemCopy(problem, context.l10n);
    final (String object, AtHue hue) = switch (problem) {
      JoinProblem.expired || JoinProblem.rateLimited => ('moon', AtHue.lav),
      JoinProblem.invalid ||
      JoinProblem.malformed ||
      JoinProblem.unavailable => ('key', AtHue.kraft),
      JoinProblem.own => ('letter', AtHue.saffron),
      JoinProblem.alreadyConnected => ('ring', AtHue.nar),
      JoinProblem.offline => ('mend', AtHue.sage),
      JoinProblem.unknown => ('bell', AtHue.coral),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 24),
        FlowCard(
          peek: false,
          tape: hue,
          tapeLeft: null,
          tapeTilt: -4,
          padding: const EdgeInsets.fromLTRB(22, 28, 22, 20),
          child: Semantics(
            liveRegion: true,
            container: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: AtSticker(
                    tilt: -6,
                    child: AtObject(object, hue, size: objectSize),
                  ),
                ),
                const SizedBox(height: 18),
                Semantics(
                  header: true,
                  child: Text(
                    copy.title,
                    textAlign: TextAlign.center,
                    textScaler: AtchaType.displayScaler(context),
                    style: AtType.h3.copyWith(color: at.ink),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  copy.body,
                  textAlign: TextAlign.center,
                  style: AtType.small.copyWith(color: at.ink2),
                ),
                const SizedBox(height: 20),
                action,
              ],
            ),
          ),
        ),
        if (links.isNotEmpty) const SizedBox(height: 8),
        ...links,
      ],
    );
  }
}
