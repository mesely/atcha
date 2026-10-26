import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/text/tr_case.dart';
import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../domain/memory.dart';
import 'memory_category.dart';
import 'memory_cover.dart';

/// Who is who, for the small avatar on each tile.
@immutable
class MemoryPeople {
  const MemoryPeople({
    required this.myId,
    required this.myName,
    this.partnerName,
    this.myImage,
    this.partnerImage,
  });

  final String? myId;
  final String myName;
  final String? partnerName;
  final ImageProvider? myImage;
  final ImageProvider? partnerImage;

  bool isMine(Memory m) => m.createdBy != null && m.createdBy == myId;
}

/// The gallery: memories grouped by month under typographic dividers, laid
/// out as a quilt. The newest memory with a photo opens as a feature tile;
/// then each month alternates a tall tile beside two stacked ones with a
/// row of even tiles. Columns grow with the width (2 on phones, 3 from
/// 560, 4 from 880); tiles never stretch past a comfortable size.
class MemoryMosaic extends StatelessWidget {
  const MemoryMosaic({
    super.key,
    required this.memories,
    required this.people,
    required this.onOpen,
  });

  final List<Memory> memories;
  final MemoryPeople people;
  final void Function(Memory memory) onOpen;

  static int columnsFor(double width) => width >= 880
      ? 4
      : width >= 560
      ? 3
      : 2;

  /// The gallery's rows (month dividers and tile rows) for [width], in
  /// order. Cheap: these are descriptions; a lazy list builds only the ones
  /// on screen, so photos below the fold are never fetched or decoded.
  List<Widget> rows(double width) {
    final months = <(DateTime, List<Memory>)>[];
    for (final m in memories) {
      final key = DateTime(m.happenedOn.year, m.happenedOn.month);
      if (months.isEmpty || months.last.$1 != key) {
        months.add((key, [m]));
      } else {
        months.last.$2.add(m);
      }
    }
    final n = columnsFor(width);
    var featureUsed = false;
    var index = 0;
    var pattern = 0;
    final children = <Widget>[];
    for (final (i, (month, items)) in months.indexed) {
      children.add(
        Padding(
          padding: EdgeInsets.only(
            top: i == 0 ? 0 : AtchaSpace.x2l,
            bottom: AtchaSpace.lg,
          ),
          child: _MonthDivider(month: month, count: items.length),
        ),
      );
      final queue = [...items];
      var first = true;
      while (queue.isNotEmpty) {
        final Widget row;
        if (!featureUsed && queue.first.photos.isNotEmpty) {
          featureUsed = true;
          row = _featureRow(queue.removeAt(0), width, n, index++);
        } else {
          featureUsed = true;
          final kind = pattern % 4;
          pattern++;
          final wantsTrio = kind == 0 || kind == 2;
          if (wantsTrio && queue.length >= 3) {
            final take = queue.take(3).toList();
            queue.removeRange(0, 3);
            row = _trioRow(take, width, n, mirrored: kind == 2, index);
            index += 3;
          } else if (queue.length >= n) {
            final take = queue.take(n).toList();
            queue.removeRange(0, n);
            row = _evenRow(take, width, n, index);
            index += n;
          } else {
            final take = [...queue];
            queue.clear();
            row = _evenRow(take, width, n, index);
            index += take.length;
          }
        }
        children.add(
          first
              ? row
              : Padding(
                  padding: const EdgeInsets.only(top: _gap),
                  child: row,
                ),
        );
        first = false;
      }
    }
    return children;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: rows(constraints.maxWidth),
      ),
    );
  }

  static const _gap = AtchaSpace.sm + 2;

  double _colWidth(double width, int n) => (width - _gap * (n - 1)) / n;

  Widget _featureRow(Memory m, double width, int n, int index) {
    final height = n == 2
        ? math.min(width * 1.08, 460.0)
        : math.min(width * 0.52, 520.0);
    return SizedBox(
      height: height,
      child: _tile(m, MemoryTileSize.feature, index),
    );
  }

  Widget _trioRow(
    List<Memory> items,
    double width,
    int n,
    int index, {
    required bool mirrored,
  }) {
    final col = _colWidth(width, n);
    final small = col * (n == 2 ? 0.86 : 0.78);
    final bigSpan = n == 2 ? 1 : n - (n ~/ 2);
    final big = _tile(items[0], MemoryTileSize.large, index);
    final stack = Column(
      children: [
        Expanded(child: _tile(items[1], MemoryTileSize.small, index + 1)),
        const SizedBox(height: _gap),
        Expanded(child: _tile(items[2], MemoryTileSize.small, index + 2)),
      ],
    );
    final bigWidget = Expanded(flex: bigSpan, child: big);
    final stackWidget = Expanded(flex: n - bigSpan, child: stack);
    return SizedBox(
      height: small * 2 + _gap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: mirrored
            ? [stackWidget, const SizedBox(width: _gap), bigWidget]
            : [bigWidget, const SizedBox(width: _gap), stackWidget],
      ),
    );
  }

  Widget _evenRow(List<Memory> items, double width, int n, int index) {
    final col = _colWidth(width, n);
    final k = items.length;
    // Fewer items than columns share the row (spans split as evenly as
    // possible); a lone memory reads as a wide tile.
    final spans = [for (var i = 0; i < k; i++) n ~/ k + (i < n % k ? 1 : 0)];
    final height = k == 1
        ? (n == 2 ? col * 1.15 : col * 0.9)
        : col * (n == 2 ? 1.22 : 1.1);
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, m) in items.indexed) ...[
            if (i > 0) const SizedBox(width: _gap),
            Expanded(
              flex: spans[i],
              child: _tile(
                m,
                k == 1 || spans[i] > 1
                    ? MemoryTileSize.large
                    : MemoryTileSize.medium,
                index + i,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _tile(Memory m, MemoryTileSize size, int index) => MemoryTile(
    memory: m,
    size: size,
    people: people,
    onPressed: () => onOpen(m),
  ).atchaEntrance(index: math.min(index, 8));
}

/// How large a gallery tile is drawn.
enum MemoryTileSize { feature, large, medium, small }

/// One memory in the gallery: its cover photo with a soft scrim, the title,
/// the day (and place), who added it and how many photos it holds. A
/// memory without photos is a note on ivory paper instead.
class MemoryTile extends StatelessWidget {
  const MemoryTile({
    super.key,
    required this.memory,
    required this.people,
    required this.onPressed,
    this.size = MemoryTileSize.medium,
  });

  final Memory memory;
  final MemoryPeople people;
  final VoidCallback onPressed;
  final MemoryTileSize size;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = DateFormat.yMMMMd(locale).format(memory.happenedOn);
    final radius = size == MemoryTileSize.feature
        ? AtchaRadius.lgAll
        : AtchaRadius.mdAll;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: l10n.memoriesTileLabel(memory.title, date),
      excludeChildSemantics: true,
      borderRadius: radius,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => memory.photos.isEmpty
          ? _NoteTile(memory: memory, size: size, people: people)
          : _PhotoTile(
              memory: memory,
              size: size,
              people: people,
              radius: radius,
            ),
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    required this.memory,
    required this.size,
    required this.people,
    required this.radius,
  });

  final Memory memory;
  final MemoryTileSize size;
  final MemoryPeople people;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final feature = size == MemoryTileSize.feature;
    final small = size == MemoryTileSize.small;
    final cover = memory.photos.first;
    final day = feature
        ? DateFormat.yMMMMd(locale).format(memory.happenedOn)
        : DateFormat.MMMd(locale).format(memory.happenedOn);
    final meta = [day, ?memory.locationLabel].join('  ·  ');
    final titleStyle = switch (size) {
      MemoryTileSize.feature => type.title2,
      MemoryTileSize.large => type.headline,
      _ => type.subhead.copyWith(fontWeight: FontWeight.w600),
    };
    final pad = feature ? AtchaSpace.xl : AtchaSpace.md;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: colors.shade(0.45),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: memoryPhotoHeroTag(cover.id),
              child: MemoryCoverImage(path: cover.storagePath),
            ),
            // The scrim: clear at the top, deep wine under the words.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: feature ? const [0.35, 1] : const [0.3, 1],
                  colors: [
                    colors.photoScrim(0),
                    colors.photoScrim(feature ? 0.86 : 0.8),
                  ],
                ),
              ),
            ),
            // A lit hairline so the photo sits on the wine like a print.
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(
                  color: colors.textPrimary.withValues(alpha: 0.08),
                ),
              ),
            ),
            if (memory.photos.length > 1)
              PositionedDirectional(
                top: small ? AtchaSpace.sm : AtchaSpace.md,
                end: small ? AtchaSpace.sm : AtchaSpace.md,
                child: _CountPill(count: memory.photos.length),
              ),
            PositionedDirectional(
              start: pad,
              end: pad,
              bottom: feature ? AtchaSpace.xl : AtchaSpace.md,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (feature) ...[
                          Eyebrow(
                            memoryCategoryName(l10n, memory.category),
                            color: colors.onPhoto.withValues(alpha: 0.85),
                          ),
                          const SizedBox(height: AtchaSpace.sm),
                        ],
                        Text(
                          memory.title,
                          maxLines: small ? 1 : 2,
                          overflow: TextOverflow.ellipsis,
                          style: titleStyle.copyWith(color: colors.onPhoto),
                          textScaler: feature
                              ? AtchaType.displayScaler(context)
                              : null,
                        ),
                        SizedBox(height: feature ? AtchaSpace.sm : 2),
                        Text(
                          meta,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: (feature ? type.subhead : type.caption)
                              .copyWith(
                                color: colors.onPhoto.withValues(alpha: 0.85),
                              ),
                        ),
                      ],
                    ),
                  ),
                  if (!small) ...[
                    const SizedBox(width: AtchaSpace.sm),
                    _Author(
                      memory: memory,
                      people: people,
                      size: feature ? 36 : 28,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return GlassSurface(
      borderRadius: AtchaRadius.pillAll,
      padding: const EdgeInsets.symmetric(
        horizontal: AtchaSpace.sm,
        vertical: AtchaSpace.xs,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(AtchaIcons.gallery, size: 13, color: colors.textPrimary),
          const SizedBox(width: AtchaSpace.xs),
          Text(
            '$count',
            style: context.type.caption.copyWith(color: colors.textPrimary),
          ),
        ],
      ),
    );
  }
}

class _Author extends StatelessWidget {
  const _Author({
    required this.memory,
    required this.people,
    required this.size,
  });

  final Memory memory;
  final MemoryPeople people;
  final double size;

  @override
  Widget build(BuildContext context) {
    final mine = people.isMine(memory);
    return Avatar(
      initial: mine ? people.myName : people.partnerName,
      role: mine ? AvatarRole.you : AvatarRole.partner,
      image: mine ? people.myImage : people.partnerImage,
      size: size,
    );
  }
}

/// A memory kept in words only: a note on ivory paper, the category's
/// keepsake object tucked into the corner.
class _NoteTile extends StatelessWidget {
  const _NoteTile({
    required this.memory,
    required this.size,
    required this.people,
  });

  final Memory memory;
  final MemoryTileSize size;
  final MemoryPeople people;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final small = size == MemoryTileSize.small;
    final big = size == MemoryTileSize.feature || size == MemoryTileSize.large;
    final pad = small ? AtchaSpace.md : AtchaSpace.lg;
    final objectSize = small ? 52.0 : (big ? 84.0 : 64.0);
    return PaperCard(
      padding: EdgeInsets.zero,
      borderRadius: AtchaRadius.mdAll,
      child: Stack(
        children: [
          PositionedDirectional(
            top: -objectSize * 0.12,
            end: -objectSize * 0.14,
            child: Opacity(
              opacity: 0.95,
              child: ArtObject(
                memoryCategoryObject(memory.category),
                size: objectSize,
                glowColor: colors.rose,
                tilt: 10,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(pad),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsetsDirectional.only(end: objectSize * 0.55),
                  child: Text(
                    localUpper(
                      context,
                      memoryCategoryName(l10n, memory.category),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: type.overline.copyWith(
                      color: colors.onPaperTertiary,
                    ),
                  ),
                ),
                SizedBox(height: small ? AtchaSpace.xs : AtchaSpace.sm),
                Flexible(
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(
                      end: small ? objectSize * 0.45 : 0,
                    ),
                    child: Text(
                      memory.title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: (big ? type.title3 : type.headline).copyWith(
                        color: colors.onPaper,
                      ),
                    ),
                  ),
                ),
                if (!small && memory.body != null) ...[
                  const SizedBox(height: AtchaSpace.sm),
                  Flexible(
                    child: Text(
                      memory.body!,
                      overflow: TextOverflow.fade,
                      style: type.subhead.copyWith(
                        color: colors.onPaperSecondary,
                        height: 1.45,
                      ),
                    ),
                  ),
                ] else
                  const Spacer(),
                if (!small) const SizedBox(height: AtchaSpace.sm),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        DateFormat.MMMd(locale).format(memory.happenedOn),
                        maxLines: 1,
                        style: type.caption.copyWith(
                          color: colors.onPaperTertiary,
                        ),
                      ),
                    ),
                    _Author(
                      memory: memory,
                      people: people,
                      size: small ? 24 : 28,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthDivider extends StatelessWidget {
  const _MonthDivider({required this.month, required this.count});

  final DateTime month;
  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final title = Text.rich(
      TextSpan(
        children: [
          TextSpan(text: DateFormat.MMMM(locale).format(month)),
          const TextSpan(text: '  '),
          TextSpan(
            text: '${month.year}',
            style: TextStyle(
              color: colors.textTertiary,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
      style: type.title2.copyWith(color: colors.textPrimary),
    );
    final countText = context.l10n.memoriesCount(count);
    final countStyle = type.caption.copyWith(color: colors.textTertiary);
    final countLabel = Text(countText, style: countStyle);
    final rule = Container(
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colors.textPrimary.withValues(alpha: 0.2),
            colors.textPrimary.withValues(alpha: 0.04),
          ],
        ),
      ),
    );
    return Semantics(
      header: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // One line while the month, a short rule and the count fit;
          // at large text the count and the rule move under the month.
          final scaler = MediaQuery.textScalerOf(context);
          final direction = Directionality.of(context);
          double widthOf(InlineSpan span) {
            final painter = TextPainter(
              text: span,
              textDirection: direction,
              textScaler: scaler,
              maxLines: 1,
            )..layout();
            final w = painter.width;
            painter.dispose();
            return w;
          }

          final needed =
              widthOf(
                TextSpan(
                  text:
                      '${DateFormat.MMMM(locale).format(month)}  '
                      '${month.year}',
                  style: type.title2,
                ),
              ) +
              widthOf(TextSpan(text: countText, style: countStyle)) +
              AtchaSpace.md * 2 +
              AtchaSpace.xl;
          if (needed <= constraints.maxWidth) {
            return Row(
              children: [
                title,
                const SizedBox(width: AtchaSpace.md),
                Expanded(child: rule),
                const SizedBox(width: AtchaSpace.md),
                countLabel,
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              title,
              const SizedBox(height: AtchaSpace.xs),
              Row(
                children: [
                  Flexible(child: countLabel),
                  const SizedBox(width: AtchaSpace.md),
                  Expanded(child: rule),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// [MemoryMosaic] as a lazy sliver: rows are built (and their photos
/// signed and decoded) only as they scroll into view.
class SliverMemoryMosaic extends StatelessWidget {
  const SliverMemoryMosaic({super.key, required this.mosaic});

  final MemoryMosaic mosaic;

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final rows = mosaic.rows(constraints.crossAxisExtent);
        return SliverList.builder(
          itemCount: rows.length,
          itemBuilder: (context, i) => rows[i],
        );
      },
    );
  }
}
