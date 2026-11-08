import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/offline/outbox.dart';
import '../../../../core/supabase/failure.dart';
import '../../../../design/design.dart';
import '../../../notifications/presentation/widgets/activity_nudge.dart';
import '../../domain/pending_answer.dart';
import '../format_identity.dart';
import '../question_accent.dart';
import 'answer_frame.dart';
import 'envelope.dart';

/// What the compose, sealed and ready pages share: the page the answer is
/// written on and the words around it.

// ───────────────────────────── compose ─────────────────────────────

/// The question on the canvas, a bust looking over the answer paper's edge,
/// and whatever you answer it with (the board's `answer`): plain paper for words,
/// felt options for a pick, then one canvas button and a quiet way out.
class ComposeBody extends StatelessWidget {
  const ComposeBody({
    super.key,
    required this.prompt,
    required this.face,
    required this.composer,
    required this.reassurance,
    required this.actionLabel,
    required this.onSubmit,
    this.lead,
    this.onPaper = false,
    this.meter,
    this.note,
    this.onLater,
    this.keyboardUp = false,
  });

  final String prompt;
  final DailyFace face;
  final Widget composer;

  /// "{name} cevaplayana kadar cevabın gizli kalır."
  final String reassurance;

  /// The composer is the opaque paper of a written answer: only then does the
  /// bust look over its edge (felt options are translucent, a scale is a row
  /// of dots: nothing to sit behind).
  final bool onPaper;

  /// A tiny challenge's task, a line of its own between the question and the
  /// paper.
  final Widget? lead;

  /// Written answers only: the bar of stars that fills as you write.
  final Widget? meter;

  /// "Not ekle" under a pick; null for written answers.
  final Widget? note;
  final String actionLabel;
  final VoidCallback? onSubmit;

  /// "Sonra devam ederim": leave, keeping the draft. Null while editing.
  final VoidCallback? onLater;

  /// The keyboard is up: the button rides above it instead of waiting
  /// below the paper.
  final bool keyboardUp;

  static AtPeekWho _who(DailyFace face) => switch (face) {
    DailyFace.wouldYouRather ||
    DailyFace.tinyChallenge ||
    DailyFace.memoryPrompt => AtPeekWho.selo,
    _ => AtPeekWho.hilo,
  };

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final width = MediaQuery.sizeOf(context).width;
    final column =
        (width < AtchaSpace.readable ? width : AtchaSpace.readable) -
        AtchaSpace.gutter * 2;
    final largeText = MediaQuery.textScalerOf(context).scale(14) > 14 * 1.3;
    final button = AtButton(
      label: actionLabel,
      kind: AtButtonKind.canvas,
      onPressed: onSubmit,
    );
    final small = AtType.small.copyWith(
      fontSize: 13,
      height: 18 / 13,
      color: at.ivory3,
    );
    // The bust looks over the paper's top edge, in a gap that is only theirs
    // (never over the words); it steps aside at large text and while typing.
    final peek = onPaper && !largeText && !keyboardUp;
    return AnswerPage(
      // Short page under the keyboard: less air above and below, so the
      // question is not pushed up under the bar.
      top: keyboardUp ? 12 : 40,
      tight: keyboardUp,
      // While you type the keyboard takes most of the page: the stars ride
      // with the button above it, where you can see them fill.
      bottom: keyboardUp
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (meter != null) ...[meter!, const SizedBox(height: 12)],
                button,
              ],
            )
          : null,
      children: [
        QuestionText(prompt, maxWidth: column < 342 ? column - 40 : 280),
        if (lead != null) ...[const SizedBox(height: 14), lead!],
        SizedBox(height: peek ? 26 + 40 : 26),
        Stack(
          clipBehavior: Clip.none,
          children: [
            if (peek)
              AtPeek(
                who: _who(face),
                alt: true,
                size: 88,
                tilt: 4,
                top: -58,
                left: column - 118,
              ),
            composer,
          ],
        ),
        if (meter != null && !keyboardUp) ...[
          const SizedBox(height: 16),
          meter!,
        ],
        const SizedBox(height: 6),
        Text(reassurance, style: small),
        if (note != null) ...[const SizedBox(height: 14), note!],
        if (!keyboardUp) ...[
          const SizedBox(height: 24),
          button,
          if (onLater != null) ...[
            const SizedBox(height: 12),
            AtLink(context.l10n.answerLater, onPressed: onLater),
          ],
        ],
      ],
    );
  }
}

// ───────────────────────────── sealed ─────────────────────────────

/// Sealed: "Cevabınız kapalı zarfta" (the board's `bugun-waiting`): your
/// partner looks over the card at the question, a letter says your answer is
/// closed, and your own words stay readable (and editable) below.
class SealedBody extends StatelessWidget {
  const SealedBody({
    super.key,
    required this.face,
    required this.prompt,
    required this.partnerName,
    required this.yourText,
    required this.partnerAnswered,
    required this.connected,
    required this.copy,
    required this.pending,
    required this.onRetry,
    required this.onEdit,
    required this.onDone,
    this.note,
    this.activityId,
    this.onPlay,
    this.onMemory,
  });

  final DailyFace face;
  final String prompt;
  final String partnerName;
  final String yourText;
  final bool partnerAnswered;
  final bool connected;

  /// One sentence about where the two of you are.
  final String copy;
  final PendingAnswer? pending;
  final VoidCallback? onRetry;
  final VoidCallback onEdit;
  final VoidCallback onDone;

  /// "Not ekle" / "Notu düzenle", still sealed.
  final Widget? note;

  /// Dürt, while the partner hasn't answered yet.
  final String? activityId;

  /// "Beklerken": something to do together. Null hides the entries.
  final VoidCallback? onPlay;
  final VoidCallback? onMemory;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final status = _statusLine(context);
    return AnswerPage(
      top: 8,
      bottom: AtButton(
        label: l10n.commonDone,
        kind: AtButtonKind.ghost,
        onPressed: onDone,
      ),
      children: [
        Semantics(
          header: true,
          child: Text.rich(
            atRich(l10n.answerSealedTitle, AtType.h2.copyWith(color: at.ivory)),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        const SizedBox(height: 10),
        Semantics(
          liveRegion: true,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Text(copy, style: AtType.small.copyWith(color: at.ivory2)),
          ),
        ),
        SizedBox(
          height: MediaQuery.textScalerOf(context).scale(14) > 14 * 1.3
              ? 28
              : 96,
        ),
        AtPaper(
          padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
          tapes: const [AtTapeSpec(AtHue.rose, right: 30, tilt: 4)],
          under: MediaQuery.textScalerOf(context).scale(14) > 14 * 1.3
              ? const []
              : const [
                  AtPeek(
                    who: AtPeekWho.selo,
                    size: 104,
                    tilt: 4,
                    top: -70,
                    left: 34,
                    alt: true,
                  ),
                ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AtEyebrow(face.label(context), onPaper: true),
              const SizedBox(height: 10),
              Text.rich(
                atRich(
                  accentQuestion(prompt),
                  AtType.h3.copyWith(
                    fontSize: 24,
                    height: 30 / 24,
                    color: at.ink,
                  ),
                ),
                textScaler: AtchaType.displayScaler(context),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: at.ink.withValues(alpha: .06),
                ),
                child: Row(
                  children: [
                    const AtObject('letter', AtHue.rose, size: 54),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.answerSealedPanelTitle,
                            style: AtType.rowTitle.copyWith(
                              fontSize: 14,
                              height: 19 / 14,
                              color: at.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.answerSealedPanelBody,
                            style: AtType.cap.copyWith(color: at.ink2),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (status != null) ...[
          const SizedBox(height: 16),
          Center(child: status),
        ],
        if (connected && !partnerAnswered && activityId != null) ...[
          const SizedBox(height: 12),
          ActivityNudge(activityId: activityId!),
        ],
        const SizedBox(height: 22),
        AtFelt(
          flat: true,
          radius: 18,
          padding: const EdgeInsets.fromLTRB(18, 14, 8, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: AtEyebrow(l10n.lockedYourCopy)),
                  AtLink(l10n.answerEdit, onPressed: onEdit),
                ],
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 10),
                child: Text(
                  yourText,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: AtType.lead.copyWith(
                    fontSize: 19,
                    height: 26 / 19,
                    color: at.ivory,
                  ),
                ),
              ),
              if (note != null) ...[const SizedBox(height: 12), note!],
            ],
          ),
        ),
        if (onPlay != null || onMemory != null) ...[
          const SizedBox(height: 28),
          AtEyebrow(l10n.lockedWaitEyebrow),
          const SizedBox(height: 4),
          if (onPlay != null)
            AtRow(
              title: l10n.lockedWaitPlayTitle,
              meta: l10n.lockedWaitPlayBody,
              hue: AtHue.coral,
              object: 'cards',
              divider: onMemory != null,
              onPressed: onPlay,
            ).atchaEntrance(index: 1),
          if (onMemory != null)
            AtRow(
              title: l10n.lockedWaitMemoryTitle,
              meta: l10n.lockedWaitMemoryBody,
              hue: AtHue.kraft,
              object: 'camera',
              divider: false,
              onPressed: onMemory,
            ).atchaEntrance(index: 2),
        ],
      ],
    );
  }

  Widget? _statusLine(BuildContext context) {
    final p = pending;
    if (p == null) return null;
    return switch (p.status) {
      OutboxStatus.queued ||
      OutboxStatus.sending => const StatusLine(kind: StatusKind.sending),
      OutboxStatus.sent => const StatusLine(kind: StatusKind.sent),
      OutboxStatus.waiting =>
        p.failure is OfflineFailure
            ? const StatusLine(kind: StatusKind.offline)
            : const StatusLine(kind: StatusKind.waiting),
      OutboxStatus.failed => StatusLine(
        kind: StatusKind.failed,
        detail: p.failure?.message(context.l10n),
        onRetry: onRetry,
      ),
    };
  }
}

// ───────────────────────────── ready ─────────────────────────────

/// Both envelopes in: the two letters lean together and the question waits
/// on a taped card with both of you looking over it. One button opens it.
class ReadyBody extends StatelessWidget {
  const ReadyBody({
    super.key,
    required this.face,
    required this.prompt,
    required this.busy,
    required this.together,
    required this.onReveal,
  });

  final DailyFace face;
  final String prompt;
  final bool busy;

  /// You are both on this question right now: one tap opens it on both
  /// phones (Şu an buradayız).
  final bool together;
  final VoidCallback onReveal;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final largeText = MediaQuery.textScalerOf(context).scale(14) > 14 * 1.3;
    return AnswerPage(
      top: 8,
      bottom: AtButton(
        key: ValueKey(together ? 'reveal-together' : 'reveal'),
        label: together ? l10n.togetherOpen : l10n.todayReveal,
        kind: AtButtonKind.canvas,
        icon: AtIcons.envelope,
        onPressed: busy ? null : onReveal,
      ),
      children: [
        Semantics(
          header: true,
          liveRegion: true,
          child: Text.rich(
            atRich(l10n.answerReadyTitle, AtType.h2.copyWith(color: at.ivory)),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        const SizedBox(height: 10),
        Semantics(
          liveRegion: true,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Text(
              together ? l10n.togetherOpenHint : l10n.readyLead,
              style: AtType.small.copyWith(
                color: together ? at.hue(AtHue.rose).ink : at.ivory2,
              ),
            ),
          ),
        ),
        SizedBox(height: largeText ? 28 : 88),
        AtPaper(
          padding: const EdgeInsets.fromLTRB(26, 28, 26, 26),
          tapes: const [AtTapeSpec.centre(AtHue.saffron, tilt: -3)],
          under: largeText
              ? const []
              : const [AtPeek(size: 92, left: 96, alt: true)],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AtEyebrow(face.label(context), onPaper: true),
              const SizedBox(height: 10),
              Text.rich(
                atRich(
                  accentQuestion(prompt),
                  AtType.h3.copyWith(
                    fontSize: 24,
                    height: 30 / 24,
                    color: at.ink,
                  ),
                ),
                textScaler: AtchaType.displayScaler(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: 40),
        Center(
          child: LayoutBuilder(
            builder: (context, constraints) => EnvelopePairReady(
              width: envelopeWidthFor(constraints.maxWidth) + 12,
            ),
          ),
        ),
      ],
    );
  }
}

// ───────────────────────────── loading / error ─────────────────────────────

class AnswerLoadingBody extends StatelessWidget {
  const AnswerLoadingBody({super.key});

  @override
  Widget build(BuildContext context) {
    return AnswerPage(
      top: 40,
      children: [
        Skeleton(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox.lines(2, height: AtchaSpace.xl),
              const SizedBox(height: AtchaSpace.xl),
              const SkeletonBox(
                height: AtchaSpace.x4l * 3,
                radius: BorderRadius.all(Radius.circular(22)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A page that could not be read: what happened in plain words and the one
/// thing to do next, on a paper of its own.
class AnswerErrorBody extends StatelessWidget {
  const AnswerErrorBody({
    super.key,
    required this.error,
    required this.onRetry,
  });

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final failure = mapError(error);
    // A link to an item that isn't there (or isn't this couple's) is not
    // "something went wrong", and retrying can't help: say so, and point at
    // today's question.
    final missing =
        failure is BackendFailure && failure.code == BackendCode.notFound;
    return AnswerPage(
      top: 48,
      children: [
        AtPaper(
          padding: const EdgeInsets.fromLTRB(26, 26, 26, 24),
          tapes: [
            AtTapeSpec(missing ? AtHue.kraft : AtHue.coral, right: 34, tilt: 4),
          ],
          child: Semantics(
            liveRegion: true,
            container: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AtObject(
                  missing ? 'key' : 'bell',
                  missing ? AtHue.kraft : AtHue.coral,
                  size: 58,
                ),
                const SizedBox(height: 22),
                Text(
                  missing ? l10n.answerNotFoundTitle : l10n.errorTitle,
                  style: AtType.h3.copyWith(color: at.ink),
                  textScaler: AtchaType.displayScaler(context),
                ),
                const SizedBox(height: 8),
                Text(
                  missing ? l10n.answerNotFoundBody : failure.message(l10n),
                  style: AtType.small.copyWith(color: at.ink2),
                ),
                const SizedBox(height: 22),
                if (missing)
                  AtButton(
                    label: l10n.joinBackToToday,
                    onPressed: () => context.go(Routes.today),
                  )
                else
                  AtButton(label: l10n.commonRetry, onPressed: onRetry),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
