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

/// "Albümler": one row of pills over the archive. "Hepsi" shows everything,
/// an album narrows the archive to its memories.
class MemoryAlbumsShelf extends StatelessWidget {
  const MemoryAlbumsShelf({
    super.key,
    required this.albums,
    required this.counts,
    required this.selected,
    required this.onSelect,
    this.trailing,
  });

  /// A round action at the end of the row (the add button).
  final Widget? trailing;

  final List<MemoryAlbum> albums;
  final Map<MemoryAlbum, int> counts;
  final MemoryAlbum? selected;
  final ValueChanged<MemoryAlbum?> onSelect;

  @override
  Widget build(BuildContext c) => Row(
    children: [
      Expanded(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.xs),
          child: Row(
            children: [
              if (albums.isNotEmpty) ...[
                AtchaChip(
                  label: c.l10n.albumAll,
                  selected: selected == null,
                  onPressed: () => onSelect(null),
                ),
                for (final album in albums) ...[
                  const SizedBox(width: AtchaSpace.sm),
                  AtchaChip(
                    label: albumLabel(c, album),
                    count: counts[album],
                    selected: selected == album,
                    onPressed: () => onSelect(selected == album ? null : album),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
      if (trailing != null) ...[
        const SizedBox(width: AtchaSpace.sm),
        trailing!,
        const SizedBox(width: AtchaSpace.xs),
      ],
    ],
  );
}

/// The anniversary week: a quiet card that opens the year just completed.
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
  Widget build(BuildContext c) => PaperCard(
    padding: const EdgeInsets.all(AtchaSpace.lg),
    child: Builder(
      builder: (p) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            p.l10n.rewindTitle(years),
            style: p.type.title3.copyWith(color: p.ink),
          ),
          const SizedBox(height: AtchaSpace.xs),
          Text(
            p.l10n.rewindBody(count),
            style: p.type.body.copyWith(color: p.inkSecondary),
          ),
          const SizedBox(height: AtchaSpace.md),
          count > 0
              ? AtchaButton.secondary(
                  label: p.l10n.rewindAction,
                  onPressed: onRewind,
                )
              : AtchaButton.secondary(
                  label: p.l10n.memoriesAdd,
                  onPressed: onAdd,
                ),
        ],
      ),
    ),
  );
}
