import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/design.dart';
import '../../guides/domain/guide.dart';
import '../../play/presentation/play_format.dart' show TurkishCase, turkishCase;
import '../../session/presentation/avatar_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../../us/domain/milestones.dart';
import '../../us/presentation/us_format.dart';
import '../domain/memento.dart';
import '../domain/review_models.dart';
import '../domain/review_reveal.dart';
import '../domain/tr_month.dart';
import 'monthly_review_providers.dart';
import 'widgets/bab_frame.dart';
import 'widgets/postcard.dart';
import 'widgets/question_answers.dart';

/// Hatıralarımız: what the two of you have kept, as a chronology. Postcards
/// of the months you looked back on, journeys you finished together, and the
/// days that mark your story, under month-and-year headings, newest first.
/// Not an inventory: no counts, no levels, no empty slots; a month without a
/// postcard leaves no hole.
class MementosScreen extends ConsumerWidget {
  const MementosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(mementosProvider);
    final mementos = async.value;
    return BabFrame(
      title: l10n.monthlyMementosTitle,
      onRefresh: () async {
        ref
          ..invalidate(monthlyCardsProvider)
          ..invalidate(mementosProvider);
        await ref
            .read(mementosProvider.future)
            .catchError((Object _) => const <Memento>[]);
      },
      children: [
        if (mementos == null)
          if (async.hasError)
            BabNote(
              title: l10n.monthlyErrorTitle,
              message: mapError(async.error!).message(l10n),
              actionLabel: l10n.commonRetry,
              onAction: () => ref.invalidate(mementosProvider),
            )
          else
            const Padding(
              padding: EdgeInsets.only(top: 24),
              child: Skeleton(child: SkeletonBox(height: 280)),
            )
        else if (mementos.isEmpty)
          BabNote(
            title: l10n.monthlyMementosEmptyTitle,
            message: l10n.monthlyMementosEmptyBody,
          )
        else ...[
          MementoTimeline(
            mementos: mementos,
            left: ref.watch(myAvatarImageProvider),
            right: ref.watch(partnerAvatarImageProvider),
          ),
        ],
      ],
    );
  }
}

/// The chronology: month-and-year headings over postcards and journeys, a
/// year heading over a tight run of milestones.
class MementoTimeline extends StatelessWidget {
  const MementoTimeline({
    super.key,
    required this.mementos,
    this.left,
    this.right,
  });

  final List<Memento> mementos;
  final ImageProvider? left;
  final ImageProvider? right;

  @override
  Widget build(BuildContext context) {
    final groups = groupMementos(mementos);
    final width = MediaQuery.sizeOf(context).width;
    final cardWidth = (width - 48 - 24).clamp(240.0, 330.0);
    var index = 0;
    bool stamp(Memento m) => m.kind == MementoKind.milestone;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final g in groups) ...[
          _Heading(year: g.year, month: g.month),
          SizedBox(height: stamp(g.items.first) ? 14 : 22),
          for (var i = 0; i < g.items.length; i++) ...[
            _MementoView(
              memento: g.items[i],
              cardWidth: cardWidth,
              left: left,
              right: right,
              // A hand-placed look: neighbours lean opposite ways.
              tilt: (index++).isEven ? -1.5 : 1.5,
            ),
            // Milestones one under another read as one timeline.
            SizedBox(
              height:
                  stamp(g.items[i]) &&
                      i + 1 < g.items.length &&
                      stamp(g.items[i + 1])
                  ? 16
                  : 28,
            ),
          ],
        ],
      ],
    );
  }
}

/// "Ekim 2026", or "2026" over a run of milestones.
class _Heading extends StatelessWidget {
  const _Heading({required this.year, this.month});

  final int year;
  final int? month;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: month == null ? 4 : 20),
    child: Semantics(
      header: true,
      child: AtEyebrow(
        month == null ? '$year' : '${TrMonth.of1(month!).name} $year',
      ),
    ),
  );
}

class _MementoView extends StatelessWidget {
  const _MementoView({
    required this.memento,
    required this.cardWidth,
    required this.tilt,
    this.left,
    this.right,
  });

  final Memento memento;
  final double cardWidth;
  final double tilt;
  final ImageProvider? left;
  final ImageProvider? right;

  @override
  Widget build(BuildContext context) => switch (memento.kind) {
    MementoKind.monthlySeal => _CardMemento(
      card: memento.card!,
      width: cardWidth,
      tilt: tilt,
      left: left,
      right: right,
    ),
    MementoKind.journeyCompleted => _JourneyMemento(
      key: ValueKey(memento.id),
      session: memento.journey!,
      tilt: tilt / 2,
    ),
    MementoKind.milestone => _MilestoneMemento(
      key: ValueKey(memento.id),
      milestone: memento.milestone!,
    ),
  };
}

/// A month's postcard, large, with its seal (an unfinished one says on the
/// card where it stands), and under it, on a note, the question it keeps and what each of you said.
class _CardMemento extends ConsumerWidget {
  const _CardMemento({
    required this.card,
    required this.width,
    required this.tilt,
    this.left,
    this.right,
  });

  final MonthlyCard card;
  final double width;
  final double tilt;
  final ImageProvider? left;
  final ImageProvider? right;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final partner =
        ref.watch(sessionProvider).value?.partner?.firstName.trim() ?? '';
    final note = switch (card.seal) {
      SealLevel.full => null,
      // Half: you said you talked; the other one's turn, by name.
      SealLevel.half when partner.isNotEmpty =>
        l10n.monthlyMementoSealHalfNamed(
          turkishCase(partner, TurkishCase.locative).replaceAll("'", '\u2019'),
        ),
      SealLevel.half => l10n.monthlyMementoSealHalf,
      SealLevel.none => l10n.monthlyMementoSealOpen,
    };
    final asked = featuredEntry(card);
    return Column(
      key: ValueKey('memento-card-${card.monthKey}'),
      children: [
        const SizedBox(height: 8),
        AtchaPressable(
          onPressed: () => context.push(Routes.monthlyCard(card.monthKey)),
          semanticLabel: [
            l10n.monthlyCardMonth(TrMonth.of1(card.month.month).name),
            ?note,
          ].join('. '),
          excludeChildSemantics: true,
          pressScale: context.motion.pressScaleSubtle,
          borderRadius: BorderRadius.circular(22),
          builder: (context, state) => Postcard(
            card: card,
            width: width,
            tilt: tilt,
            leftImage: left,
            rightImage: right,
            status: note,
          ),
        ),
        if (asked != null) ...[
          const SizedBox(height: 26),
          SizedBox(
            width: width,
            child: QuestionAnswers(
              entry: asked,
              eyebrow: asked.item.key == card.topic
                  ? l10n.monthlyMementoTopicQuestion
                  : l10n.monthlyMementoQuestion,
              tilt: -tilt / 2,
              taped: true,
            ),
          ),
        ],
      ],
    );
  }
}

/// A journey finished together: a paper with a flag, what you finished and
/// the day, read from the left.
class _JourneyMemento extends StatelessWidget {
  const _JourneyMemento({super.key, required this.session, required this.tilt});

  final GuideSessionSummary session;
  final double tilt;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final title = session.title.resolve(
      Localizations.localeOf(context).languageCode,
    );
    final when = session.completedAt!.toLocal();
    return AtPaper(
      tilt: tilt,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
      tapes: const [AtTapeSpec(AtHue.lav, left: 22, width: 64)],
      child: Row(
        children: [
          const AtObject('flags', AtHue.lav, size: 52),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AtEyebrow(l10n.monthlyMementoJourney, onPaper: true),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: AtType.lead.copyWith(
                    fontSize: 19,
                    height: 24 / 19,
                    color: at.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  dayMonth(locale, when),
                  style: AtType.cap.copyWith(color: at.ink2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A day that marks your story, as a stamp: the numeral alone in a dashed
/// circle, and beside it what it marks, in a whole sentence, and its date.
class _MilestoneMemento extends StatelessWidget {
  const _MilestoneMemento({super.key, required this.milestone});

  final Milestone milestone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final ink = at.hue(AtHue.kraft).deep;
    return Semantics(
      container: true,
      label: milestoneTitle(l10n, milestone),
      child: ExcludeSemantics(
        child: Row(
          children: [
            SizedBox(
              width: 64,
              height: 64,
              child: CustomPaint(
                painter: _StampPainter(ink),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        milestoneNumeral(l10n, milestone),
                        textScaler: TextScaler.noScaling,
                        style: AtType.lead.copyWith(
                          color: ink,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    milestoneTitle(l10n, milestone),
                    style: AtType.rowTitle.copyWith(color: at.ivory),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DateFormat.yMMMMd(locale).format(milestone.date),
                    style: AtType.cap.copyWith(color: at.ivory2),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A dashed circle, as the board's stamp.
class _StampPainter extends CustomPainter {
  _StampPainter(this.ink);

  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 1;
    canvas.drawCircle(c, r, Paint()..color = ink.withValues(alpha: 0.12));
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = ink.withValues(alpha: 0.85);
    final path = Path()..addOval(Rect.fromCircle(center: c, radius: r));
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(
          metric.extractPath(d, math.min(d + 5, metric.length)),
          ring,
        );
        d += 8.2;
      }
    }
  }

  @override
  bool shouldRepaint(_StampPainter old) => old.ink != ink;
}
