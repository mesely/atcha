import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../guides/domain/guide.dart';
import '../../session/presentation/avatar_providers.dart';
import '../../us/domain/milestones.dart';
import '../../us/presentation/us_format.dart';
import '../domain/memento.dart';
import '../domain/review_models.dart';
import '../domain/tr_month.dart';
import 'monthly_review_providers.dart';
import 'widgets/bab_frame.dart';
import 'widgets/postcard.dart';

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
          Text(
            l10n.monthlyMementosLead,
            style: AtType.small.copyWith(color: context.at.ivory2),
          ),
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

/// The chronology: month-and-year headings, each with its keepsakes.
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final g in groups) ...[
          _MonthHeader(year: g.year, month: g.month),
          const SizedBox(height: 22),
          for (final m in g.items) ...[
            _MementoView(
              memento: m,
              cardWidth: cardWidth,
              left: left,
              right: right,
              // A hand-placed look: neighbours lean opposite ways.
              tilt: (index++).isEven ? -1.5 : 1.5,
            ),
            const SizedBox(height: 28),
          ],
        ],
      ],
    );
  }
}

class _MonthHeader extends StatelessWidget {
  const _MonthHeader({required this.year, required this.month});

  final int year;
  final int month;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 28),
    child: Semantics(
      header: true,
      child: AtEyebrow('${TrMonth.of1(month).name} $year'),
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

/// A month's postcard, large, with its seal and a line on where it stands.
class _CardMemento extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final note = switch (card.seal) {
      SealLevel.full => null,
      SealLevel.half => l10n.monthlyMementoSealHalf,
      SealLevel.none => l10n.monthlyMementoSealOpen,
    };
    return Column(
      key: ValueKey('memento-card-${card.monthKey}'),
      children: [
        const SizedBox(height: 8),
        AtchaPressable(
          onPressed: () => context.push(Routes.monthlyCard(card.monthKey)),
          semanticLabel: l10n.monthlyCardMonth(
            TrMonth.of1(card.month.month).name,
          ),
          excludeChildSemantics: true,
          pressScale: context.motion.pressScaleSubtle,
          borderRadius: BorderRadius.circular(22),
          builder: (context, state) => Postcard(
            card: card,
            width: width,
            tilt: tilt,
            leftImage: left,
            rightImage: right,
          ),
        ),
        if (note != null) ...[
          const SizedBox(height: 12),
          Text(note, style: AtType.cap.copyWith(color: at.ivory2)),
        ],
      ],
    );
  }
}

/// A journey finished together: a paper with its art.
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
      padding: const EdgeInsets.all(16),
      tapes: const [AtTapeSpec(AtHue.lav, left: 22, width: 64)],
      child: Row(
        children: [
          SizedBox(
            width: 76,
            height: 76,
            child: GuideArt(
              session.guideId,
              session.category,
              session.art,
              maxHeight: 76,
            ),
          ),
          const SizedBox(width: 16),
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
                  '${l10n.monthlyMementoJourneyBody}  ·  ${dayMonth(locale, when)}',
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

/// A day that marks your story, as a stamp: a numeral in a dashed seal and
/// what it marks.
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
      label:
          '${milestoneNumeral(l10n, milestone)} ${milestoneLabel(l10n, milestone)}',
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
                      padding: const EdgeInsets.all(8),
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
                    milestoneLabel(l10n, milestone),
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
