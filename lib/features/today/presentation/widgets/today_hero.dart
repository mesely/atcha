import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../question/domain/activity_item.dart';
import '../../../question/presentation/format_identity.dart';
import '../../../question/presentation/widgets/envelope.dart';
import '../../../question/presentation/widgets/save_toggle.dart';
import '../../domain/today_card_state.dart';
import 'hero_faces.dart';
import 'presence.dart';

/// Today's hero: one ivory paper on a lit stage, dressed for the day's
/// format, that walks the whole ritual in place.
///
///   invite   the format's own composition (a split, a scale, a ticket, a
///            polaroid, a quote) and one action
///   sealed   your envelope beside your partner's empty, breathing slot
///   ready    both envelopes, lit: open them together
///   revealed the two answers as two voices, then reactions
///
/// The paper's foot always says who is where (avatars and one line).
class TodayHero extends StatelessWidget {
  const TodayHero({
    super.key,
    required this.card,
    required this.item,
    required this.eyebrow,
    required this.prompt,
    required this.yourName,
    required this.partnerName,
    required this.onAnswer,
    required this.onReveal,
    required this.onOpen,
    required this.onEdit,
    this.onPick,
    this.onPredict,
    this.onRetry,
    this.onToggleSave,
    this.saved = false,
    this.yourText,
    this.partnerText,
    this.same,
    this.myReaction,
    this.partnerReaction,
    this.partnerNote,
  });

  final TodayCardState card;
  final ActivityItem item;

  /// Register parts after the format's name (`Hafif`).
  final List<String> eyebrow;
  final String prompt;

  /// Your real first name: the initial on your avatar (never "Sen").
  final String yourName;
  final String partnerName;

  /// Your answer as quoted (pending or delivered).
  final String? yourText;

  /// Your partner's answer; the server only returns it after the reveal.
  final String? partnerText;

  /// Both picked the same (structured formats, after the reveal).
  final bool? same;
  final AtchaReaction? myReaction;
  final AtchaReaction? partnerReaction;
  final String? partnerNote;
  final bool saved;

  final VoidCallback onAnswer;

  /// Tapping an option right on the paper: opens the composer with it
  /// already chosen.
  final ValueChanged<AnswerValue>? onPick;
  final VoidCallback onReveal;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback? onPredict;
  final VoidCallback? onRetry;
  final VoidCallback? onToggleSave;

  DailyFace get face => DailyFace.of(item);

  bool get _invite => switch (card.stage) {
    TodayStage.neitherAnswered || TodayStage.partnerAnswered => true,
    TodayStage.partnerNotLinked => !card.myAnswered,
    _ => false,
  };

  bool get _revealed =>
      card.stage == TodayStage.revealed || card.stage == TodayStage.reacted;

  /// The bespoke art for this moment of the ritual: the day's question
  /// while it waits for answers, the sealed letter while yours waits for
  /// theirs, the opening shell when both can open. Null after the reveal
  /// (the answers are the picture then) and for the polaroid, which is its
  /// own picture.
  AtchaArtwork? get _stageArt {
    if (_revealed) return null;
    if (card.stage == TodayStage.bothAnswered) return AtchaArtwork.reveal;
    if (_invite) {
      return face == DailyFace.memoryPrompt ? null : _faceArt;
    }
    return AtchaArtwork.waitingSealed;
  }

  /// The face's own art once built (#13–#22); until then every face shows
  /// the daily question's (#11/#12).
  AtchaArtwork get _faceArt => switch (face) {
    DailyFace.question || DailyFace.memoryPrompt => AtchaArtwork.dailyQuestion,
    DailyFace.prediction => AtchaArtwork.prediction,
    DailyFace.wouldYouRather => AtchaArtwork.miniQuiz,
    DailyFace.checkIn => AtchaArtwork.checkIn,
    DailyFace.tinyChallenge => AtchaArtwork.tinyChallenge,
    DailyFace.conversation => AtchaArtwork.conversation,
  };

  /// Tallest the stage art gets: a band above the paper that leaves the
  /// paper's action above the fold on a small phone.
  static const double stageArtMaxHeight = 190;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = face.accent(colors);
    final ready = card.stage == TodayStage.bothAnswered;
    const artSize = AtchaSpace.x5l + AtchaSpace.x2l;
    final polaroid = _invite && face == DailyFace.memoryPrompt;
    // One focal point: where the bespoke art stands above the paper, the
    // object leaning over its corner steps aside.
    final variant = context.colors.variant;
    var stageArt = _stageArt;
    if (stageArt != null && !stageArt.isBuilt(variant) && _invite) {
      stageArt = AtchaArtwork.dailyQuestion;
    }
    final bespoke = stageArt != null && stageArt.isBuilt(variant);
    final corner = !polaroid && !bespoke;

    final paper = PaperCard(
      stack: ready ? 2 : (_revealed ? 0 : 1),
      tilt: polaroid ? -0.012 : 0,
      borderRadius: polaroid ? AtchaRadius.smAll : AtchaRadius.lgAll,
      onPressed: card.stage == TodayStage.reacted ? onOpen : null,
      semanticHint: card.stage == TodayStage.reacted
          ? context.l10n.todayViewAnswers
          : null,
      padding: EdgeInsets.fromLTRB(
        AtchaSpace.xl,
        polaroid ? AtchaSpace.lg : AtchaSpace.xl,
        AtchaSpace.xl,
        AtchaSpace.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (polaroid) ...[
            PolaroidWindow(object: face.object, accent: accent),
            const SizedBox(height: AtchaSpace.lg),
          ],
          Padding(
            // Leave the corner to the art object that leans over it.
            padding: EdgeInsetsDirectional.only(
              end: corner ? artSize * 0.55 : 0,
            ),
            child: _FaceEyebrow(face: face, parts: eyebrow, accent: accent),
          ),
          const SizedBox(height: AtchaSpace.lg),
          _body(context),
          const SizedBox(height: AtchaSpace.xl),
          _Foot(
            presence: _presence(context),
            action: _action(context),
            trailing: _revealed && onToggleSave != null
                ? SaveToggle(saved: saved, onPressed: onToggleSave!)
                : null,
          ),
        ],
      ),
    );

    final staged = Stack(
      clipBehavior: Clip.none,
      children: [
        // The stage light: the format's hue pooled behind the paper.
        Positioned(
          left: -AtchaSpace.x3l,
          right: -AtchaSpace.x3l,
          top: -AtchaSpace.x4l,
          bottom: -AtchaSpace.x3l,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.3, -0.1),
                  radius: 0.62,
                  colors: [
                    (ready ? colors.champagne : accent).withValues(
                      alpha: ready ? 0.22 : 0.16,
                    ),
                    accent.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ),
        // Your partner's sealed answer, waiting behind the paper for yours.
        if (card.stage == TodayStage.partnerAnswered)
          PositionedDirectional(
            start: AtchaSpace.xl,
            top: polaroid ? -AtchaSpace.x2l : AtchaSpace.xs,
            child: SealedEnvelope(
              owner: EnvelopeOwner.partner,
              width: AtchaSpace.x5l + AtchaSpace.sm,
              tilt: -0.14,
              semanticLabel: context.l10n.sealedTheirs(partnerName),
            ).atchaEntrance(),
          ),
        Padding(
          padding: EdgeInsets.only(top: corner ? artSize * 0.3 : 0),
          child: paper,
        ),
        if (corner)
          PositionedDirectional(
            top: -AtchaSpace.sm,
            end: -AtchaSpace.sm,
            child: ArtObject(
              ready ? AtchaObject.loveLetter : face.object,
              size: artSize,
              tilt: 8,
              glowColor: ready ? colors.champagne : accent,
            ).atchaEntrance(),
          ),
      ],
    );
    if (!bespoke) return staged;
    final viewport = MediaQuery.sizeOf(context).height;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: AtchaArt(
            stageArt,
            key: ValueKey(stageArt),
            maxHeight: math.min(stageArtMaxHeight, viewport * 0.24),
            fadeBottom: 0.2,
          ).atchaEntrance(),
        ),
        const SizedBox(height: AtchaSpace.sm),
        staged,
      ],
    );
  }

  // ───────────────────────────── body ─────────────────────────────

  Widget _body(BuildContext context) {
    if (_invite) {
      return FaceInvite(
        face: face,
        item: item,
        prompt: prompt,
        yourName: yourName,
        partnerName: partnerName,
        onPick: onPick,
      );
    }
    final type = context.type;
    final colors = context.colors;
    final promptText = Semantics(
      header: true,
      child: Text(
        prompt,
        style: type.title3.copyWith(color: colors.onPaper),
        textScaler: AtchaType.displayScaler(context),
      ),
    );
    switch (card.stage) {
      case TodayStage.bothAnswered:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            promptText,
            const SizedBox(height: AtchaSpace.xl),
            const EnvelopePairReady(),
          ],
        );
      case TodayStage.revealed:
      case TodayStage.reacted:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            promptText,
            const SizedBox(height: AtchaSpace.xl),
            TwoVoices(
              item: item,
              yourName: yourName,
              partnerName: partnerName,
              yourText: yourText ?? '',
              partnerText: partnerText ?? '',
              same: same,
              myReaction: myReaction,
              partnerReaction: partnerReaction,
              partnerNote: partnerNote,
            ),
          ],
        );
      default:
        // Sealed: you answered, waiting on your partner (or for one).
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            promptText,
            const SizedBox(height: AtchaSpace.xl),
            SealedPair(
              partnerName: partnerName,
              connected: card.stage != TodayStage.partnerNotLinked,
              partnerAnswered: card.partnerAnswered,
              yourText: yourText ?? '',
              delivery: card.delivery,
              onEdit: onEdit,
              onRetry: onRetry,
            ),
          ],
        );
    }
  }

  // ───────────────────────────── foot ─────────────────────────────

  Widget _presence(BuildContext context) {
    final l10n = context.l10n;
    final connected = card.stage != TodayStage.partnerNotLinked;
    final String line = switch (card.stage) {
      TodayStage.partnerNotLinked =>
        card.myAnswered ? l10n.presenceSoloSealed : l10n.presenceSolo,
      TodayStage.neitherAnswered => l10n.presenceNeither,
      TodayStage.partnerAnswered => l10n.presencePartnerAnswered(partnerName),
      TodayStage.youAnswered =>
        card.partnerAnswered
            ? l10n.presenceAlmost
            : l10n.presenceYouAnswered(partnerName),
      TodayStage.bothAnswered => l10n.presenceBoth,
      TodayStage.revealed => l10n.presenceRevealed,
      TodayStage.reacted => l10n.todayReactedCopy,
    };
    return PresenceLine(
      yourName: yourName,
      partnerName: connected ? partnerName : null,
      youDone: card.myAnswered,
      partnerDone: card.partnerAnswered,
      text: line,
      emphasis:
          card.stage == TodayStage.partnerAnswered ||
          card.stage == TodayStage.bothAnswered,
    );
  }

  Widget? _action(BuildContext context) {
    final l10n = context.l10n;
    switch (card.stage) {
      case TodayStage.neitherAnswered:
      case TodayStage.partnerAnswered:
      case TodayStage.partnerNotLinked when !card.myAnswered:
        // A split or a scale is its own button; the paper needs no other.
        if (onPick != null && FaceInvite.picksInline(face, item)) return null;
        return AtchaButton.primary(
          label: face.action(context),
          onPressed: onAnswer,
          haptic: AtchaHaptic.light,
        );
      case TodayStage.youAnswered:
        if (card.canPredict && onPredict != null) {
          return AtchaButton.secondary(
            label: item.format == AnswerFormat.text
                ? l10n.faceGuessText(partnerName)
                : l10n.faceGuessChoice(partnerName),
            icon: AtchaIcons.predict,
            onPressed: onPredict,
          );
        }
        return null;
      case TodayStage.bothAnswered:
        return AtchaButton.primary(
          label: l10n.todayReveal,
          icon: AtchaIcons.letter,
          onPressed: onReveal,
          haptic: AtchaHaptic.medium,
        );
      case TodayStage.revealed:
        return AtchaButton.primary(label: l10n.todayReact, onPressed: onOpen);
      default:
        return null;
    }
  }
}

/// `GÜNÜN SORUSU · HAFİF` with the format's hue as a small lit dot.
class _FaceEyebrow extends StatelessWidget {
  const _FaceEyebrow({
    required this.face,
    required this.parts,
    required this.accent,
  });

  final DailyFace face;
  final List<String> parts;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Container(
          width: AtchaSpace.sm,
          height: AtchaSpace.sm,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Color.lerp(accent, colors.onPaper, 0.35),
          ),
        ),
        const SizedBox(width: AtchaSpace.sm),
        Flexible(
          child: Eyebrow.parts([
            face.label(context),
            ...parts,
          ], color: colors.onPaperSecondary),
        ),
      ],
    );
  }
}

/// Presence on the left, the one action under it, an optional trailing
/// control beside the action.
class _Foot extends StatelessWidget {
  const _Foot({required this.presence, this.action, this.trailing});

  final Widget presence;
  final Widget? action;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(height: AtchaSpace.hairline, color: colors.paperBorder),
        const SizedBox(height: AtchaSpace.lg),
        presence,
        if (action != null || trailing != null) ...[
          const SizedBox(height: AtchaSpace.lg),
          Row(
            children: [
              if (action != null) Expanded(child: action!),
              if (action == null) const Spacer(),
              if (trailing != null) ...[
                const SizedBox(width: AtchaSpace.sm),
                trailing!,
              ],
            ],
          ),
        ],
      ],
    );
  }
}

/// Placeholder for the hero while Today loads: the paper's own shape on
/// its stage, so nothing jumps when content arrives. Never a spinner.
class TodayHeroSkeleton extends StatelessWidget {
  const TodayHeroSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AtchaSpace.x3l),
      child: AtchaCard(
        child: Skeleton(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SkeletonBox(
                width: AtchaSpace.x4l + AtchaSpace.x2l,
                height: AtchaSpace.md,
              ),
              const SizedBox(height: AtchaSpace.xl),
              SkeletonBox.lines(3, height: AtchaSpace.x2l),
              const SizedBox(height: AtchaSpace.x2l),
              const SkeletonBox(
                height: AtchaSpace.x5l + AtchaSpace.x3l,
                radius: AtchaRadius.mdAll,
              ),
              const SizedBox(height: AtchaSpace.x2l),
              const SkeletonBox(
                height: AtchaSpace.buttonHeight,
                radius: AtchaRadius.pillAll,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
