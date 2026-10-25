import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../design/art/art.dart';
import '../../../../design/art/pigments.dart';
import '../../../../design/design.dart';
import '../../../premium/presentation/widgets/atcha_plus_pill.dart';
import '../../../together/presentation/couple_faces.dart';
import '../../../us/weekly/week_rhythm.dart';
import '../../../us/weekly/weekly_data.dart';

/// Today's three, as one ordered set: the thing that matters most now is
/// the focus; the others are quiet rows. Pure data, so the order is tested
/// without widgets.
enum TodaySlot { question, quiz, game }

/// Where one of Today's three stands, already reduced to what the screen
/// needs.
@immutable
class TodayEntry {
  const TodayEntry({
    required this.slot,
    required this.label,
    required this.title,
    required this.status,
    required this.cta,
    required this.you,
    required this.partner,
    required this.onOpen,
    this.subtitle,
    this.art,
    this.gameTypeId,
    this.locked = false,
    this.unread = 0,
    this.ready = false,
    this.done = false,
    this.waitingForPartner = false,
    this.partnerStarted = false,
    this.myStarted = false,
    this.partnerHere = false,
  });

  final TodaySlot slot;

  /// "Günün sorusu" / "Bugünün Quiz'i" / "Bugünün Oyunu".
  final String label;

  /// The question, or the family's name.
  final String title;

  /// The topic line under a round's name.
  final String? subtitle;

  /// One line about the two of you ("Hilal bekleniyor", "Sonuçlar açık").
  final String status;

  /// The action on the focus card ("Cevapla", "Oyna", "Cevapları aç").
  final String cta;
  final FaceState you;
  final FaceState partner;
  final VoidCallback onOpen;
  final AtchaArtwork? art;
  final String? gameTypeId;
  final bool locked;
  final int unread;

  /// Both answered, not opened here yet.
  final bool ready;

  /// Both finished (revealed).
  final bool done;

  /// You finished; your partner hasn't.
  final bool waitingForPartner;

  /// Your partner already answered something you haven't.
  final bool partnerStarted;

  /// You started (a round left halfway).
  final bool myStarted;

  /// Your partner has this very thing open right now.
  final bool partnerHere;

  /// How much this deserves the focus now. Relationship value first: an
  /// answer waiting to be opened, then your partner waiting on you, then
  /// the day's question (the item that turns into conversation), then the
  /// rounds; waiting and finished things sink.
  int get priority {
    if (locked) return -1;
    if (done) return unread > 0 ? 40 : 10;
    if (waitingForPartner) return 20;
    return switch (slot) {
      TodaySlot.question => ready ? 100 : (partnerStarted ? 90 : 70),
      TodaySlot.quiz => partnerStarted ? 86 : (myStarted ? 76 : 62),
      TodaySlot.game => partnerStarted ? 85 : (myStarted ? 75 : 61),
    };
  }

  /// Something you can do now (not just look at).
  bool get actionable => priority >= 60;
}

/// [entries] in the order Today shows them: the most important first.
/// Ties keep the given order (question, quiz, game).
List<TodayEntry> todayOrder(List<TodayEntry> entries) {
  final indexed = [for (final (i, e) in entries.indexed) (i, e)];
  indexed.sort((a, b) {
    final p = b.$2.priority.compareTo(a.$2.priority);
    return p != 0 ? p : a.$1.compareTo(b.$1);
  });
  return [for (final (_, e) in indexed) e];
}

/// The focus: one paper card for the thing that matters most now. The
/// question's words or the round's name, the two of you, one action.
class TodayFocusCard extends StatelessWidget {
  const TodayFocusCard({super.key, required this.entry, this.footer});

  final TodayEntry entry;

  /// Under the action (the skip link, "İkiniz de buradasınız").
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final e = entry;
    final largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.5;
    final art = SizedBox(
      width: 76,
      height: 76,
      child: switch (e.art) {
        final a? => AtchaArt(a, maxHeight: 76),
        null => AtchaArt(
          AtchaArtwork.forGameType(e.gameTypeId) ?? AtchaArtwork.dailyQuestion,
          maxHeight: 76,
        ),
      },
    );
    return PaperCard(
      framed: true,
      key: ValueKey('today-focus-${e.slot.name}'),
      padding: const EdgeInsets.fromLTRB(
        AtchaSpace.xl,
        AtchaSpace.lg,
        AtchaSpace.xl,
        AtchaSpace.lg,
      ),
      child: Builder(
        builder: (context) {
          final colors = context.colors;
          final type = context.type;
          final words = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Eyebrow(e.label, color: colors.todayQuestionAccent),
                  ),
                  if (e.locked) const AtchaPlusPill(onPaper: true, dense: true),
                ],
              ),
              const SizedBox(height: AtchaSpace.sm),
              Text(
                e.title,
                style:
                    (e.slot == TodaySlot.question ? type.question : type.title3)
                        .copyWith(color: colors.onPaper),
              ),
              if (e.subtitle != null) ...[
                const SizedBox(height: AtchaSpace.xs),
                Text(
                  e.subtitle!,
                  style: type.subhead.copyWith(color: context.inkSecondary),
                ),
              ],
            ],
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (largeText)
                words
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: words),
                    const SizedBox(width: AtchaSpace.md),
                    ExcludeSemantics(child: art),
                  ],
                ),
              const SizedBox(height: AtchaSpace.lg),
              Row(
                children: [
                  CoupleFaces(
                    size: 30,
                    you: e.you,
                    partner: e.partner,
                    waitingForPartner: e.waitingForPartner,
                  ),
                  const SizedBox(width: AtchaSpace.md),
                  Expanded(
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        [
                          e.status,
                          if (e.unread > 0)
                            context.l10n.todayUnreadMessages(e.unread),
                        ].join(' · '),
                        style: type.footnote.copyWith(
                          color: context.inkSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AtchaSpace.lg),
              AtchaButton.primary(
                key: ValueKey('today-focus-cta-${e.slot.name}'),
                label: e.cta,
                icon: e.locked ? AtchaIcons.lock : null,
                onPressed: e.onOpen,
              ),
              ?footer,
            ],
          );
        },
      ),
    );
  }
}

/// One of the other two: a quiet row in its family's tint, the two of you
/// and where you are. The whole row opens it.
class TodayCompactRow extends StatelessWidget {
  const TodayCompactRow({super.key, required this.entry});

  final TodayEntry entry;

  @override
  Widget build(BuildContext context) {
    final e = entry;
    final colors = context.colors;
    final type = context.type;
    final family = AtchaFamily.fromKey(e.gameTypeId);
    final world = family == null ? null : colors.family(family);
    final tint = world?.deep ?? colors.todayQuiz;
    final accent = world?.ink ?? colors.rose;
    final status = [
      e.locked ? context.l10n.todayLockedStatus : e.status,
      if (e.unread > 0) context.l10n.todayUnreadMessages(e.unread),
    ].join(' · ');
    return AtchaPressable(
      key: ValueKey('today-row-${e.slot.name}'),
      onPressed: e.onOpen,
      semanticLabel: e.locked
          ? context.l10n.todayLockedSemantics('${e.label}. ${e.title}')
          : [e.label, e.title, ?e.subtitle, status].join('. '),
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => Container(
        padding: const EdgeInsets.fromLTRB(
          AtchaSpace.md,
          AtchaSpace.md,
          AtchaSpace.lg,
          AtchaSpace.md,
        ),
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.lgAll,
          color: Color.lerp(
            e.done ? context.veil(0.075) : tint,
            colors.textPrimary,
            state.highlighted ? 0.04 : 0,
          ),
          border: Border.all(
            color: e.done ? colors.glassBorder : accent.withValues(alpha: 0.42),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                borderRadius: AtchaRadius.mdAll,
                color: accent.withValues(alpha: 0.14),
              ),
              alignment: Alignment.center,
              child: ExcludeSemantics(
                child: switch (e.art) {
                  final a? => AtchaArt(a, maxHeight: 40),
                  null => AtchaArt(
                    AtchaArtwork.forGameType(e.gameTypeId) ??
                        AtchaArtwork.dailyQuestion,
                    maxHeight: 40,
                  ),
                },
              ),
            ),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(e.label, style: type.caption.copyWith(color: accent)),
                  const SizedBox(height: 2),
                  Text(
                    e.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: type.headline.copyWith(color: colors.textPrimary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    status,
                    style: type.footnote.copyWith(color: colors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AtchaSpace.sm),
            CoupleFaces(
              size: 24,
              you: e.you,
              partner: e.partner,
              waitingForPartner: e.waitingForPartner,
            ),
            const SizedBox(width: AtchaSpace.xs),
            Icon(
              e.locked ? AtchaIcons.lock : AtchaIcons.forward,
              size: 16,
              color: colors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}

/// All three done: the day's closure is a conversation, not a checkmark.
/// Warm, a little ceremonial: the two of you, what to do with it now, how
/// the week is going (never what was missed) and what waits tomorrow.
class TodayClosureCard extends ConsumerWidget {
  const TodayClosureCard({
    super.key,
    required this.onOpenConversation,
    this.tonight,
  });

  final VoidCallback onOpenConversation;

  /// "Bu akşam konuşalım" for the same thread.
  final Widget? tonight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final week = ref.watch(weeklyOverviewProvider).value?.current;
    // Set in a frame lit from the window: the day's one ceremony.
    return CustomPaint(
      foregroundPainter: LitEdgePainter(
        radius: AtchaRadius.lgAll,
        light: AtchaFrame.light(dark: !colors.isLight),
        shade: AtchaFrame.shade(dark: !colors.isLight),
        width: 1.4,
      ),
      child: Container(
        key: const ValueKey('today-closure'),
        padding: const EdgeInsets.all(AtchaSpace.xl),
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.lgAll,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colors.rose.withValues(alpha: colors.isLight ? 0.34 : 0.30),
              colors.rose.withValues(alpha: colors.isLight ? 0.12 : 0.08),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const CoupleFaces(
                        you: FaceState.done,
                        partner: FaceState.done,
                      ),
                      const SizedBox(height: AtchaSpace.md),
                      Semantics(
                        header: true,
                        child: Text(
                          l10n.todayClosureTitle,
                          style: type.momentSmall.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AtchaSpace.md),
                const ExcludeSemantics(
                  child: SizedBox(
                    width: 112,
                    height: 96,
                    child: AtchaArt(
                      AtchaArtwork.togetherFigures,
                      maxHeight: 96,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AtchaSpace.sm),
            Text(
              l10n.todayClosureBody,
              style: type.callout.copyWith(color: colors.textSecondary),
            ),
            const SizedBox(height: AtchaSpace.lg),
            AtchaButton.primary(
              key: const ValueKey('today-closure-open'),
              label: l10n.todayOpenConversation,
              icon: AtchaIcons.chat,
              onPressed: onOpenConversation,
            ),
            if (tonight != null) ...[
              const SizedBox(height: AtchaSpace.md),
              tonight!,
            ],
            if (week != null && week.days.isNotEmpty) ...[
              const SizedBox(height: AtchaSpace.lg),
              Container(
                padding: const EdgeInsets.all(AtchaSpace.md),
                decoration: BoxDecoration(
                  borderRadius: AtchaRadius.mdAll,
                  color: context.veil(0.08),
                ),
                child: WeekRhythm(week),
              ),
            ],
            const SizedBox(height: AtchaSpace.md),
            Row(
              children: [
                Icon(AtchaIcons.moon, size: 14, color: colors.textTertiary),
                const SizedBox(width: AtchaSpace.sm),
                Expanded(
                  child: Text(
                    l10n.todayClosureTomorrow,
                    style: type.footnote.copyWith(color: colors.textSecondary),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The week so far, one quiet line under the day's things: filled dots for
/// the days you were together, open ones for the quiet days. Nothing is lost
/// and nothing is owed; it is only there so tomorrow has a reason.
class TodayRhythmFooter extends ConsumerWidget {
  const TodayRhythmFooter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final week = ref.watch(weeklyOverviewProvider).value?.current;
    if (week == null || week.days.isEmpty) return const SizedBox.shrink();
    return Container(
      key: const ValueKey('today-rhythm'),
      padding: const EdgeInsets.symmetric(
        horizontal: AtchaSpace.lg,
        vertical: AtchaSpace.md,
      ),
      decoration: BoxDecoration(
        borderRadius: AtchaRadius.lgAll,
        color: context.veil(0.06),
        border: Border.all(color: context.colors.borderSubtle),
      ),
      child: WeekRhythm(week),
    ).atchaEntrance();
  }
}

/// A deeper thing at the right moment (Layer 3): never more than one, and
/// only when the day's loop is not asking for anything.
class DeepTimeEntry extends StatelessWidget {
  const DeepTimeEntry({
    super.key,
    required this.title,
    required this.detail,
    required this.art,
    required this.onPressed,
  });

  final String title;
  final String detail;
  final AtchaArtwork art;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return LinkEntry(
      key: const ValueKey('today-deep-time'),
      title: title,
      detail: detail,
      leading: SizedBox(
        width: 52,
        height: 44,
        child: AtchaArt(art, maxHeight: 44),
      ),
      onPressed: onPressed,
      last: true,
    );
  }
}

/// Placeholder while Today loads: the focus card's own shape, so nothing
/// jumps when content arrives. Never a spinner.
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
