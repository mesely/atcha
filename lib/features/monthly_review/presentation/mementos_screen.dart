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
import '../../us/domain/milestones.dart';
import '../../us/presentation/us_format.dart';
import '../domain/memento.dart';
import '../domain/review_models.dart';
import '../domain/tr_month.dart';
import 'monthly_review_providers.dart';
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
    return AtchaPage(
      onRefresh: () async {
        ref
          ..invalidate(monthlyCardsProvider)
          ..invalidate(mementosProvider);
        await ref
            .read(mementosProvider.future)
            .catchError((Object _) => const <Memento>[]);
      },
      children: [
        LoveBand(
          love: AtchaLove.album,
          height: 140,
          child: AtchaPageTitle(
            title: l10n.monthlyMementosTitle,
            lead: l10n.monthlyMementosLead,
          ),
        ),
        const SizedBox(height: AtchaSpace.xl),
        if (mementos == null)
          if (async.hasError)
            ErrorState(
              title: l10n.monthlyErrorTitle,
              message: mapError(async.error!).message(l10n),
              onRetry: () => ref.invalidate(mementosProvider),
            )
          else
            const Skeleton(child: SkeletonBox(height: 280))
        else if (mementos.isEmpty)
          EmptyState(
            title: l10n.monthlyMementosEmptyTitle,
            message: l10n.monthlyMementosEmptyBody,
            art: const LoveFigure(AtchaLove.blanket, height: 130),
            centered: true,
          )
        else
          MementoTimeline(mementos: mementos),
      ],
    );
  }
}

/// The chronology: month-and-year headings, each with its keepsakes.
class MementoTimeline extends StatelessWidget {
  const MementoTimeline({super.key, required this.mementos});

  final List<Memento> mementos;

  @override
  Widget build(BuildContext context) {
    final groups = groupMementos(mementos);
    final width = MediaQuery.sizeOf(context).width;
    final cardWidth = (width - 2 * AtchaSpace.gutter - AtchaSpace.lg).clamp(
      240.0,
      340.0,
    );
    var index = 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final g in groups) ...[
          _MonthHeader(year: g.year, month: g.month),
          const SizedBox(height: AtchaSpace.lg),
          for (final m in g.items) ...[
            _MementoView(
              memento: m,
              cardWidth: cardWidth,
              // A hand-placed look: neighbours lean opposite ways.
              tilt: (index++).isEven ? -0.012 : 0.012,
            ),
            const SizedBox(height: AtchaSpace.xl),
          ],
          const SizedBox(height: AtchaSpace.md),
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
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return Semantics(
      header: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CanvasRule(),
          const SizedBox(height: AtchaSpace.lg),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: TrMonth.of1(month).name),
                TextSpan(
                  text: '  $year',
                  style: type.sectionTitle.copyWith(
                    color: colors.textTertiary,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            style: type.sectionTitle.copyWith(color: colors.textPrimary),
          ),
        ],
      ),
    );
  }
}

class _MementoView extends StatelessWidget {
  const _MementoView({
    required this.memento,
    required this.cardWidth,
    required this.tilt,
  });

  final Memento memento;
  final double cardWidth;
  final double tilt;

  @override
  Widget build(BuildContext context) => switch (memento.kind) {
    MementoKind.monthlySeal => _CardMemento(
      card: memento.card!,
      width: cardWidth,
      tilt: tilt,
    ),
    MementoKind.journeyCompleted => _JourneyMemento(
      key: ValueKey(memento.id),
      session: memento.journey!,
      tilt: tilt,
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
  });

  final MonthlyCard card;
  final double width;
  final double tilt;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final note = switch (card.seal) {
      SealLevel.full => null,
      SealLevel.half => l10n.monthlyMementoSealHalf,
      SealLevel.none => l10n.monthlyMementoSealOpen,
    };
    return Column(
      key: ValueKey('memento-card-${card.monthKey}'),
      children: [
        AtchaPressable(
          onPressed: () => context.push(Routes.monthlyCard(card.monthKey)),
          semanticLabel: l10n.monthlyCardMonth(
            TrMonth.of1(card.month.month).name,
          ),
          excludeChildSemantics: true,
          pressScale: context.motion.pressScaleSubtle,
          borderRadius: AtchaRadius.lgAll,
          builder: (context, state) =>
              Postcard(card: card, width: width, tilt: tilt),
        ),
        if (note != null) ...[
          const SizedBox(height: AtchaSpace.md),
          Text(
            note,
            style: type.footnote.copyWith(color: colors.textSecondary),
          ),
        ],
      ],
    );
  }
}

/// A journey finished together: a paper strip with its art.
class _JourneyMemento extends StatelessWidget {
  const _JourneyMemento({super.key, required this.session, required this.tilt});

  final GuideSessionSummary session;
  final double tilt;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final title = session.title.resolve(
      Localizations.localeOf(context).languageCode,
    );
    final when = session.completedAt!.toLocal();
    return PaperCard(
      tilt: tilt / 2,
      padding: const EdgeInsets.all(AtchaSpace.lg),
      child: Builder(
        builder: (context) => Row(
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
            const SizedBox(width: AtchaSpace.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Eyebrow(
                    l10n.monthlyMementoJourney,
                    color: context.inkSecondary,
                  ),
                  const SizedBox(height: AtchaSpace.xs),
                  Text(
                    title,
                    style: context.type.sectionTitle.copyWith(
                      color: context.ink,
                      fontSize: 19,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: AtchaSpace.xs),
                  Text(
                    '${l10n.monthlyMementoJourneyBody}  ·  ${dayMonth(locale, when)}',
                    style: context.type.footnote.copyWith(
                      color: context.inkSecondary,
                    ),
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

/// A day that marks your story, as a stamp: a numeral in a scalloped seal
/// and what it marks.
class _MilestoneMemento extends StatelessWidget {
  const _MilestoneMemento({super.key, required this.milestone});

  final Milestone milestone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final ink = colors.hue(AtchaHue.memories).ink;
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
                      padding: const EdgeInsets.all(AtchaSpace.sm),
                      child: Text(
                        milestoneNumeral(l10n, milestone),
                        textScaler: TextScaler.noScaling,
                        style: type.sectionTitle.copyWith(
                          color: ink,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AtchaSpace.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    milestoneLabel(l10n, milestone),
                    style: type.bodyStrong.copyWith(color: colors.textPrimary),
                  ),
                  const SizedBox(height: AtchaSpace.xxs),
                  Text(
                    DateFormat.yMMMMd(locale).format(milestone.date),
                    style: type.footnote.copyWith(color: colors.textSecondary),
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

class _StampPainter extends CustomPainter {
  _StampPainter(this.ink);

  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 2;
    const teeth = 14;
    final path = Path();
    for (var i = 0; i < teeth * 2; i++) {
      final a = math.pi * i / teeth;
      final rr = i.isEven ? r : r - 3.2;
      final p = Offset(c.dx + rr * math.cos(a), c.dy + rr * math.sin(a));
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    canvas
      ..drawPath(path, Paint()..color = ink.withValues(alpha: 0.12))
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeJoin = StrokeJoin.round
          ..color = ink.withValues(alpha: 0.85),
      );
  }

  @override
  bool shouldRepaint(_StampPainter old) => old.ink != ink;
}
