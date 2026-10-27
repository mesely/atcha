import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/router.dart';
import '../../core/supabase/failure.dart';
import '../../design/art/art.dart';
import '../../design/design.dart';
import '../monthly_review/domain/review_models.dart';
import '../monthly_review/domain/tr_month.dart';
import '../monthly_review/presentation/monthly_review_providers.dart';
import '../monthly_review/presentation/widgets/postcard.dart';
import 'year_data.dart';

/// Hands one card's picture to the share sheet. Behind a seam so tests can
/// see what would be shared.
abstract interface class YearSharer {
  Future<void> sharePng(
    String fileName,
    Uint8List png,
    String text, {
    Rect? origin,
  });
}

class PlatformYearSharer implements YearSharer {
  const PlatformYearSharer();

  @override
  Future<void> sharePng(
    String fileName,
    Uint8List png,
    String text, {
    Rect? origin,
  }) => SharePlus.instance.share(
    ShareParams(
      files: [XFile.fromData(png, name: fileName, mimeType: 'image/png')],
      fileNameOverrides: [fileName],
      text: text,
      sharePositionOrigin: origin,
    ),
  );
}

final yearSharerProvider = Provider<YearSharer>(
  (ref) => const PlatformYearSharer(),
);

/// One card of the year: an eyebrow, a big figure, a line under it.
@immutable
class _CardData {
  const _CardData({
    required this.eyebrow,
    required this.big,
    required this.line,
    this.sub,
  });

  final String eyebrow;
  final String big;
  final String line;
  final String? sub;
}

List<_CardData> _cards(BuildContext context, YearInReview y) {
  final l10n = context.l10n;
  final lang = Localizations.localeOf(context).languageCode;
  final locale = Localizations.localeOf(context).toLanguageTag();
  final nf = NumberFormat.decimalPattern(locale);
  String weekday(int iso) =>
      DateFormat.EEEE(locale)
          .format(DateTime(2024, 1, iso)); // 2024-01-01 is a Monday
  String month(int m) => DateFormat.MMMM(locale).format(DateTime(2024, m));
  return [
    _CardData(
      eyebrow: l10n.yearTitle,
      big: '${y.year}',
      line: l10n.yearDaysTogether(y.daysTogether),
      sub: y.daysThisYear > 0 ? l10n.yearDaysThisYear(y.daysThisYear) : null,
    ),
    if (y.answers > 0)
      _CardData(
        eyebrow: l10n.yearAnswersEyebrow,
        big: nf.format(y.answers),
        line: l10n.yearAnswersLine,
        sub: y.rounds > 0 ? l10n.yearRounds(y.rounds) : null,
      ),
    if (y.topGames.isNotEmpty || y.weeklyGames > 0)
      _CardData(
        eyebrow: l10n.yearGamesEyebrow,
        big: y.topGames.isNotEmpty
            ? y.topGames.first.$1.resolve(lang)
            : nf.format(y.weeklyGames),
        line: y.topGames.isNotEmpty
            ? l10n.yearTopGame(y.topGames.first.$2)
            : l10n.yearWeeklyGames(y.weeklyGames),
        sub: y.topGames.isNotEmpty && y.weeklyGames > 0
            ? l10n.yearWeeklyGames(y.weeklyGames)
            : null,
      ),
    if (y.memories > 0)
      _CardData(
        eyebrow: l10n.yearMemoriesEyebrow,
        big: nf.format(y.memories),
        line: l10n.yearMemoriesLine,
        sub: y.photos > 0 ? l10n.yearPhotos(y.photos) : null,
      ),
    if (y.activeDays > 0)
      _CardData(
        eyebrow: l10n.yearRhythmEyebrow,
        big: nf.format(y.bestStreak),
        line: l10n.yearStreakLine,
        sub: [
          l10n.yearActiveDays(y.activeDays),
          if (y.busiestWeekday != null)
            l10n.yearBusiestDay(weekday(y.busiestWeekday!)),
          if (y.busiestMonth != null)
            l10n.yearBusiestMonth(month(y.busiestMonth!)),
        ].join(' · '),
      ),
  ];
}

/// Bizim yılımız: the year as a few cards you can swipe. Sharing sends one
/// card as a picture: figures only, no names, answers or photos.
class YearScreen extends ConsumerStatefulWidget {
  const YearScreen({super.key, this.preview = false});

  /// The hidden preview (outside 20 December – 15 January).
  final bool preview;

  @override
  ConsumerState<YearScreen> createState() => _YearScreenState();
}

class _YearScreenState extends ConsumerState<YearScreen> {
  final _controller = PageController(viewportFraction: 0.92);
  final _keys = <int, GlobalKey>{};
  var _page = 0;
  String? _notice;
  bool _sharing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _share(int index, String text) async {
    if (_sharing) return;
    setState(() => _sharing = true);
    try {
      final boundary =
          _keys[index]?.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (data == null) return;
      await ref
          .read(yearSharerProvider)
          .sharePng('atcha-bizim-yilimiz.png', data.buffer.asUint8List(), text);
    } on Object catch (e) {
      if (mounted) setState(() => _notice = mapError(e).message(context.l10n));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final async = ref.watch(yearInReviewProvider(widget.preview));
    final y = async.value;
    final cards = y != null && y.visible
        ? _cards(context, y)
        : const <_CardData>[];
    return AtchaPage(
      notice:
          _notice ??
          (async.hasError ? mapError(async.error!).message(l10n) : null),
      children: [
        Center(
          child: AtchaArt(
            AtchaArtwork.yearInReview,
            maxHeight: 148,
            fallback: SizedBox(
              height: 104,
              child: Center(
                child: ObjectGlyph(
                  AtchaObject.sparkles,
                  size: 64,
                  color: colors.rose,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AtchaSpace.lg),
        Eyebrow(
          y?.preview == true ? '${l10n.yearTitle} · preview' : l10n.yearEyebrow,
        ),
        const SizedBox(height: AtchaSpace.xxs),
        Semantics(
          header: true,
          child: Text(
            y != null && y.visible ? l10n.yearHeading(y.year) : l10n.yearTitle,
            style: type.title1.copyWith(color: colors.textPrimary),
          ),
        ),
        const SizedBox(height: AtchaSpace.lg),
        if (y == null)
          const SkeletonBox(height: 360, radius: AtchaRadius.lgAll)
        else if (cards.isEmpty)
          Text(
            l10n.yearEmpty,
            style: type.callout.copyWith(color: colors.textSecondary),
          )
        else ...[
          SizedBox(
            height: 400,
            child: PageView.builder(
              key: const ValueKey('year-pages'),
              controller: _controller,
              itemCount: cards.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (context, i) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.xs),
                child: RepaintBoundary(
                  key: _keys.putIfAbsent(i, GlobalKey.new),
                  child: _YearCard(data: cards[i]),
                ),
              ),
            ),
          ),
          const SizedBox(height: AtchaSpace.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < cards.length; i++)
                AnimatedContainer(
                  duration: context.motion.fast,
                  width: i == _page ? 18 : 6,
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    borderRadius: AtchaRadius.pillAll,
                    color: i == _page
                        ? colors.rose
                        : colors.textPrimary.withValues(alpha: 0.2),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AtchaSpace.lg),
          AtchaButton.secondary(
            key: const ValueKey('year-share'),
            label: l10n.yearShare,
            icon: AtchaIcons.share,
            loading: _sharing,
            onPressed: _sharing
                ? null
                : () => _share(_page, l10n.yearShareText),
          ),
          const SizedBox(height: AtchaSpace.sm),
          Text(
            l10n.yearSharePrivacy,
            textAlign: TextAlign.center,
            style: type.caption.copyWith(color: colors.textTertiary),
          ),
          const SizedBox(height: AtchaSpace.xl),
          AtchaButton.tertiary(
            key: const ValueKey('year-capsule'),
            label: l10n.yearToCapsule,
            onPressed: () => unawaited(context.push(Routes.capsule)),
          ),
        ],
        if (y != null && y.visible) _YearPostcards(year: y.year),
      ],
    );
  }
}

/// The year's postcards (one per month you looked back on), small, under the
/// figures: the year as the two of you wrote it. Nothing when there are none.
class _YearPostcards extends ConsumerWidget {
  const _YearPostcards({required this.year});

  final int year;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cards = [
      for (final c
          in ref.watch(monthlyCardsProvider).value ?? const <MonthlyCard>[])
        if (c.month.year == year) c,
    ]..sort((a, b) => a.month.compareTo(b.month));
    if (cards.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Column(
      key: const ValueKey('year-postcards'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AtchaSpace.x2l),
        const CanvasRule(),
        const SizedBox(height: AtchaSpace.lg),
        Text(
          l10n.monthlyYearCards,
          style: context.type.sectionTitle.copyWith(
            color: context.colors.textPrimary,
          ),
        ),
        const SizedBox(height: AtchaSpace.lg),
        LayoutBuilder(
          builder: (context, box) {
            final tile = (box.maxWidth - AtchaSpace.md) / 2;
            return BalancedGrid(
              minTileWidth: 150,
              children: [
                for (final c in cards)
                  AtchaPressable(
                    onPressed: () =>
                        context.push(Routes.monthlyCard(c.monthKey)),
                    semanticLabel: l10n.monthlyCardMonth(
                      TrMonth.of1(c.month.month).name,
                    ),
                    excludeChildSemantics: true,
                    pressScale: context.motion.pressScaleSubtle,
                    builder: (context, state) =>
                        Postcard(card: c, width: tile, compact: true),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _YearCard extends StatelessWidget {
  const _YearCard({required this.data});

  final _CardData data;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return Container(
      padding: const EdgeInsets.all(AtchaSpace.xl),
      decoration: BoxDecoration(
        borderRadius: AtchaRadius.lgAll,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.champagne.withValues(alpha: 0.22),
            colors.surfacePrimary,
          ],
        ),
        border: Border.all(color: colors.champagne.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Eyebrow(data.eyebrow, color: colors.champagne),
          const Spacer(),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              data.big,
              maxLines: 1,
              style: type.display.copyWith(color: colors.textPrimary),
            ),
          ),
          const SizedBox(height: AtchaSpace.sm),
          Text(
            data.line,
            style: type.title3.copyWith(color: colors.textPrimary),
          ),
          if (data.sub != null) ...[
            const SizedBox(height: AtchaSpace.sm),
            Text(
              data.sub!,
              style: type.callout.copyWith(color: colors.textSecondary),
            ),
          ],
          const Spacer(),
          Row(
            children: [
              Icon(AtchaIcons.sparkleFill, size: 14, color: colors.champagne),
              const SizedBox(width: AtchaSpace.xs),
              Text(
                'Atcha HS',
                style: type.caption.copyWith(color: colors.textTertiary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
