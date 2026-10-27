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
import '../../design/art/love.dart';
import '../../design/design.dart';
import '../monthly_review/domain/review_models.dart';
import '../monthly_review/domain/tr_month.dart';
import '../monthly_review/presentation/monthly_review_providers.dart';
import '../monthly_review/presentation/widgets/bab_frame.dart';
import '../monthly_review/presentation/widgets/month_style.dart';
import '../us/presentation/us_providers.dart';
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

/// The postcards of [year] in calendar order: the pages of the year's book.
List<MonthlyCard> yearCards(List<MonthlyCard> all, int year) => [
  for (final c in all)
    if (c.month.year == year) c,
]..sort((a, b) => a.month.compareTo(b.month));

/// Bizim yılımız (the board's `yearbook`): the year's postcards as the small
/// book they will fill, a paper-cut object for every month you looked back
/// on, and "Önizleyin" to turn its pages. Under it, for the season of the
/// year in review, its few figures as cards you can swipe (counts and days
/// only; sharing sends one card as a picture, never names or answers).
///
/// Nothing here prints or exports the book; the preview stays in the app.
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
    final at = context.at;
    final async = ref.watch(yearInReviewProvider(widget.preview));
    final y = async.value;
    final today = ref.watch(usTodayProvider);
    final year = y != null && y.visible ? y.year : today.year;
    final all = ref.watch(monthlyCardsProvider).value ?? const <MonthlyCard>[];
    final postcards = yearCards(all, year);
    final cards = y != null && y.visible
        ? _cards(context, y)
        : const <_CardData>[];
    return BabFrame(
      onExit: () => context.pop(),
      notice:
          _notice ??
          (async.hasError ? mapError(async.error!).message(l10n) : null),
      bottom: postcards.isEmpty
          ? null
          : AtButton(
              key: const ValueKey('year-book-preview'),
              label: l10n.yearBookPreview,
              kind: AtButtonKind.canvas,
              onPressed: () => unawaited(context.push(Routes.yearBookOf(year))),
            ),
      children: [
        Center(
          child: Text(
            '$year',
            style: AtType.eyebrow.copyWith(color: at.ivory2),
          ),
        ),
        const SizedBox(height: 6),
        Semantics(
          header: true,
          child: Text.rich(
            atRich(l10n.yearBookTitle, AtType.h2.copyWith(color: at.ivory)),
            textAlign: TextAlign.center,
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: Text(
              l10n.yearBookLead,
              textAlign: TextAlign.center,
              style: AtType.small.copyWith(color: at.ivory2),
            ),
          ),
        ),
        YearBookPaper(
          key: const ValueKey('year-book'),
          cards: postcards,
          closed: year < today.year,
        ),
        if (cards.isNotEmpty) ...[
          const SizedBox(height: 40),
          AtEyebrow(l10n.yearBookFigures),
          const SizedBox(height: 14),
          SizedBox(
            height: 400,
            child: PageView.builder(
              key: const ValueKey('year-pages'),
              controller: _controller,
              itemCount: cards.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (context, i) => Padding(
                padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
                child: RepaintBoundary(
                  key: _keys.putIfAbsent(i, GlobalKey.new),
                  child: _YearCard(data: cards[i], hue: _hueOf(i)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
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
                    borderRadius: BorderRadius.circular(3),
                    color: i == _page
                        ? at.hue(AtHue.nar).ink
                        : at.ivory.withValues(alpha: 0.2),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          AtButton(
            key: const ValueKey('year-share'),
            label: l10n.yearShare,
            kind: AtButtonKind.ghost,
            onPressed: _sharing
                ? null
                : () => unawaited(_share(_page, l10n.yearShareText)),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.yearSharePrivacy,
            textAlign: TextAlign.center,
            style: AtType.cap.copyWith(color: at.ivory3),
          ),
          const SizedBox(height: 12),
          AtLink(
            l10n.yearToCapsule,
            key: const ValueKey('year-capsule'),
            onPressed: () => unawaited(context.push(Routes.capsule)),
          ),
        ] else if (y != null && !y.visible && postcards.isEmpty) ...[
          const SizedBox(height: 28),
          Text(
            l10n.yearEmpty,
            textAlign: TextAlign.center,
            style: AtType.small.copyWith(color: at.ivory2),
          ),
        ],
      ],
    );
  }

  static AtHue _hueOf(int i) => const [
    AtHue.nar,
    AtHue.cini,
    AtHue.saffron,
    AtHue.lav,
    AtHue.sage,
  ][i % 5];
}

/// The book as a paper: the pair holding a heart over its top edge, a tile of
/// the month's own paper-cut object for every postcard, and two quiet lines
/// under them. No empty slots: a month you did not look back on leaves no
/// hole.
class YearBookPaper extends StatelessWidget {
  const YearBookPaper({super.key, required this.cards, this.closed = false});

  /// The year's postcards, January first.
  final List<MonthlyCard> cards;

  /// The year is over: the book says it is complete.
  final bool closed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final large = !babRoomForArt(context);
    return Padding(
      padding: EdgeInsets.only(top: large ? 40 : 132),
      child: LayoutBuilder(
        // The centred tape needs the paper's width.
        builder: (context, paperBox) => AtPaper(
          width: paperBox.maxWidth,
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
          tapes: const [AtTapeSpec.centre(AtHue.kraft)],
          over: [
            if (!large)
              const Positioned(
                top: -104,
                left: 0,
                right: 0,
                child: Center(child: BabScene(AtchaLove.heart, height: 150)),
              ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: large ? 0 : 34),
              if (cards.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    l10n.yearBookEmpty,
                    textAlign: TextAlign.center,
                    style: AtType.small.copyWith(color: at.ink2),
                  ),
                )
              else
                LayoutBuilder(
                  builder: (context, box) {
                    final tile = (box.maxWidth - 30) / 4;
                    return Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final c in cards) _MonthTile(card: c, size: tile),
                      ],
                    );
                  },
                ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      // Never a zero: with no postcard yet, only the other line.
                      cards.isEmpty ? '' : l10n.yearBookCount(cards.length),
                      style: AtType.cap.copyWith(color: at.ink2),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      closed ? l10n.yearBookClosed : l10n.yearBookOpen,
                      textAlign: TextAlign.end,
                      style: AtType.cap.copyWith(color: at.ink2),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One month of the book: the month's paper-cut object on a pale square of
/// its hue, a hard shadow under it.
class _MonthTile extends StatelessWidget {
  const _MonthTile({required this.card, required this.size});

  final MonthlyCard card;
  final double size;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final style = monthStyle(card.month.month);
    return AtchaPressable(
      onPressed: () => context.push(Routes.monthlyCard(card.monthKey)),
      semanticLabel: l10n.monthlyCardMonth(TrMonth.of1(card.month.month).name),
      excludeChildSemantics: true,
      pressScale: context.motion.pressScaleSubtle,
      borderRadius: BorderRadius.circular(14),
      minSize: Size.square(size),
      builder: (context, state) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: at.hue(style.hue).paper,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(color: Color(0x4014020A), offset: Offset(0, 2)),
          ],
        ),
        alignment: Alignment.center,
        child: AtObject(style.object, style.hue, size: size * 0.55),
      ),
    );
  }
}

/// One card of the year: an eyebrow, a big figure, a line under it.
class _YearCard extends StatelessWidget {
  const _YearCard({required this.data, required this.hue});

  final _CardData data;
  final AtHue hue;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return AtPaper(
      padding: const EdgeInsets.all(24),
      tapes: [AtTapeSpec(hue, left: 24)],
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AtEyebrow(data.eyebrow, onPaper: true),
            const Spacer(),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                data.big,
                maxLines: 1,
                style: AtType.display.copyWith(color: at.ink),
              ),
            ),
            const SizedBox(height: 8),
            Text.rich(
              TextSpan(text: data.line),
              style: AtType.lead.copyWith(color: at.ink),
            ),
            if (data.sub != null) ...[
              const SizedBox(height: 8),
              Text(data.sub!, style: AtType.small.copyWith(color: at.ink2)),
            ],
            const Spacer(),
            Text('Atcha HS', style: AtType.cap.copyWith(color: at.ink2)),
          ],
        ),
      ),
    );
  }
}
