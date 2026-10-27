import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../domain/memory.dart';
import '../../domain/memory_albums.dart';

String albumLabel(BuildContext c, MemoryAlbum album) {
  final l = c.l10n;
  if (album.year != null) {
    return album.year == 1 ? l.albumFirstYear : l.albumYear(album.year!);
  }
  return switch (album.category!) {
    MemoryCategory.trip => l.albumTrips,
    MemoryCategory.date => l.albumDates,
    MemoryCategory.home => l.albumHome,
    MemoryCategory.milestone => l.albumMilestones,
    MemoryCategory.moment || MemoryCategory.other => l.albumEveryday,
  };
}

/// "Albümler": one row of chips over the archive. "Hepsi" shows everything,
/// an album narrows the archive to its memories.
class MemoryAlbumsShelf extends StatelessWidget {
  const MemoryAlbumsShelf({
    super.key,
    required this.albums,
    required this.counts,
    required this.selected,
    required this.onSelect,
  });

  final List<MemoryAlbum> albums;
  final Map<MemoryAlbum, int> counts;
  final MemoryAlbum? selected;
  final ValueChanged<MemoryAlbum?> onSelect;

  @override
  Widget build(BuildContext c) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    clipBehavior: Clip.none,
    child: Row(
      children: [
        if (albums.isNotEmpty) ...[
          AtChip(
            c.l10n.albumAll,
            on: selected == null,
            hue: AtHue.kraft,
            onPressed: () => onSelect(null),
          ),
          for (final album in albums) ...[
            const SizedBox(width: 8),
            AtChip(
              '${albumLabel(c, album)} · ${counts[album] ?? 0}',
              on: selected == album,
              hue: AtHue.kraft,
              onPressed: () => onSelect(selected == album ? null : album),
            ),
          ],
        ],
      ],
    ),
  );
}

/// The anniversary week: a quiet taped paper that opens the year just
/// completed.
class AnniversaryRewindCard extends StatelessWidget {
  const AnniversaryRewindCard({
    super.key,
    required this.years,
    required this.count,
    required this.onRewind,
    required this.onAdd,
  });

  final int years;

  /// Memories in the year just completed.
  final int count;
  final VoidCallback onRewind;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext c) {
    final at = c.at;
    return AtPaper(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      tapes: const [AtTapeSpec(AtHue.nar, left: 24, tilt: -4)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            c.l10n.rewindTitle(years),
            style: AtType.lead.copyWith(color: at.ink),
          ),
          const SizedBox(height: 4),
          Text(
            c.l10n.rewindBody(count),
            style: AtType.small.copyWith(color: at.ink2),
          ),
          const SizedBox(height: 14),
          AtButton(
            label: count > 0 ? c.l10n.rewindAction : c.l10n.memoriesAdd,
            small: true,
            expand: false,
            onPressed: count > 0 ? onRewind : onAdd,
          ),
        ],
      ),
    );
  }
}
