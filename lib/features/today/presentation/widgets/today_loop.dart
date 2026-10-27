import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../premium/presentation/widgets/atcha_plus_pill.dart';
import '../../../together/presentation/couple_faces.dart';
import '../../../us/weekly/week_rhythm.dart';
import '../../../us/weekly/weekly_data.dart';
import 'today_progress.dart';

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
    this.topicId,
    this.step = TodayStep.open,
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

  /// The topic of a round ("Birlikte yaşam"), so the row says what it is
  /// about before it opens. Never the question itself.
  final String? subtitle;

  /// The topic's pack id: its medallion and hue.
  final String? topicId;

  /// Where the two of you are, for the progress rail.
  final TodayStep step;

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

/// [entries] in the order Today picks its focus: the most important first.
/// Ties keep the given order (question, quiz, game).
List<TodayEntry> todayOrder(List<TodayEntry> entries) {
  final indexed = [for (final (i, e) in entries.indexed) (i, e)];
  indexed.sort((a, b) {
    final p = b.$2.priority.compareTo(a.$2.priority);
    return p != 0 ? p : a.$1.compareTo(b.$1);
  });
  return [for (final (_, e) in indexed) e];
}

/// The progress rail's state for each of the day's steps, in the day's order:
/// both done is `both`, your part alone is `mine`, and the first step still
/// open for you (and not locked) is `current`; the others wait.
List<RailState> todayRailStates(
  List<TodayStep> steps, {
  Set<int> locked = const {},
}) {
  final states = <RailState>[];
  var currentGiven = false;
  for (final (i, step) in steps.indexed) {
    if (step == TodayStep.both) {
      states.add(RailState.both);
    } else if (step == TodayStep.mine) {
      states.add(RailState.mine);
    } else if (!currentGiven && !locked.contains(i)) {
      currentGiven = true;
      states.add(RailState.current);
    } else {
      states.add(RailState.upcoming);
    }
  }
  return states;
}

/// A round's topic as a short line: its medallion and name in the topic's
/// hue, then (quietly) one detail. A topic is information scent: it says
/// what the round is about without opening the question.
class TodayTopicLine extends StatelessWidget {
  const TodayTopicLine({
    super.key,
    required this.name,
    this.packId,
    this.detail,
    this.onPaper = false,
  });

  final String name;
  final String? packId;
  final String? detail;
  final bool onPaper;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final id = packId;
    final tone = colors.hue(id == null ? AtchaHue.daily : topicMedal(id).$2);
    final ink = onPaper ? tone.deepInk : tone.ink;
    final quiet = onPaper ? context.inkSecondary : colors.textSecondary;
    final style = (onPaper ? type.subhead : type.footnote);
    return Text.rich(
      TextSpan(
        children: [
          if (id != null) ...[
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: TopicMedal(id, size: onPaper ? 20 : 18),
            ),
            const WidgetSpan(child: SizedBox(width: AtchaSpace.sm)),
          ],
          TextSpan(
            text: name,
            style: TextStyle(color: ink, fontWeight: FontWeight.w600),
          ),
          if (detail != null && detail!.isNotEmpty)
            TextSpan(
              text: ' · $detail',
              style: TextStyle(color: quiet),
            ),
        ],
      ),
      style: style,
    );
  }
}

/// How far the rail's dot sits from the top of a row of Today: the middle of
/// the row's first line, so a row and its dot read as one thing at any text
/// size.
double _railDotY(BuildContext context, {required double top}) =>
    top + MediaQuery.textScalerOf(context).scale(14) / 2;

/// Today's three on one rail. The day keeps its order (the question, the
/// quiz, the game) so the line only ever fills; the focus is the one that is
/// open as a card, the others are rows. A step that is done leaves its dot
/// full and the line continues to the next.
class TodayRailList extends StatelessWidget {
  const TodayRailList({
    super.key,
    required this.entries,
    this.focus,
    this.footers = const {},
  });

  /// The day's steps in the day's order.
  final List<TodayEntry> entries;

  /// Which entry is the open card (null: all are rows).
  final TodaySlot? focus;

  /// Quiet extras under an entry (the skip link, "you are both here").
  final Map<TodaySlot, Widget> footers;

  static const double railWidth = 20;
  static const double railGap = 6;

  /// The width a card or row loses to its rail.
  static const double railInset = railWidth + railGap;

  @override
  Widget build(BuildContext context) {
    final states = todayRailStates(
      [for (final e in entries) e.step],
      locked: {
        for (final (i, e) in entries.indexed)
          if (e.locked) i,
      },
    );
    final withRail = entries.length > 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, e) in entries.indexed)
          _item(
            context,
            e,
            footer: footers[e.slot],
            rail: !withRail
                ? null
                : ProgressRailCell(
                    state: states[i],
                    previous: i == 0 ? null : states[i - 1],
                    isLast: i == entries.length - 1,
                    width: railWidth,
                    dotSize: 11,
                    dotY: e.slot == focus
                        ? _railDotY(context, top: _focusPadTop)
                        : _railDotY(context, top: _rowPadTop),
                  ),
            last: i == entries.length - 1,
          ),
      ],
    );
  }

  Widget _item(
    BuildContext context,
    TodayEntry e, {
    required Widget? footer,
    required Widget? rail,
    required bool last,
  }) {
    final body = e.slot == focus
        ? TodayFocusCard(entry: e, footer: footer)
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TodayCompactRow(entry: e),
              ?footer,
            ],
          );
    final padded = Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : AtchaSpace.sm),
      child: body,
    );
    if (rail == null) return padded;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(child: rail),
          const SizedBox(width: railGap),
          Expanded(child: padded),
        ],
      ),
    );
  }
}

const double _focusPadTop = 20;
const double _rowPadTop = 10;

/// The focus: one paper card for the thing that matters most now. The
/// question's words or the round's name and topic, the two of you, one
/// action.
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
      width: 68,
      height: 68,
      child: switch (e.art) {
        final a? => AtchaArt(a, maxHeight: 68),
        null => AtchaArt(
          AtchaArtwork.forGameType(e.gameTypeId) ?? AtchaArtwork.dailyQuestion,
          maxHeight: 68,
        ),
      },
    );
    return PaperCard(
      framed: true,
      key: ValueKey('today-focus-${e.slot.name}'),
      padding: const EdgeInsets.fromLTRB(
        AtchaSpace.xl - AtchaSpace.xs,
        _focusPadTop,
        AtchaSpace.xl - AtchaSpace.xs,
        AtchaSpace.xl - AtchaSpace.xs,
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
                const SizedBox(height: AtchaSpace.sm),
                TodayTopicLine(
                  name: e.subtitle!,
                  packId: e.topicId,
                  onPaper: true,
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

/// One of the other two: a quiet row, the two of you and where you are. The
/// whole row opens it; the rail beside it says where it sits in the day, so
/// there is no arrow.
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
    final accent = world?.ink ?? colors.rose;
    final status = [
      e.locked ? context.l10n.todayLockedStatus : e.status,
      if (e.unread > 0) context.l10n.todayUnreadMessages(e.unread),
    ].join(' · ');
    // At large text the words take the whole width; the art steps aside.
    final largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.5;
    final art = switch (e.art) {
      final a? => AtchaArt(a, maxHeight: 36),
      null => AtchaArt(
        AtchaArtwork.forGameType(e.gameTypeId) ?? AtchaArtwork.dailyQuestion,
        maxHeight: 36,
      ),
    };
    final words = Column(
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
        if (e.subtitle != null)
          TodayTopicLine(name: e.subtitle!, packId: e.topicId, detail: status)
        else
          Text(
            status,
            style: type.footnote.copyWith(color: colors.textSecondary),
          ),
      ],
    );
    final faces = CoupleFaces(
      size: 24,
      you: e.you,
      partner: e.partner,
      waitingForPartner: e.waitingForPartner,
    );
    return AtchaPressable(
      key: ValueKey('today-row-${e.slot.name}'),
      onPressed: e.onOpen,
      semanticLabel: e.locked
          ? context.l10n.todayLockedSemantics('${e.label}. ${e.title}')
          : [e.label, e.title, ?e.subtitle, status].join('. '),
      excludeChildSemantics: true,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => AnimatedContainer(
        duration: context.motion.fast,
        constraints: const BoxConstraints(minHeight: AtchaSpace.minTarget),
        padding: const EdgeInsets.fromLTRB(
          AtchaSpace.md,
          _rowPadTop,
          AtchaSpace.md,
          _rowPadTop,
        ),
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.mdAll,
          color: state.highlighted ? context.veil(0.10) : context.veil(0.05),
        ),
        child: largeText
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  words,
                  const SizedBox(height: AtchaSpace.sm),
                  faces,
                ],
              )
            : Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      borderRadius: AtchaRadius.smAll,
                      color: accent.withValues(alpha: 0.14),
                    ),
                    alignment: Alignment.center,
                    child: ExcludeSemantics(child: art),
                  ),
                  const SizedBox(width: AtchaSpace.md),
                  Expanded(child: words),
                  const SizedBox(width: AtchaSpace.sm),
                  faces,
                  if (e.locked) ...[
                    const SizedBox(width: AtchaSpace.xs),
                    Icon(AtchaIcons.lock, size: 16, color: colors.textTertiary),
                  ],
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
  const TodayClosureCard({super.key, required this.onOpenConversation});

  final VoidCallback onOpenConversation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final week = ref.watch(weeklyOverviewProvider).value?.current;
    // The day's one ceremony: a rose-tinted editorial surface, nothing
    // nested inside it.
    final tone = colors.hue(AtchaHue.talk);
    return Container(
      key: const ValueKey('today-closure'),
      padding: const EdgeInsets.all(AtchaSpace.xl),
      decoration: BoxDecoration(
        borderRadius: AtchaRadius.xlAll,
        color: tone.tint,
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
              const LoveScene(LoveSpot.us, height: 118, settle: false),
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
          if (week != null && week.days.isNotEmpty) ...[
            const SizedBox(height: AtchaSpace.lg),
            WeekRhythm(week),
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
    return Padding(
      key: const ValueKey('today-rhythm'),
      padding: const EdgeInsets.symmetric(vertical: AtchaSpace.md),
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

/// Placeholder while Today loads: the day's own shape (a card and two rows
/// on the rail), so nothing jumps when content arrives. Never a spinner.
class TodayHeroSkeleton extends StatelessWidget {
  const TodayHeroSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    Widget onRail(Widget child, {required int index, required double dotY}) =>
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ProgressRailCell(
                state: RailState.upcoming,
                previous: index == 0 ? null : RailState.upcoming,
                isLast: index == 2,
                width: TodayRailList.railWidth,
                dotSize: 11,
                dotY: dotY,
              ),
              const SizedBox(width: TodayRailList.railGap),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: index == 2 ? 0 : AtchaSpace.sm,
                  ),
                  child: child,
                ),
              ),
            ],
          ),
        );
    Widget row() => const SkeletonBox(height: 72, radius: AtchaRadius.mdAll);
    return Padding(
      padding: const EdgeInsets.only(top: AtchaSpace.lg),
      child: Skeleton(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            onRail(
              AtchaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SkeletonBox(
                      width: AtchaSpace.x4l + AtchaSpace.x2l,
                      height: AtchaSpace.md,
                    ),
                    const SizedBox(height: AtchaSpace.xl),
                    SkeletonBox.lines(3, height: AtchaSpace.x2l),
                    const SizedBox(height: AtchaSpace.xl),
                    const SkeletonBox(
                      height: AtchaSpace.buttonHeight,
                      radius: AtchaRadius.pillAll,
                    ),
                  ],
                ),
              ),
              index: 0,
              dotY: _focusPadTop + 9,
            ),
            onRail(row(), index: 1, dotY: _rowPadTop + 9),
            onRail(row(), index: 2, dotY: _rowPadTop + 9),
          ],
        ),
      ),
    );
  }
}
