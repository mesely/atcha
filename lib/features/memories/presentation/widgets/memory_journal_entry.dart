import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../design/design.dart';
import '../../domain/memory.dart';
import 'memory_cover.dart';

/// One memory in the two-column gallery: its photo first (portrait, so two
/// fit side by side and still read large), then the date and the title.
/// A memory without a photo shows its words on a soft tile instead.
/// The list owns laziness; the photo decodes at the tile's own width.
class MemoryGridTile extends StatelessWidget {
  const MemoryGridTile({super.key, required this.memory, required this.onOpen});

  final Memory memory;
  final VoidCallback onOpen;

  static const double photoAspect = 0.82;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final colors = context.colors;
    final type = context.type;
    final date = DateFormat.MMMMd(locale).format(memory.happenedOn);
    const radius = BorderRadius.all(Radius.circular(16));
    final more = memory.photos.length - 1;
    return AtchaPressable(
      onPressed: onOpen,
      semanticLabel: context.l10n.memoriesTileLabel(memory.title, date),
      excludeChildSemantics: true,
      borderRadius: radius,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: photoAspect,
            child: ClipRRect(
              borderRadius: radius,
              child: memory.photos.isEmpty
                  ? _Words(memory: memory)
                  : Stack(
                      fit: StackFit.expand,
                      children: [
                        Hero(
                          tag: memoryPhotoHeroTag(memory.photos.first.id),
                          child: MemoryCoverImage(
                            path: memory.photos.first.storagePath,
                          ),
                        ),
                        if (more > 0)
                          Positioned(
                            right: 8,
                            top: 8,
                            child: _Count(count: more + 1),
                          ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            [date, ?memory.locationLabel].join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: type.caption.copyWith(color: colors.textTertiary),
          ),
          const SizedBox(height: 2),
          Text(
            memory.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: type.subhead.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// A memory kept in words: its caption on a warm tile, in the serif voice.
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
          colors: [colors.paperHighlight, colors.paper],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(AtchaIcons.quote, size: 18, color: colors.partnerOnPaper),
            const SizedBox(height: 8),
            Expanded(
              child: Text(
                body == null || body.isEmpty ? memory.title : body,
                overflow: TextOverflow.fade,
                style: context.type.moment.copyWith(
                  fontSize: 16,
                  height: 22 / 16,
                  color: colors.onPaper,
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
