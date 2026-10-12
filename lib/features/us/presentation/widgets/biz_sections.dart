import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../dates/domain/important_date.dart';
import '../../../insights/domain/insights_overview.dart';
import '../../../insights/presentation/insights_providers.dart';
import '../../../memories/data/stored_photo_image.dart';
import '../../../memories/presentation/memory_providers.dart';
import '../../../question/presentation/answer_text.dart';
import '../../../saved/domain/saved_item.dart';
import '../../domain/timeline_entry.dart';
import '../us_format.dart';

/// Grows a fixed-height shelf with the text size, so cards keep their
/// words at large type instead of clipping them.
double scaledShelfHeight(BuildContext context, double base) {
  final scale = MediaQuery.textScalerOf(context).scale(1);
  return base * (1 + (math.max(scale, 1) - 1) * 0.55);
}

String _language(BuildContext context) =>
    Localizations.localeOf(context).languageCode;

String _locale(BuildContext context) =>
    Localizations.localeOf(context).toLanguageTag();

// ───────────────────────────── Yaklaşan ─────────────────────────────

const double _dateCardWidth = 156;
const double _dateCardHeight = 196;

/// Months, not days, from this many days out.
const int _countdownDaysLimit = 100;
const double _daysPerMonth = 30.44;

/// Upcoming important dates as a shelf of glass countdown cards, each with
/// its object; or, before any exist, one invitation to add them.
class UpcomingDatesShelf extends StatelessWidget {
  const UpcomingDatesShelf({
    super.key,
    required this.dates,
    required this.today,
    required this.side,
    required this.onOpenDates,
  });

  /// Soonest first; null while loading.
  final List<ImportantDate>? dates;
  final DateTime today;
  final double side;
  final VoidCallback onOpenDates;

  @override
  Widget build(BuildContext context) {
    final list = dates;
    final height = scaledShelfHeight(context, _dateCardHeight);
    if (list == null) {
      return AtchaShelf.children(
        height: height,
        itemWidth: _dateCardWidth,
        padding: EdgeInsets.symmetric(horizontal: side),
        children: [
          for (var i = 0; i < 3; i++)
            const Skeleton(child: SkeletonBox(height: double.infinity)),
        ],
      );
    }
    if (list.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: side),
        child: _Invitation(
          artwork: AtchaArtwork.datesEmpty,
          object: AtchaObject.birthdayCake,
          title: context.l10n.usDatesEmptyTitle,
          body: context.l10n.usDatesEmptyBody,
          actionLabel: context.l10n.usDatesEmptyAction,
          actionIcon: AtchaIcons.addDate,
          onAction: onOpenDates,
        ),
      );
    }
    return AtchaShelf.children(
      height: height,
      itemWidth: _dateCardWidth,
      padding: EdgeInsets.symmetric(horizontal: side),
      semanticLabel: context.l10n.usUpcomingTitle,
      children: [
        for (final d in list)
          _DateCard(date: d, today: today, onPressed: onOpenDates),
        _AddDateCard(onPressed: onOpenDates),
      ],
    );
  }
}

class _DateCard extends StatelessWidget {
  const _DateCard({
    required this.date,
    required this.today,
    required this.onPressed,
  });

  final ImportantDate date;
  final DateTime today;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final next = date.nextOccurrence(today) ?? date.date;
    final days = daysBetween(today, next);
    // The derived anniversary carries no stored title.
    final title = date.isRelationship ? l10n.datesStoryAnniversary : date.title;
    final soon = days <= 1;
    final dayLabel = DateFormat.MMMMd(_locale(context)).format(next);

    final (String figure, String? unit) = switch (days) {
      <= 0 => (l10n.datesToday, null),
      1 => (l10n.datesTomorrow, null),
      < _countdownDaysLimit => ('$days', l10n.usCountdownDays(days)),
      _ => () {
        final months = (days / _daysPerMonth).round();
        return ('$months', l10n.usCountdownMonths(months));
      }(),
    };
    final distance = unit == null ? figure : '$figure $unit';

    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: l10n.usCountdownSemantics(title, dayLabel, distance),
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => GlassSurface(
        tint: soon
            ? colors.champagne.withValues(alpha: 0.12)
            : (state.highlighted ? colors.glassHighlight : null),
        padding: const EdgeInsets.fromLTRB(
          AtchaSpace.lg,
          AtchaSpace.md,
          AtchaSpace.lg,
          AtchaSpace.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AtchaSpace.sm,
                vertical: AtchaSpace.xs,
              ),
              decoration: BoxDecoration(
                color: colors.glassHighlight,
                borderRadius: AtchaRadius.smAll,
              ),
              child: Text(
                DateFormat.MMM(_locale(context)).format(next).toUpperCase(),
                style: type.caption.copyWith(color: colors.textSecondary),
              ),
            ),
            const Spacer(),
            Text(
              figure,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: (unit == null ? type.title2 : type.number).copyWith(
                color: soon ? colors.champagne : colors.textPrimary,
              ),
            ),
            if (unit != null)
              Text(
                unit,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: type.caption.copyWith(color: colors.textSecondary),
              ),
            const SizedBox(height: AtchaSpace.sm),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: type.subhead.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              dayLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: type.footnote.copyWith(color: colors.textTertiary),
            ),
          ],
        ),
      ),
    );
  }
}

/// The last card of the shelf: a hairline outline and a plus.
class _AddDateCard extends StatelessWidget {
  const _AddDateCard({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final label = context.l10n.usDateAdd;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: label,
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      builder: (context, state) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.lgAll,
          border: Border.all(
            color: state.highlighted ? colors.borderStrong : colors.glassBorder,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                AtchaIcons.addDate,
                size: AtchaIcons.scaled(context, AtchaIcons.size),
                color: colors.textSecondary,
              ),
              const SizedBox(height: AtchaSpace.sm),
              Text(
                label,
                textAlign: TextAlign.center,
                style: context.type.subhead.copyWith(
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── Anılar ─────────────────────────────

const double _mosaicHeight = 236;
const double _mosaicLeadWidth = 184;

/// Recent memories as a photo mosaic: the newest one large, the rest in
/// stacked pairs, and a camera tile at the end. Before any exist, an
/// illustrated invitation.
class MemoriesStrip extends StatelessWidget {
  const MemoriesStrip({
    super.key,
    required this.memories,
    required this.side,
    required this.onOpenMemory,
    required this.onAddMemory,
    this.emptyBody,
  });

  /// Newest first; null while loading.
  final List<MemoryEntry>? memories;
  final double side;
  final ValueChanged<String> onOpenMemory;
  final VoidCallback onAddMemory;

  /// The invitation's sentence (solo spaces say something different).
  final String? emptyBody;

  @override
  Widget build(BuildContext context) {
    final list = memories;
    final l10n = context.l10n;
    final height = scaledShelfHeight(context, _mosaicHeight);
    final lead = height * _mosaicLeadWidth / _mosaicHeight;
    final small = (height - AtchaSpace.sm) / 2;
    if (list == null) {
      return SizedBox(
        height: height,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: side),
          child: const Skeleton(child: SkeletonBox(height: double.infinity)),
        ),
      );
    }
    if (list.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: side),
        child: _Invitation(
          artwork: AtchaArtwork.memoriesHero,
          scene: AtchaIllustration.emptyMemories,
          title: l10n.usMemoriesEmptyTitle,
          body: emptyBody ?? l10n.usMemoriesEmptyBody,
          actionLabel: l10n.usAddMemory,
          actionIcon: AtchaIcons.camera,
          onAction: onAddMemory,
          paper: true,
        ),
      );
    }

    // The newest memory leads; the others pair up in columns; the camera
    // tile takes the last free slot.
    final rest = <Widget>[
      for (final m in list.skip(1))
        _MemoryTile(
          memory: m,
          width: small,
          height: small,
          onPressed: () => onOpenMemory(m.id),
        ),
      _AddMemoryTile(size: small, onPressed: onAddMemory),
    ];
    final columns = <Widget>[
      _MemoryTile(
        memory: list.first,
        width: lead,
        height: height,
        lead: true,
        onPressed: () => onOpenMemory(list.first.id),
      ),
      for (var i = 0; i < rest.length; i += 2)
        Column(
          children: [
            rest[i],
            if (i + 1 < rest.length) ...[
              const SizedBox(height: AtchaSpace.sm),
              rest[i + 1],
            ],
          ],
        ),
    ];
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        padding: EdgeInsets.symmetric(horizontal: side),
        itemCount: columns.length,
        separatorBuilder: (_, _) => const SizedBox(width: AtchaSpace.sm),
        itemBuilder: (context, i) => columns[i],
      ),
    );
  }
}

/// One memory in the mosaic: its cover photo with the title set on a soft
/// shade, or, without photos, a slip of paper with its object.
class _MemoryTile extends ConsumerWidget {
  const _MemoryTile({
    required this.memory,
    required this.width,
    required this.height,
    required this.onPressed,
    this.lead = false,
  });

  final MemoryEntry memory;
  final double width;
  final double height;
  final VoidCallback onPressed;

  /// The large tile: room for the date under the title.
  final bool lead;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final type = context.type;
    final path = memory.coverPath;
    final date = dayMonth(_locale(context), memory.day);
    final label = [memory.title, date].join(', ');

    if (path == null) {
      return SizedBox(
        width: width,
        height: height,
        child: PaperCard(
          padding: const EdgeInsets.all(AtchaSpace.md),
          borderRadius: AtchaRadius.mdAll,
          onPressed: onPressed,
          semanticLabel: label,
          child: Builder(
            builder: (context) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.topStart,
                    child: ArtObject(
                      _memoryObject(memory.category),
                      size: lead ? 88 : 48,
                      glow: false,
                    ),
                  ),
                ),
                Text(
                  memory.title,
                  maxLines: lead ? 3 : 2,
                  overflow: TextOverflow.ellipsis,
                  style: (lead ? type.headline : type.footnote).copyWith(
                    color: context.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (lead) ...[
                  const SizedBox(height: AtchaSpace.xxs),
                  Text(
                    date,
                    style: type.caption.copyWith(color: context.inkTertiary),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    final photo = ref.watch(storedPhotoProvider(path));
    final placeholder = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors.raisedGradient.colors,
        ),
      ),
    );
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: label,
      excludeChildSemantics: true,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => SizedBox(
        width: width,
        height: height,
        child: ClipRRect(
          borderRadius: AtchaRadius.mdAll,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image(
                image: ResizeImage(
                  photo,
                  width: photoDecodeWidth(
                    width,
                    MediaQuery.devicePixelRatioOf(context),
                  ),
                  policy: ResizeImagePolicy.fit,
                ),
                fit: BoxFit.cover,
                gaplessPlayback: true,
                frameBuilder: (context, child, frame, sync) =>
                    frame == null && !sync ? placeholder : child,
                errorBuilder: (_, _, _) => placeholder,
              ),
              // A shade only under the words, so the photo stays a photo.
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.45, 1],
                    colors: [colors.photoScrim(0), colors.photoScrim(0.78)],
                  ),
                ),
              ),
              Positioned(
                left: AtchaSpace.md,
                right: AtchaSpace.md,
                bottom: AtchaSpace.md,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      memory.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: (lead ? type.headline : type.footnote).copyWith(
                        color: colors.onPhoto,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (lead) ...[
                      const SizedBox(height: AtchaSpace.xxs),
                      Text(
                        [date, ?memory.locationLabel].join('  ·  '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: type.caption.copyWith(
                          color: colors.onPhoto.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (state.highlighted) ColoredBox(color: colors.pressOverlay),
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: AtchaRadius.mdAll,
                  border: Border.all(color: colors.glassBorder),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

AtchaObject _memoryObject(MemoryCategory c) => switch (c) {
  MemoryCategory.trip => AtchaObject.airplane,
  MemoryCategory.date => AtchaObject.wineGlass,
  MemoryCategory.home => AtchaObject.houseWithGarden,
  MemoryCategory.milestone => AtchaObject.glowingStar,
  MemoryCategory.moment || MemoryCategory.other => AtchaObject.framedPicture,
};

class _AddMemoryTile extends StatelessWidget {
  const _AddMemoryTile({required this.size, required this.onPressed});

  final double size;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final label = context.l10n.usAddMemory;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: label,
      excludeChildSemantics: true,
      builder: (context, state) => SizedBox.square(
        dimension: size,
        child: GlassSurface(
          borderRadius: AtchaRadius.mdAll,
          tint: state.highlighted ? colors.glassHighlight : null,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  AtchaIcons.camera,
                  size: AtchaIcons.scaled(context, AtchaIcons.size),
                  color: colors.textPrimary,
                ),
                const SizedBox(height: AtchaSpace.sm),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: context.type.footnote.copyWith(
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── Sizden notlar ─────────────────────────────

/// A taste of the insights: one big honest number and one or two warm
/// sentences, never a score. Bare type on the wine, with the themes'
/// objects at the side.
class InsightsTeaser extends StatelessWidget {
  const InsightsTeaser({
    super.key,
    required this.overview,
    required this.onOpen,
  });

  final AsyncValue<InsightsOverview?> overview;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final lang = _language(context);
    final data = overview.value;
    if (data == null) {
      if (overview.isLoading) {
        return Skeleton(child: SkeletonBox.lines(3));
      }
      return const SizedBox.shrink();
    }
    final answered = data.totals.answeredTogether;
    final early = answered < insightsMinimumAnswered;
    final sentences = <String>[
      if (early)
        l10n.usInsightsEarly
      else ...[
        if (data.themesThisMonth.firstOrNull ?? data.themesOverall.firstOrNull
            case final theme?)
          data.themesThisMonth.isNotEmpty
              ? l10n.insightsThemesThisMonth(theme.title.resolve(lang))
              : l10n.insightTopPack(theme.title.resolve(lang)),
        if (data.learned.count > 0)
          l10n.insightsLearnedSentence(data.learned.count)
        else if (data.thisMonth.togetherDays.isNotEmpty)
          l10n.insightsMonthDays(data.thisMonth.togetherDays.length),
      ],
    ];
    final objects = [
      for (final t in data.themesOverall.take(3)) AtchaObject.forPack(t.packId),
    ];

    return AtchaPressable(
      onPressed: onOpen,
      semanticLabel: [
        if (!early) '$answered ${l10n.usInsightsAnsweredLabel(answered)}',
        ...sentences,
      ].join('. '),
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => GlassSurface(
        tint: state.highlighted ? colors.glassHighlight : null,
        padding: const EdgeInsets.all(AtchaSpace.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: early
                      ? const ArtObject(AtchaObject.seedling, size: 64)
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$answered',
                              style: type.numeral.copyWith(
                                color: colors.textPrimary,
                              ),
                              textScaler: AtchaType.displayScaler(context),
                            ),
                            Text(
                              l10n.usInsightsAnsweredLabel(answered),
                              style: type.subhead.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                ),
                if (!early && objects.isNotEmpty)
                  ArtObject(objects.first, size: 76, tilt: 8),
              ],
            ),
            for (final (i, s) in sentences.indexed) ...[
              SizedBox(height: i == 0 ? AtchaSpace.lg : AtchaSpace.xs),
              Text(
                s,
                style: (i == 0 ? type.callout : type.subhead).copyWith(
                  color: i == 0 ? colors.textPrimary : colors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ───────────────────────────── Kaydedilenler ─────────────────────────────

/// The newest saved reveal as a pull-quote on paper: the question, then
/// both answers with your faces. A second sheet peeks behind it when
/// there are more.
class SavedTeaser extends StatelessWidget {
  const SavedTeaser({
    super.key,
    required this.saved,
    required this.count,
    required this.yourName,
    required this.partnerName,
    required this.onOpen,
    this.yourImage,
    this.partnerImage,
  });

  final SavedItem saved;
  final int count;
  final String yourName;
  final String partnerName;
  final ImageProvider? yourImage;
  final ImageProvider? partnerImage;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final prompt = saved.item.prompt.resolve(_language(context));
    final mine = saved.mine == null
        ? ''
        : answerText(
            context,
            saved.item,
            saved.mine!.value,
            answererName: yourName,
            otherName: partnerName,
          );
    final theirs = saved.partner == null
        ? ''
        : answerText(
            context,
            saved.item,
            saved.partner!.value,
            answererName: partnerName,
            otherName: yourName,
          );
    return PaperCard(
      stack: count > 1 ? 1 : 0,
      tilt: -0.008,
      onPressed: onOpen,
      semanticLabel: [
        l10n.savedTitle,
        prompt,
        '$yourName: $mine',
        '$partnerName: $theirs',
      ].join('. '),
      padding: const EdgeInsets.fromLTRB(
        AtchaSpace.xl,
        AtchaSpace.xl,
        AtchaSpace.xl,
        AtchaSpace.lg,
      ),
      child: Builder(
        builder: (context) {
          final type = context.type;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    AtchaIcons.bookmarkFill,
                    size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
                    color: context.colors.roseDeep,
                  ),
                  const SizedBox(width: AtchaSpace.sm),
                  Expanded(
                    child: Eyebrow.parts([
                      savedKindLabel(l10n, saved.kind.name),
                      longDate(_locale(context), saved.day ?? saved.savedAt),
                    ]),
                  ),
                ],
              ),
              const SizedBox(height: AtchaSpace.md),
              Text(
                l10n.quoted(prompt),
                style: type.title3.copyWith(color: context.ink),
              ),
              const SizedBox(height: AtchaSpace.lg),
              SavedVoice(
                name: yourName,
                image: yourImage,
                role: AvatarRole.you,
                text: mine,
              ),
              const SizedBox(height: AtchaSpace.md),
              SavedVoice(
                name: partnerName,
                image: partnerImage,
                role: AvatarRole.partner,
                text: theirs,
              ),
              const SizedBox(height: AtchaSpace.lg),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.savedCount(count),
                      style: type.footnote.copyWith(color: context.inkTertiary),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// One person's answer on a saved card: their face, then the words.
class SavedVoice extends StatelessWidget {
  const SavedVoice({
    super.key,
    required this.name,
    required this.role,
    required this.text,
    this.image,
    this.maxLines = 3,
  });

  final String name;
  final AvatarRole role;
  final String text;
  final ImageProvider? image;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Avatar(initial: name, role: role, image: image, size: 28),
        const SizedBox(width: AtchaSpace.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: type.caption.copyWith(
                  color: role == AvatarRole.partner
                      ? context.colors.partnerOnPaper
                      : context.inkSecondary,
                ),
              ),
              const SizedBox(height: AtchaSpace.xxs),
              Text(
                text,
                maxLines: maxLines,
                overflow: TextOverflow.ellipsis,
                style: type.callout.copyWith(color: context.ink),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// "Günün sorusu", "Oyun", "Rehber", "Kendi sorunuz" for an activity kind
/// (`daily`, `game`, `guide`, `custom`).
String savedKindLabel(AppLocalizations l10n, String kind) => switch (kind) {
  'game' => l10n.timelineGame,
  'guide' => l10n.timelineGuide,
  'custom' => l10n.timelineAsk,
  _ => l10n.timelineDailyQuestion,
};

// ───────────────────────────── invitations ─────────────────────────────

/// An empty section as an invitation: art, one line, one sentence, one
/// way in. Paper when it is the focal point, glass otherwise.
class _Invitation extends StatelessWidget {
  const _Invitation({
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.onAction,
    this.artwork,
    this.object,
    this.scene,
    this.actionIcon,
    this.paper = false,
  });

  /// Bespoke art; [scene] / [object] stand in until it is built.
  final AtchaArtwork? artwork;
  final AtchaObject? object;
  final AtchaIllustration? scene;
  final String title;
  final String body;
  final String actionLabel;
  final IconData? actionIcon;
  final VoidCallback onAction;
  final bool paper;

  @override
  Widget build(BuildContext context) {
    Widget content(BuildContext context) {
      final type = context.type;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (artwork case final a? when a.isBuilt(context.colors.variant))
            paper
                ? AtchaArtWindow(a, height: 132)
                : Center(child: AtchaArt(a, maxHeight: 132))
          else if (scene case final s?)
            Center(child: AtchaScene(s, height: 132))
          else if (object case final o?)
            ArtObject(o, size: 72),
          const SizedBox(height: AtchaSpace.md),
          Text(title, style: type.headline.copyWith(color: context.ink)),
          const SizedBox(height: AtchaSpace.xs),
          Text(body, style: type.subhead.copyWith(color: context.inkSecondary)),
          const SizedBox(height: AtchaSpace.lg),
          if (paper)
            AtchaButton.primary(
              label: actionLabel,
              icon: actionIcon,
              onPressed: onAction,
              compact: true,
            )
          else
            AtchaButton.secondary(
              label: actionLabel,
              icon: actionIcon,
              onPressed: onAction,
              compact: true,
              expand: false,
            ),
        ],
      );
    }

    if (paper) {
      return PaperCard(child: Builder(builder: content));
    }
    return GlassSurface(
      padding: const EdgeInsets.all(AtchaSpace.xl),
      child: Builder(builder: content),
    );
  }
}
