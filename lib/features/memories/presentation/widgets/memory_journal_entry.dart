import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../design/design.dart';
import '../../domain/memory.dart';
import 'memory_cover.dart';

/// One memory in the two-column gallery, photo first and edge to edge: the
/// picture fills the tile, a soft scrim holds a small date badge (the day in
/// large figures over the month) and the title in white, as in a camera
/// roll. A memory without a photo shows its words on a paper tile with the
/// same badge. The list owns laziness; the photo decodes at the tile's width.
class MemoryGridTile extends StatelessWidget {
  const MemoryGridTile({super.key, required this.memory, required this.onOpen});

  final Memory memory;
  final VoidCallback onOpen;

  static const double photoAspect = 0.86;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final type = context.type;
    final date = DateFormat.MMMMd(locale).format(memory.happenedOn);
    const radius = BorderRadius.all(Radius.circular(5));
    final more = memory.photos.length - 1;
    return AtchaPressable(
      onPressed: onOpen,
      semanticLabel: context.l10n.memoriesTileLabel(memory.title, date),
      excludeChildSemantics: true,
      borderRadius: radius,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => AspectRatio(
        aspectRatio: photoAspect,
        child: ClipRRect(
          borderRadius: radius,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (memory.photos.isEmpty)
                _Words(memory: memory)
              else
                Hero(
                  tag: memoryPhotoHeroTag(memory.photos.first.id),
                  child: MemoryCoverImage(
                    path: memory.photos.first.storagePath,
                  ),
                ),
              // The scrim under the words: dark enough for white type on any
              // photo, gone by the middle of the tile.
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.center,
                      colors: [Color(0xC4120408), Color(0x00120408)],
                    ),
                  ),
                ),
              ),
              if (more > 0)
                Positioned(right: 8, top: 8, child: _Count(count: more + 1)),
              Positioned(
                left: 8,
                right: 8,
                bottom: 8,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _DateBadge(date: memory.happenedOn, locale: locale),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        memory.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: type.subhead.copyWith(
                          color: const Color(0xFFFFFFFF),
                          fontWeight: FontWeight.w600,
                          height: 1.15,
                          shadows: const [
                            Shadow(blurRadius: 6, color: Color(0x99000000)),
                          ],
                        ),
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

/// The day in large figures over the month, on a small dark glass plate.
class _DateBadge extends StatelessWidget {
  const _DateBadge({required this.date, required this.locale});

  final DateTime date;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Container(
      width: 40,
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0x73000000),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0x38FFFFFF)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${date.day}',
            style: type.headline.copyWith(
              color: const Color(0xFFFFFFFF),
              fontWeight: FontWeight.w700,
              height: 1,
            ),
            textScaler: TextScaler.noScaling,
          ),
          const SizedBox(height: 2),
          Text(
            DateFormat.MMM(locale).format(date),
            maxLines: 1,
            style: type.caption.copyWith(
              color: const Color(0xFFFFFFFF),
              fontSize: 10.5,
              height: 1,
            ),
            textScaler: TextScaler.noScaling,
          ),
        ],
      ),
    );
  }
}

/// A memory kept in words: its caption on a deep rose tile, in the serif voice.
class _Words extends StatelessWidget {
  const _Words({required this.memory});

  final Memory memory;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final body = memory.body?.trim();
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.tones.inkTop, colors.tones.inkBottom],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 64),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(AtchaIcons.quote, size: 18, color: colors.rose),
            const SizedBox(height: 8),
            Expanded(
              child: Text(
                body == null || body.isEmpty ? memory.title : body,
                overflow: TextOverflow.fade,
                style: context.type.moment.copyWith(
                  fontSize: 16,
                  height: 22 / 16,
                  color: const Color(0xFFFFF3EF),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: const BoxDecoration(
        color: Color(0x8C000000),
        borderRadius: AtchaRadius.pillAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(AtchaIcons.gallery, size: 12, color: Color(0xFFFFFFFF)),
          const SizedBox(width: 4),
          Text(
            '$count',
            style: context.type.caption.copyWith(
              color: const Color(0xFFFFFFFF),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
