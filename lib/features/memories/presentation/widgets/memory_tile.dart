import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../domain/memory.dart';
import '../memory_providers.dart';
import '../memory_visuals.dart';

/// A stored photo filling its box (cover crop), shown through a
/// short-lived signed URL. A soft wine shimmer stands in while the URL is
/// signed or the bytes arrive; a quiet glyph when it can't be shown.
/// Decorative: the surrounding control carries the semantics.
class MemoryPhotoImage extends ConsumerWidget {
  const MemoryPhotoImage({
    super.key,
    required this.path,
    this.fit = BoxFit.cover,
  });

  final String path;
  final BoxFit fit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = ref.watch(photoUrlProvider(path));
    final colors = context.colors;
    final placeholder = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.wine700, colors.wine800],
        ),
      ),
      child: const SizedBox.expand(),
    );
    final Widget child;
    if (url.value case final link?) {
      child = Image.network(
        link,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        gaplessPlayback: true,
        frameBuilder: (context, image, frame, sync) {
          if (sync) return image;
          return AnimatedOpacity(
            opacity: frame == null ? 0 : 1,
            duration: context.motion.base,
            curve: context.motion.curve,
            child: image,
          );
        },
        errorBuilder: (_, _, _) => _Missing(placeholder: placeholder),
      );
    } else if (url.hasError) {
      child = _Missing(placeholder: placeholder);
    } else {
      child = const Skeleton(
        child: SkeletonBox(height: double.infinity, radius: BorderRadius.zero),
      );
    }
    return ExcludeSemantics(
      child: Stack(fit: StackFit.expand, children: [placeholder, child]),
    );
  }
}

class _Missing extends StatelessWidget {
  const _Missing({required this.placeholder});

  final Widget placeholder;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      placeholder,
      Center(
        child: Icon(
          AtchaIcons.image,
          size: AtchaIcons.size,
          color: context.colors.textTertiary,
        ),
      ),
    ],
  );
}

/// How much a tile has room to say.
enum MemoryTileSize { small, medium, large }

/// One memory in a mosaic: its cover photo with an elegant caption, or a
/// typographic paper card when it has no photo. Fills the box it is given.
///
/// [hero] flies the cover (or the paper) to the detail page; leave it off
/// when the same memory may appear twice on one screen.
class MemoryTile extends ConsumerWidget {
  const MemoryTile({
    super.key,
    required this.memory,
    required this.onPressed,
    this.size = MemoryTileSize.medium,
    this.hero = true,
  });

  final Memory memory;
  final VoidCallback? onPressed;
  final MemoryTileSize size;
  final bool hero;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final author = memoryAuthorOf(context, ref, memory);
    final hasPhoto = memory.photos.isNotEmpty;
    final label = [
      memory.title,
      memoryDay(context, memory.happenedOn),
      memoryCategoryName(l10n, memory.category),
      author.label,
    ].join(', ');
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: label,
      excludeChildSemantics: true,
      pressScale: context.motion.pressScaleSubtle,
      haptic: AtchaHaptic.selection,
      builder: (context, _) => hasPhoto
          ? _PhotoTile(memory: memory, size: size, author: author, hero: hero)
          : _PaperTile(memory: memory, size: size, author: author, hero: hero),
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    required this.memory,
    required this.size,
    required this.author,
    required this.hero,
  });

  final Memory memory;
  final MemoryTileSize size;
  final MemoryAuthor author;
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final small = size == MemoryTileSize.small;
    final large = size == MemoryTileSize.large;
    final pad = small ? AtchaSpace.sm + AtchaSpace.xxs : AtchaSpace.md;
    Widget photo = MemoryPhotoImage(path: memory.photos.first.storagePath);
    if (hero) {
      photo = Hero(tag: memoryPhotoHeroTag(memory.id, 0), child: photo);
    }
    final meta = [
      memoryDay(context, memory.happenedOn, short: true),
      if (!small) ?memory.locationLabel,
    ].join('  ·  ');
    return ClipRRect(
      borderRadius: AtchaRadius.mdAll,
      child: Stack(
        fit: StackFit.expand,
        children: [
          photo,
          // A scrim only where the caption sits.
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.35, 1],
                colors: [
                  colors.wine950.withValues(alpha: 0),
                  colors.wine950.withValues(alpha: 0.82),
                ],
              ),
            ),
          ),
          PositionedDirectional(
            top: pad,
            start: pad,
            child: MemoryCategoryTag(
              category: memory.category,
              glass: true,
              iconOnly: !large,
            ),
          ),
          PositionedDirectional(
            top: pad,
            end: pad,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (large && memory.photos.length > 1) ...[
                  _CountPill(count: memory.photos.length),
                  const SizedBox(width: AtchaSpace.xs),
                ],
                Avatar(
                  initial: author.initial,
                  role: author.role,
                  image: author.image,
                  size: small ? 22 : 26,
                  gapColor: colors.wine950,
                ),
              ],
            ),
          ),
          PositionedDirectional(
            start: pad,
            end: pad,
            bottom: pad,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  memory.title,
                  maxLines: large ? 3 : 2,
                  overflow: TextOverflow.ellipsis,
                  style: (large ? type.title3 : type.headline).copyWith(
                    color: colors.textPrimary,
                    fontSize: small ? type.subhead.fontSize : null,
                    height: small ? type.subhead.height : null,
                  ),
                ),
                const SizedBox(height: AtchaSpace.xxs),
                Text(
                  meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type.caption.copyWith(color: colors.textSecondary),
                ),
              ],
            ),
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
  Widget build(BuildContext context) => GlassSurface(
    borderRadius: AtchaRadius.pillAll,
    blur: 12,
    padding: const EdgeInsets.symmetric(
      horizontal: AtchaSpace.sm,
      vertical: AtchaSpace.xs,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          AtchaIcons.gallery,
          size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
          color: context.colors.textPrimary,
        ),
        const SizedBox(width: AtchaSpace.xs),
        Text(
          '$count',
          style: context.type
              .tabular(context.type.caption)
              .copyWith(color: context.colors.textPrimary),
        ),
      ],
    ),
  );
}

/// A memory without photos: a small sheet of paper with its object, title,
/// a line of its story and the day.
class _PaperTile extends StatelessWidget {
  const _PaperTile({
    required this.memory,
    required this.size,
    required this.author,
    required this.hero,
  });

  final Memory memory;
  final MemoryTileSize size;
  final MemoryAuthor author;
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final small = size == MemoryTileSize.small;
    final large = size == MemoryTileSize.large;
    final pad = small ? AtchaSpace.md : AtchaSpace.lg;
    Widget card = PaperCard(
      padding: EdgeInsets.zero,
      borderRadius: AtchaRadius.mdAll,
      child: LayoutBuilder(
        builder: (context, box) {
          final type = context.type;
          final scaler = MediaQuery.textScalerOf(context);
          final objectSize = math.min(box.maxWidth * 0.42, large ? 96.0 : 72.0);
          double lineOf(TextStyle st) =>
              scaler.scale(st.fontSize!) * (st.height ?? 1.2);
          final titleStyle =
              (large
                      ? type.title2
                      : small
                      ? type.subhead.copyWith(
                          fontWeight: type.headline.fontWeight,
                        )
                      : type.headline)
                  .copyWith(color: context.ink);
          final bodyStyle = type.subhead.copyWith(color: context.inkSecondary);
          // What fits: the tag (not on small tiles), the date row, then as
          // many title lines as there is room for, then the story.
          final tagHeight = small ? 0.0 : lineOf(type.caption) + AtchaSpace.sm;
          final footer =
              math.max(lineOf(type.caption), small ? 20.0 : 24.0) +
              AtchaSpace.sm;
          var room = box.maxHeight - pad * 2 - tagHeight - footer;
          final titleLines = (room / lineOf(titleStyle)).floor().clamp(
            1,
            small ? 3 : 4,
          );
          room -= titleLines * lineOf(titleStyle) + AtchaSpace.xs;
          final bodyLines = memory.body == null
              ? 0
              : (room / lineOf(bodyStyle)).floor().clamp(0, large ? 4 : 2);
          return Stack(
            children: [
              PositionedDirectional(
                top: -objectSize * 0.14,
                end: -objectSize * 0.14,
                child: ArtObject(
                  memoryCategoryObject(memory.category),
                  size: objectSize,
                  glowColor: context.colors.roseLight,
                  tilt: 8,
                ),
              ),
              Padding(
                padding: EdgeInsets.all(pad),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!small) MemoryCategoryTag(category: memory.category),
                    const Spacer(),
                    Text(
                      memory.title,
                      maxLines: titleLines,
                      overflow: TextOverflow.ellipsis,
                      style: titleStyle,
                    ),
                    if (bodyLines > 0) ...[
                      const SizedBox(height: AtchaSpace.xs),
                      Text(
                        memory.body!,
                        maxLines: bodyLines,
                        overflow: TextOverflow.ellipsis,
                        style: bodyStyle,
                      ),
                    ],
                    const SizedBox(height: AtchaSpace.sm),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            memoryDay(context, memory.happenedOn, short: small),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: type.caption.copyWith(
                              color: context.inkTertiary,
                            ),
                          ),
                        ),
                        Avatar(
                          initial: author.initial,
                          role: author.role,
                          image: author.image,
                          size: small ? 20 : 24,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
    if (hero) {
      card = Hero(
        tag: memoryPaperHeroTag(memory.id),
        flightShuttleBuilder: paperHeroShuttle,
        child: card,
      );
    }
    return card;
  }
}

/// The paper in flight between a tile and the detail page: blank paper
/// that grows, so neither layout is squeezed on the way.
Widget paperHeroShuttle(
  BuildContext flightContext,
  Animation<double> animation,
  HeroFlightDirection direction,
  BuildContext fromContext,
  BuildContext toContext,
) => const PaperCard(
  padding: EdgeInsets.zero,
  borderRadius: AtchaRadius.mdAll,
  child: SizedBox.expand(),
);

/// Fades the bottom of [child] to nothing, so a full-bleed photo melts
/// into the page instead of ending on an edge.
class MemoryPhotoFade extends StatelessWidget {
  const MemoryPhotoFade({super.key, required this.child, this.from = 0.6});

  final Widget child;

  /// Where the fade starts, as a fraction of the height.
  final double from;

  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: (rect) => LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: [0, from, 1],
      colors: const [Colors.white, Colors.white, Colors.transparent],
    ).createShader(rect),
    child: child,
  );
}
