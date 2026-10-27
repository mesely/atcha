import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../design/design.dart';
import '../../data/history_repository.dart';
import '../../domain/memory.dart';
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

/// The board's tilts, one per plate in the order the plates are laid out.
const List<double> _tilts = [-1.5, 1.2, -1, 0, 1.4, -1.2];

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

/// One plate of the Geçmiş page (the board's `photo()`): a tilted paper in a
/// rounded frame with its own colour, the memory's object in the middle (or
/// its photo, filling the frame) and the date at the bottom left.
class HistoryPlate extends StatelessWidget {
  const HistoryPlate({
    super.key,
    required this.entry,
    required this.width,
    required this.height,
    required this.tilt,
    required this.partnerName,
    required this.onOpenMemory,
    required this.onOpenDay,
  });

  final PlateEntry entry;
  final double width;
  final double height;

  /// Degrees.
  final double tilt;
  final String partnerName;
  final void Function(Memory memory) onOpenMemory;
  final void Function(HistoryDay day) onOpenDay;

  static const double radius = 14;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final memory = entry.memory;
    final chip = DateFormat('d MMM', locale).format(entry.when);
    final long = DateFormat.yMMMMd(locale).format(entry.when);
    final label = memory != null
        ? l10n.memoriesTileLabel(memory.title, long)
        : '${l10n.historyLearnedAbout(partnerName)}: '
              '${entry.day!.learned!.text}';
    final at = context.at;
    final hasPhoto = memory != null && memory.photos.isNotEmpty;
    final (object, hue) = memory != null
        ? plateObjectFor(memory)
        : ('cards', AtHue.lav);
    final tone = at.hue(hue);

    Widget face;
    if (hasPhoto) {
      face = _PhotoFace(memory: memory, chip: chip);
    } else if (memory != null) {
      face = Stack(
        children: [
          Center(
            child: AtObject(object, hue, size: math.min(width, height) * .55),
          ),
          _DateChip(chip, color: at.ink2),
        ],
      );
    } else {
      face = _LearnedFace(
        learned: entry.day!.learned!,
        chip: chip,
        height: height,
      );
    }

    return Transform.rotate(
      angle: tilt * math.pi / 180,
      child: AtchaPressable(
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
        builder: (context, state) => SizedBox(
          width: width,
          height: height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: hasPhoto ? at.paper : tone.paper,
              borderRadius: BorderRadius.circular(radius),
              boxShadow: const [
                BoxShadow(color: Color(0x4D14020A), offset: Offset(0, 2)),
                BoxShadow(
                  color: Color(0x99000000),
                  offset: Offset(0, 12),
                  blurRadius: 14,
                  spreadRadius: -10,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(radius),
              child: face,
            ),
          ),
        ),
      ),
    );
  }
}

class _DateChip extends StatelessWidget {
  const _DateChip(this.text, {required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Positioned(
    left: 10,
    bottom: 8,
    child: Text(
      text,
      maxLines: 1,
      style: AtType.cap.copyWith(color: color),
      textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
    ),
  );
}

/// A memory with a photo: the picture sits in the paper frame, the date on a
/// soft shade at its foot.
class _PhotoFace extends StatelessWidget {
  const _PhotoFace({required this.memory, required this.chip});

  final Memory memory;
  final String chip;

  @override
  Widget build(BuildContext context) {
    final cover = memory.photos.first;
    return Padding(
      padding: const EdgeInsets.all(4),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(HistoryPlate.radius - 4),
        child: Stack(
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
                    end: Alignment.center,
                    colors: [Color(0xA6120408), Color(0x00120408)],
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
            _DateChip(chip, color: const Color(0xFFFFEFE4)),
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

/// A day on which one of you saved a conversation: what your partner told
/// you, as a line on the plate.
class _LearnedFace extends StatelessWidget {
  const _LearnedFace({
    required this.learned,
    required this.chip,
    required this.height,
  });

  final HistoryLearned learned;
  final String chip;
  final double height;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final lines = math.max(1, ((height - 58) / 18).floor());
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AtIcon(AtIcons.quote, size: 16, color: at.ink2),
              const SizedBox(height: 4),
              Expanded(
                child: Text(
                  learned.text,
                  maxLines: lines,
                  overflow: TextOverflow.ellipsis,
                  style: AtType.lead.copyWith(
                    fontSize: 14,
                    height: 18 / 14,
                    fontStyle: FontStyle.italic,
                    color: at.ink,
                  ),
                  textScaler: MediaQuery.textScalerOf(context)
                      .clamp(maxScaleFactor: 1.3),
                ),
              ),
            ],
          ),
        ),
        _DateChip(chip, color: at.ink2),
      ],
    );
  }
}

// ───────────────────────────── layout ─────────────────────────────

sealed class _Row {
  const _Row();
}

class _MonthRow extends _Row {
  const _MonthRow(this.month, {required this.first});

  final DateTime month;
  final bool first;
}

/// One big plate beside two stacked ones (the board's October).
class _TrioRow extends _Row {
  const _TrioRow(
    this.big,
    this.a,
    this.b,
    this.tilt0, {
    required this.mirrored,
  });

  final PlateEntry big;
  final PlateEntry a;
  final PlateEntry b;
  final int tilt0;
  final bool mirrored;
}

/// Three equal plates in a row (the board's September).
class _ThreeRow extends _Row {
  const _ThreeRow(this.items, this.tilt0);

  final List<PlateEntry> items;
  final int tilt0;
}

class _TwoRow extends _Row {
  const _TwoRow(this.items, this.tilt0);

  final List<PlateEntry> items;
  final int tilt0;
}

class _OneRow extends _Row {
  const _OneRow(this.item, this.tilt0);

  final PlateEntry item;
  final int tilt0;
}

/// The page's plates by month, newest first: the layout the board draws
/// (month eyebrow, then a big plate beside two small ones, or three in a
/// row, alternating). A month's remainder pairs up, or stands alone wide.
List<Object> _rows(List<PlateEntry> entries) {
  final sorted = [...entries]
    ..sort((a, b) {
      final byDay = DateUtils.dateOnly(b.when)
          .compareTo(DateUtils.dateOnly(a.when));
      if (byDay != 0) return byDay;
      return (a.day != null ? 0 : 1).compareTo(b.day != null ? 0 : 1);
    });
  final rows = <Object>[];
  var pattern = 0;
  var tilt = 0;
  DateTime? month;
  var queue = <PlateEntry>[];

  void flush() {
    while (queue.isNotEmpty) {
      if (queue.length >= 3) {
        final take = queue.take(3).toList();
        queue = queue.sublist(3);
        if (pattern.isEven) {
          rows.add(
            _TrioRow(
              take[0],
              take[1],
              take[2],
              tilt,
              mirrored: pattern % 4 == 2,
            ),
          );
        } else {
          rows.add(_ThreeRow(take, tilt));
        }
        pattern++;
        tilt += 3;
      } else if (queue.length == 2) {
        rows.add(_TwoRow(queue, tilt));
        queue = [];
        tilt += 2;
      } else {
        rows.add(_OneRow(queue.single, tilt));
        queue = [];
        tilt += 1;
      }
    }
  }

  for (final e in sorted) {
    final m = DateTime(e.when.year, e.when.month);
    if (month != m) {
      flush();
      month = m;
      rows.add(_MonthRow(m, first: rows.isEmpty));
    }
    queue.add(e);
  }
  flush();
  return rows;
}

/// The plates as a lazy sliver: rows are built (and their photos signed and
/// decoded) only as they scroll into view.
class SliverHistoryPlates extends StatelessWidget {
  const SliverHistoryPlates({
    super.key,
    required this.entries,
    required this.partnerName,
    required this.onOpenMemory,
    required this.onOpenDay,
  });

  final List<PlateEntry> entries;
  final String partnerName;
  final void Function(Memory memory) onOpenMemory;
  final void Function(HistoryDay day) onOpenDay;

  static const double _gap = 12;

  @override
  Widget build(BuildContext context) {
    final rows = _rows(entries);
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.crossAxisExtent;
        return SliverList.builder(
          itemCount: rows.length,
          itemBuilder: (context, i) => _build(context, rows[i] as _Row, w),
        );
      },
    );
  }

  Widget _plate(PlateEntry e, double w, double h, int tilt) => HistoryPlate(
    entry: e,
    width: w,
    height: h,
    tilt: _tilts[tilt % _tilts.length],
    partnerName: partnerName,
    onOpenMemory: onOpenMemory,
    onOpenDay: onOpenDay,
  );

  Widget _build(BuildContext context, _Row row, double width) {
    switch (row) {
      case _MonthRow():
        final locale = Localizations.localeOf(context).toLanguageTag();
        return Padding(
          padding: EdgeInsets.only(top: row.first ? 0 : 20, bottom: _gap),
          child: Semantics(
            header: true,
            child: AtEyebrow(DateFormat('MMMM yyyy', locale).format(row.month)),
          ),
        );
      case _TrioRow():
        final col = (width - _gap) / 2;
        final small = math.min(col * .536, 150.0);
        final big = small * 2 + _gap;
        final bigPlate = _plate(row.big, col, big, row.tilt0);
        final stack = Column(
          children: [
            _plate(row.a, col, small, row.tilt0 + 1),
            const SizedBox(height: _gap),
            _plate(row.b, col, small, row.tilt0 + 2),
          ],
        );
        return Padding(
          padding: const EdgeInsets.only(bottom: _gap),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: row.mirrored
                ? [stack, const SizedBox(width: _gap), bigPlate]
                : [bigPlate, const SizedBox(width: _gap), stack],
          ),
        );
      case _ThreeRow():
        final w = (width - _gap * 2) / 3;
        final h = math.min(w * 1.073, 160);
        return Padding(
          padding: const EdgeInsets.only(bottom: _gap),
          child: Row(
            children: [
              for (final (i, e) in row.items.indexed) ...[
                if (i > 0) const SizedBox(width: _gap),
                _plate(e, w, h.toDouble(), row.tilt0 + i),
              ],
            ],
          ),
        );
      case _TwoRow():
        final w = (width - _gap) / 2;
        final h = math.min(w * .9, 170);
        return Padding(
          padding: const EdgeInsets.only(bottom: _gap),
          child: Row(
            children: [
              for (final (i, e) in row.items.indexed) ...[
                if (i > 0) const SizedBox(width: _gap),
                _plate(e, w, h.toDouble(), row.tilt0 + i),
              ],
            ],
          ),
        );
      case _OneRow():
        final h = math.min(width * .42, 190);
        return Padding(
          padding: const EdgeInsets.only(bottom: _gap),
          child: _plate(row.item, width, h.toDouble(), row.tilt0),
        );
    }
  }
}
