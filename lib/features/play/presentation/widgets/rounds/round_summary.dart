import 'package:flutter/material.dart';

import '../../../../../core/text/tr_case.dart';
import '../../../../../design/art/art.dart';
import '../../../../../design/design.dart';
import '../../../../question/domain/activity_item.dart';
import '../../../../question/domain/item_outcome.dart';
import '../../../domain/game_session.dart';
import '../../../domain/round_result.dart';
import '../../play_format.dart';
import '../../play_providers.dart';
import 'round_look.dart';

/// The last card of the deck: what the round taught you, never who won.
/// Prediction rounds lead with the discoveries ("3 yeni şey öğrendiniz")
/// and collect what you learned about each other; matching rounds say
/// where you landed together and keep the splits as things worth talking
/// about. No ranking, no compatibility score.
class RoundSummary extends StatelessWidget {
  const RoundSummary({
    super.key,
    required this.data,
    required this.session,
    required this.look,
    required this.myName,
    required this.partnerName,
  });

  final GameRoundData data;

  /// The round with your local verdicts applied.
  final GameSession session;
  final RoundLook look;
  final String myName;
  final String partnerName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final world = look.world(context);
    final result = RoundResult.of(session);
    final prediction = result.isPrediction;

    final String headline;
    if (prediction) {
      final judging = result.pendingJudgements > 0 && result.surprises == 0;
      headline = judging
          ? l10n.sessionResultsJudging
          : l10n.sessionDiscoveries(result.surprises);
    } else {
      headline = result.mode == CompareMode.who
          ? l10n.sessionSameWhoHeadline(result.same, result.compared)
          : l10n.sessionSameHeadline(result.same, result.compared);
    }

    final notes = <Widget>[];
    for (final item in session.items) {
      final o = session.outcomes[item.id];
      if (o == null) continue;
      final mine = data.mine(item.id)?.value;
      final theirs = data.partner(item.id)?.value;
      String text(AnswerValue? v, {required bool mineSide}) => v == null
          ? ''
          : roundAnswerText(
              context,
              item,
              v,
              answererName: mineSide ? myName : partnerName,
              otherName: mineSide ? partnerName : myName,
            );
      if (prediction) {
        if (o.myPrediction == PredictionResult.miss) {
          notes.add(
            _Note(
              about: l10n.deckLearnedAbout(partnerName),
              role: AvatarRole.partner,
              name: partnerName,
              prompt: localized(context, item.prompt),
              text: text(theirs, mineSide: false),
            ),
          );
        }
        if (o.partnerPrediction == PredictionResult.miss) {
          notes.add(
            _Note(
              about: l10n.deckLearnedAboutYou(partnerName),
              role: AvatarRole.you,
              name: myName,
              prompt: localized(context, item.prompt),
              text: text(mine, mineSide: true),
            ),
          );
        }
      } else if (o.same == false) {
        notes.add(
          _Note(
            about: l10n.deckTalkAbout,
            role: null,
            name: '',
            prompt: localized(context, item.prompt),
            text: [
              l10n.deckSaid(myName, text(mine, mineSide: true)),
              l10n.deckSaid(partnerName, text(theirs, mineSide: false)),
            ].join('\n'),
          ),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AtchaSpace.lg),
        Center(
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              PairedAvatars(
                yourName: myName,
                partnerName: partnerName,
                size: 56,
              ),
              Positioned(
                right: -56,
                top: -24,
                child: ArtObject(
                  look.object,
                  size: 72,
                  tilt: 12,
                  glowColor: world.ink,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AtchaSpace.xl),
        Text(
          trUpper(l10n.deckSummaryEyebrow),
          textAlign: TextAlign.center,
          style: type.overline.copyWith(color: world.ink),
        ),
        const SizedBox(height: AtchaSpace.md),
        Semantics(
          header: true,
          child: Text(
            headline,
            textAlign: TextAlign.center,
            style: type.moment.copyWith(color: colors.textPrimary),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        const SizedBox(height: AtchaSpace.md),
        if (prediction && result.togetherOutOf > 0)
          Text(
            l10n.sessionTogether(
              formatHalfPoints(result.togetherHalfPoints),
              result.togetherOutOf,
            ),
            textAlign: TextAlign.center,
            style: type
                .tabular(type.callout)
                .copyWith(color: colors.textSecondary),
          )
        else if (!prediction)
          Text(
            l10n.sessionDifferentNote(result.compared - result.same),
            textAlign: TextAlign.center,
            style: type.callout.copyWith(color: colors.textSecondary),
          ),
        if (result.pendingJudgements > 0) ...[
          const SizedBox(height: AtchaSpace.sm),
          Text(
            l10n.sessionPendingJudge(result.pendingJudgements),
            textAlign: TextAlign.center,
            style: type.caption.copyWith(color: colors.rose),
          ),
        ],
        const SizedBox(height: AtchaSpace.x2l),
        if (notes.isNotEmpty) ...[
          Text(
            prediction ? l10n.deckLearnedTitle : l10n.deckTalkTitle,
            style: type.title3.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: AtchaSpace.md),
          for (final (i, note) in notes.indexed) ...[
            if (i > 0) const SizedBox(height: AtchaSpace.md),
            Transform.rotate(angle: i.isEven ? -0.008 : 0.008, child: note),
          ],
        ] else
          Text(
            prediction ? l10n.deckNothingNew : l10n.sessionDifferentNote(0),
            textAlign: TextAlign.center,
            style: type.body.copyWith(color: colors.textSecondary),
          ),
      ],
    );
  }
}

/// One thing learned: whose it is, the question, the answer, on a slip of
/// paper.
class _Note extends StatelessWidget {
  const _Note({
    required this.about,
    required this.role,
    required this.name,
    required this.prompt,
    required this.text,
  });

  final String about;
  final AvatarRole? role;
  final String name;
  final String prompt;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return PaperCard(
      padding: const EdgeInsets.all(AtchaSpace.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (role != null) ...[
            Avatar(initial: name, role: role!, size: 28),
            const SizedBox(width: AtchaSpace.md),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  about,
                  style: type.caption.copyWith(color: colors.roseDeep),
                ),
                const SizedBox(height: AtchaSpace.xs),
                Text(
                  prompt,
                  style: type.subhead.copyWith(color: colors.onPaperSecondary),
                ),
                const SizedBox(height: AtchaSpace.xs),
                Text(
                  text,
                  style: type.bodyStrong.copyWith(color: colors.onPaper),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
