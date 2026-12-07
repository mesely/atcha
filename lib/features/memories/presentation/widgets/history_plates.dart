import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../design/design.dart';
import '../../data/history_repository.dart';
import '../../domain/memory.dart';
import 'memory_category.dart';
import 'memory_cover.dart';

/// One dated thing on a Geçmiş page: a memory, or a day on which one of you
/// saved a conversation.
@immutable
class PlateEntry {
  const PlateEntry.memory(Memory this.memory) : day = null;

  const PlateEntry.day(HistoryDay this.day) : memory = null;

  final Memory? memory;
  final HistoryDay? day;

  DateTime get when => memory?.happenedOn ?? day!.day;
}

/// The object and hue a memory without a photo wears: its category's own,
/// and for everyday moments one of a few, fixed by the memory so it never
/// changes between visits.
(String, AtHue) plateObjectFor(Memory m) {
  switch (m.category) {
    case MemoryCategory.trip:
      return ('sunset', AtHue.cini);
    case MemoryCategory.date:
      return ('mug', AtHue.saffron);
    case MemoryCategory.home:
      return ('tree', AtHue.sage);
    case MemoryCategory.milestone:
      return ('balloons', AtHue.nar);
    case MemoryCategory.moment:
    case MemoryCategory.other:
      const pool = [
        ('camera', AtHue.kraft),
        ('letter', AtHue.rose),
        ('sprout', AtHue.sage),
        ('star', AtHue.lav),
        ('key', AtHue.coral),
      ];
      var h = 0;
      for (final c in m.id.codeUnits) {
        h = (h * 31 + c) & 0x7fffffff;
      }
      return pool[h % pool.length];
  }
}

/// One dated tile of the Geçmiş grid, the way a timeline lays photos out: a
/// square that fills its column, the photo edge to edge under a soft shade, a
/// date plate (the day over the month) at the foot on the left and the memory's
/// title beside it in white. A memory without a photo is its object on its own
/// colour; a saved conversation is the line that was said.
class HistoryPlate extends StatelessWidget {
  const HistoryPlate({
    super.key,
    required this.entry,
    required this.partnerName,
    required this.onOpenMemory,
    required this.onOpenDay,
  });

  final PlateEntry entry;
  final String partnerName;
  final void Function(Memory memory) onOpenMemory;
  final void Function(HistoryDay day) onOpenDay;

  /// The corners of the tiles: the cards' own, softened.
  static const double radius = 18;

  /// The gap between tiles.
  static const double gap = 10;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final memory = entry.memory;
    final long = DateFormat.yMMMMd(locale).format(entry.when);
    final title = memory != null
        ? plateTitle(context, memory)
        : l10n.historyLearnedAbout(partnerName);
    final label = memory != null
        ? l10n.memoriesTileLabel(memory.title, long)
        : '$title: ${entry.day!.learned!.text}';
    final hasPhoto = memory != null && memory.photos.isNotEmpty;
    final (object, hue) = memory != null
        ? plateObjectFor(memory)
        : ('cards', AtHue.lav);
    final tone = at.hue(hue);
    final onPhoto = hasPhoto;
    final ink = onPhoto ? Colors.white : at.ink;

    Widget face;
    if (hasPhoto) {
      final cover = memory.photos.first;
      face = Stack(
        fit: StackFit.expand,
        children: [
          Hero(
            tag: memoryPhotoHeroTag(cover.id),
            child: MemoryCoverImage(path: cover.storagePath),
          ),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment(0, -.1),
                  colors: [Color(0xD9120408), Color(0x00120408)],
                ),
              ),
            ),
          ),
          if (memory.photos.length > 1)
            Positioned(
              top: 8,
              right: 8,
              child: _CountPill(count: memory.photos.length),
            ),
        ],
      );
    } else if (memory != null) {
      face = Center(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 34),
          child: FractionallySizedBox(
            widthFactor: .46,
            child: AtObject(object, hue, size: 120),
          ),
        ),
      );
    } else {
      face = Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 56),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AtIcon(AtIcons.quote, size: 18, color: at.ink2),
            const SizedBox(height: 4),
            Expanded(
              child: Text(
                entry.day!.learned!.text,
                maxLines: 6,
                overflow: TextOverflow.ellipsis,
                style: AtType.lead.copyWith(
                  fontSize: 15,
                  height: 20 / 15,
                  fontStyle: FontStyle.italic,
                  color: at.ink,
                ),
                textScaler: MediaQuery.textScalerOf(context)
                    .clamp(maxScaleFactor: 1.3),
              ),
            ),
          ],
        ),
      );
    }

    return AtchaPressable(
      key: memory != null
          ? ValueKey('plate-${memory.id}')
          : ValueKey('plate-day-${entry.day!.learned!.activityId}'),
      onPressed: () =>
          memory != null ? onOpenMemory(memory) : onOpenDay(entry.day!),
      semanticLabel: label,
      excludeChildSemantics: true,
      borderRadius: BorderRadius.circular(radius),
      pressScale: context.motion.pressScaleSubtle,
      minSize: Size.zero,
      builder: (context, state) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: ColoredBox(
        color: hasPhoto ? at.felt : tone.paper,
        child: Stack(
          fit: StackFit.expand,
          children: [
            face,
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: Row(
                children: [
                  _DatePlate(date: entry.when, onPhoto: onPhoto),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AtType.small.copyWith(
                        color: ink,
                        fontWeight: FontWeight.w700,
                        height: 18 / 14,
                        shadows: onPhoto
                            ? const [
                                Shadow(color: Color(0x99000000), blurRadius: 6),
                              ]
                            : null,
                      ),
                      textScaler: MediaQuery.textScalerOf(context)
                          .clamp(maxScaleFactor: 1.2),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

/// The words on a memory's tile: its title, else the first words of its
/// story, else its kind.
String plateTitle(BuildContext context, Memory m) {
  final title = m.title.trim();
  if (title.isNotEmpty) return title;
  final words = (m.body ?? '').trim().split(RegExp(r'\s+'));
  if (words.first.isNotEmpty) {
    return words.length > 5 ? '${words.take(5).join(' ')}…' : words.join(' ');
  }
  return memoryCategoryName(context.l10n, m.category);
}

/// The day over the month on a small dark plate (a plate of ink on a tile
/// without a photo).
class _DatePlate extends StatelessWidget {
  const _DatePlate({required this.date, required this.onPhoto});

  final DateTime date;
  final bool onPhoto;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final fg = onPhoto ? Colors.white : at.ink;
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2);
    return Container(
      width: 44,
      padding: const EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(
        color: onPhoto ? const Color(0xB31A1033) : at.ink.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: (onPhoto ? Colors.white : at.ink).withValues(alpha: .16),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            DateFormat('d', locale).format(date),
            maxLines: 1,
            style: AtType.rowTitle.copyWith(
              color: fg,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              height: 1.05,
            ),
            textScaler: scaler,
          ),
          Text(
            DateFormat('MMM', locale).format(date),
            maxLines: 1,
            style: AtType.cap.copyWith(
              color: fg.withValues(alpha: .86),
              fontSize: 12,
              height: 1.1,
            ),
            textScaler: scaler,
          ),
        ],
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(6, 3, 8, 3),
    decoration: BoxDecoration(
      color: const Color(0x8C120408),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const AtIcon(AtIcons.image, size: 12, color: Color(0xFFFFEFE4)),
        const SizedBox(width: 4),
        Text(
          '$count',
          style: AtType.cap.copyWith(
            color: const Color(0xFFFFEFE4),
            fontSize: 11,
            height: 14 / 11,
          ),
          textScaler: TextScaler.noScaling,
        ),
      ],
    ),
  );
}

/// The page's tiles by year, newest first: the year as a quiet header, then
/// its tiles two across (three and four on a wide window) with rounded
/// corners and a little canvas between them. Rows are built (and their photos signed and
/// decoded) only as they scroll into view.
class SliverHistoryPlates extends StatelessWidget {
  const SliverHistoryPlates({
    super.key,
    required this.entries,
    required this.partnerName,
    required this.onOpenMemory,
    required this.onOpenDay,
    this.side = 0,
  });

  final List<PlateEntry> entries;
  final String partnerName;
  final void Function(Memory memory) onOpenMemory;
  final void Function(HistoryDay day) onOpenDay;

  /// The inset of the year headers from the tiles' edge.
  final double side;

  /// The entries grouped by year, newest first (a day with a saved
  /// conversation comes before a memory of the same day).
  static List<(int, List<PlateEntry>)> byYear(List<PlateEntry> entries) {
    final sorted = [...entries]
      ..sort((a, b) {
        final byDay = DateUtils.dateOnly(b.when)
            .compareTo(DateUtils.dateOnly(a.when));
        if (byDay != 0) return byDay;
        return (a.day != null ? 0 : 1).compareTo(b.day != null ? 0 : 1);
      });
    final out = <(int, List<PlateEntry>)>[];
    for (final e in sorted) {
      if (out.isEmpty || out.last.$1 != e.when.year) {
        out.add((e.when.year, <PlateEntry>[]));
      }
      out.last.$2.add(e);
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final years = byYear(entries);
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.crossAxisExtent;
        final columns = w >= 900 ? 4 : (w >= 600 ? 3 : 2);
        return SliverMainAxisGroup(
          slivers: [
            for (final (year, list) in years) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(side, 22, side, 12),
                  child: Semantics(
                    header: true,
                    child: Text(
                      '$year',
                      style: AtType.lead.copyWith(
                        color: context.at.ivory2,
                        fontSize: 20,
                        height: 24 / 20,
                      ),
                    ),
                  ),
                ),
              ),
              SliverGrid.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: HistoryPlate.gap,
                  crossAxisSpacing: HistoryPlate.gap,
                ),
                itemCount: list.length,
                itemBuilder: (context, i) => HistoryPlate(
                  entry: list[i],
                  partnerName: partnerName,
                  onOpenMemory: onOpenMemory,
                  onOpenDay: onOpenDay,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
