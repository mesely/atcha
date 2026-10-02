import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../domain/memory.dart';
import 'memory_providers.dart';
import 'memory_visuals.dart';
import 'widgets/memory_mosaic.dart';
import 'widgets/memory_tile.dart';

/// The memories gallery: an editorial photo journal. The most recent
/// memory with a photo opens the page full-bleed; the rest follow month by
/// month as a mosaic of tall, wide and paired tiles. Memories without a
/// photo are typographic paper cards. Columns grow with the screen.
class MemoriesScreen extends ConsumerStatefulWidget {
  const MemoriesScreen({super.key});

  @override
  ConsumerState<MemoriesScreen> createState() => _MemoriesScreenState();
}

class _MemoriesScreenState extends ConsumerState<MemoriesScreen> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _open(Memory m) => context.push(Routes.memory(m.id));

  void _add() => context.push(Routes.newMemory);

  Future<void> _refresh() async {
    ref.invalidate(memoriesProvider);
    await ref
        .read(memoriesProvider.future)
        .catchError((Object _) => const <Memory>[]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(memoriesProvider);
    final memories = async.value;
    final size = MediaQuery.sizeOf(context);
    final top = MediaQuery.paddingOf(context).top;

    final featured = memories?.firstWhereOrNull((m) => m.photos.isNotEmpty);
    final heroHeight = math.min(size.width * 1.12, size.height * 0.64);
    final rest = [
      for (final m in memories ?? const <Memory>[])
        if (m.id != featured?.id) m,
    ];

    final slivers = <Widget>[];
    if (memories == null) {
      if (async.hasError && !async.isLoading) {
        slivers.add(
          _Column(
            top: top,
            children: [
              _PageTitle(title: l10n.memoriesTitle),
              const SizedBox(height: AtchaSpace.x2l),
              ErrorState(
                title: l10n.memoriesLoadErrorTitle,
                message: mapError(async.error!).message(l10n),
                onRetry: () => ref.invalidate(memoriesProvider),
              ),
            ],
          ),
        );
      } else {
        slivers.add(_GallerySkeleton(heroHeight: heroHeight));
      }
    } else if (memories.isEmpty) {
      slivers.add(
        _Column(
          top: top,
          children: [
            _PageTitle(title: l10n.memoriesTitle),
            const SizedBox(height: AtchaSpace.x3l),
            EmptyState(
              art: const AtchaScene(
                AtchaIllustration.emptyMemories,
                width: 260,
              ),
              title: l10n.memoriesEmptyTitle,
              message: l10n.memoriesEmptyMessage,
              actionLabel: l10n.memoriesEmptyAction,
              onAction: _add,
              primaryAction: true,
              centered: true,
            ).atchaEntrance(),
          ],
        ),
      );
    } else {
      if (featured != null) {
        slivers.add(
          SliverToBoxAdapter(
            child: _FeaturedHero(
              memory: featured,
              height: heroHeight + top,
              onPressed: () => _open(featured),
            ),
          ),
        );
      } else {
        slivers.add(
          _Column(
            top: top,
            children: [_PageTitle(title: l10n.memoriesTitle)],
          ),
        );
      }
      slivers.add(
        SliverToBoxAdapter(
          child: _Summary(memories: memories, featured: featured != null),
        ),
      );
      for (final (i, chapter) in memoryChapters(rest).indexed) {
        slivers.add(
          SliverToBoxAdapter(
            child: _MonthSection(
              chapter: chapter,
              onOpen: _open,
            ).atchaEntrance(index: math.min(i, 3)),
          ),
        );
      }
      slivers.add(
        SliverToBoxAdapter(
          child: SizedBox(
            height:
                AtchaSpace.x5l +
                AtchaSpace.x3l +
                MediaQuery.paddingOf(context).bottom,
          ),
        ),
      );
    }

    final showAdd = memories != null && memories.isNotEmpty;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          AtchaRefresh(
            onRefresh: _refresh,
            edgeOffset: top,
            child: CustomScrollView(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: slivers,
            ),
          ),
          _TopBar(
            controller: _scroll,
            title: l10n.memoriesTitle,
            // The bar's title appears once the hero has scrolled away.
            revealAt: featured != null ? heroHeight - AtchaSpace.x4l : 0,
          ),
          if (showAdd)
            PositionedDirectional(
              start: 0,
              end: 0,
              bottom: MediaQuery.paddingOf(context).bottom + AtchaSpace.lg,
              child: Center(
                child: AtchaPillButton(
                  label: l10n.usAddMemory,
                  icon: AtchaIcons.addPhoto,
                  onPressed: _add,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A stretch of the chronology under one header: one month, or a few
/// quiet months together so no section is a lone tile.
class MemoryChapter {
  MemoryChapter(this.newest, this.oldest, this.memories);

  /// First days of the newest and the oldest month in it.
  final DateTime newest;
  DateTime oldest;
  final List<Memory> memories;
}

/// Groups [memories] (newest first) by month, merging consecutive months
/// until a chapter holds at least [minPerChapter] memories (the last one
/// may hold fewer).
List<MemoryChapter> memoryChapters(
  List<Memory> memories, {
  int minPerChapter = 3,
}) {
  final chapters = <MemoryChapter>[];
  for (final m in memories) {
    final month = DateTime(m.happenedOn.year, m.happenedOn.month);
    final last = chapters.isEmpty ? null : chapters.last;
    if (last != null &&
        (last.oldest == month || last.memories.length < minPerChapter)) {
      last
        ..memories.add(m)
        ..oldest = month;
    } else {
      chapters.add(MemoryChapter(month, month, [m]));
    }
  }
  // A lone memory at the very end joins the chapter before it.
  if (chapters.length > 1 && chapters.last.memories.length == 1) {
    final lone = chapters.removeLast();
    chapters.last
      ..memories.add(lone.memories.single)
      ..oldest = lone.oldest;
  }
  return chapters;
}

extension<T> on List<T> {
  T? firstWhereOrNull(bool Function(T) test) {
    for (final e in this) {
      if (test(e)) return e;
    }
    return null;
  }
}

/// A sliver column centred at the hub width, below the top bar.
class _Column extends StatelessWidget {
  const _Column({required this.top, required this.children});

  final double top;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: EdgeInsets.fromLTRB(
      AtchaSpace.gutter,
      top + AtchaSpace.topBarHeight + AtchaSpace.sm,
      AtchaSpace.gutter,
      AtchaSpace.x3l,
    ),
    sliver: SliverToBoxAdapter(
      child: AtchaCenteredColumn.hub(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    ),
  );
}

class _PageTitle extends StatelessWidget {
  const _PageTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      title,
      style: context.type.title1.copyWith(color: context.colors.textPrimary),
      textScaler: AtchaType.displayScaler(context),
    ),
  );
}

/// Glass back circle, and a glass bar with the title once the hero is gone.
class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.controller,
    required this.title,
    required this.revealAt,
  });

  final ScrollController controller;
  final String title;
  final double revealAt;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final offset = controller.hasClients ? controller.offset : 0.0;
        final t = ((offset - revealAt) / AtchaSpace.x3l).clamp(0.0, 1.0);
        return SizedBox(
          height: top + AtchaSpace.topBarHeight,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (t > 0)
                Opacity(
                  opacity: t,
                  child: const GlassBar(
                    edge: GlassEdge.bottom,
                    child: SizedBox.expand(),
                  ),
                ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AtchaSpace.md,
                  top + AtchaSpace.xs,
                  AtchaSpace.md,
                  AtchaSpace.xs,
                ),
                child: Row(
                  children: [
                    const AtchaBackButton(),
                    Expanded(
                      child: t == 0
                          ? const SizedBox.shrink()
                          : Opacity(
                              opacity: t,
                              child: ExcludeSemantics(
                                excluding: t < 0.5,
                                child: Text(
                                  title,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.type.headline.copyWith(
                                    color: context.colors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                    ),
                    const SizedBox(width: AtchaSpace.minTarget),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The latest memory with a photo, full-bleed, its title set large over a
/// scrim that melts into the page.
class _FeaturedHero extends ConsumerWidget {
  const _FeaturedHero({
    required this.memory,
    required this.height,
    required this.onPressed,
  });

  final Memory memory;
  final double height;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final author = memoryAuthorOf(context, ref, memory);
    final meta = [
      memoryDay(context, memory.happenedOn),
      ?memory.locationLabel,
      if (memory.photos.length > 1)
        l10n.memoriesPhotoCount(memory.photos.length),
    ].join('  ·  ');
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: l10n.memoriesOpen(memory.title),
      excludeChildSemantics: true,
      borderRadius: BorderRadius.zero,
      pressScale: 1,
      haptic: AtchaHaptic.selection,
      builder: (context, _) => SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            MemoryPhotoFade(
              from: 0.55,
              child: Hero(
                tag: memoryPhotoHeroTag(memory.id, 0),
                child: MemoryPhotoImage(path: memory.photos.first.storagePath),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0, 0.22, 0.45, 0.82, 1],
                  colors: [
                    colors.wine950.withValues(alpha: 0.55),
                    colors.wine950.withValues(alpha: 0),
                    colors.wine950.withValues(alpha: 0),
                    colors.wine950.withValues(alpha: 0.5),
                    colors.wine950.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: AtchaSpace.x2l,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AtchaSpace.gutter,
                ),
                child: AtchaCenteredColumn.hub(
                  padding: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          MemoryCategoryTag(
                            category: memory.category,
                            glass: true,
                          ),
                          const SizedBox(width: AtchaSpace.sm),
                          Text(
                            l10n.memoriesLatest,
                            style: type.caption.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AtchaSpace.md),
                      ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AtchaSpace.readable,
                        ),
                        child: Text(
                          memory.title,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: type.display.copyWith(
                            color: colors.textPrimary,
                          ),
                          textScaler: AtchaType.displayScaler(context),
                        ),
                      ),
                      const SizedBox(height: AtchaSpace.sm),
                      Text(
                        meta,
                        style: type.callout.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AtchaSpace.md),
                      Row(
                        children: [
                          Avatar(
                            initial: author.initial,
                            role: author.role,
                            image: author.image,
                            size: 28,
                          ),
                          const SizedBox(width: AtchaSpace.sm),
                          Flexible(
                            child: Text(
                              author.label,
                              style: type.subhead.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "12 anı · 31 fotoğraf" under the hero.
class _Summary extends StatelessWidget {
  const _Summary({required this.memories, required this.featured});

  final List<Memory> memories;
  final bool featured;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final photos = memories.fold(0, (n, m) => n + m.photos.length);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AtchaSpace.gutter,
        featured ? 0 : AtchaSpace.sm,
        AtchaSpace.gutter,
        0,
      ),
      child: AtchaCenteredColumn.hub(
        padding: EdgeInsets.zero,
        child: Text(
          [
            l10n.memoriesCount(memories.length),
            if (photos > 0) l10n.memoriesPhotoCount(photos),
          ].join('  ·  '),
          style: context.type.subhead.copyWith(
            color: context.colors.textTertiary,
          ),
        ),
      ),
    );
  }
}

class _MonthSection extends StatelessWidget {
  const _MonthSection({required this.chapter, required this.onOpen});

  final MemoryChapter chapter;
  final void Function(Memory) onOpen;

  String _label(String locale) {
    final newest = chapter.newest;
    final oldest = chapter.oldest;
    if (newest == oldest) return DateFormat.yMMMM(locale).format(newest);
    final from = newest.year == oldest.year
        ? DateFormat.MMMM(locale).format(newest)
        : DateFormat.yMMMM(locale).format(newest);
    return '$from – ${DateFormat.yMMMM(locale).format(oldest)}';
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final type = context.type;
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AtchaSpace.gutter,
        AtchaSpace.x2l,
        AtchaSpace.gutter,
        0,
      ),
      child: AtchaCenteredColumn.hub(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      _label(locale),
                      style: type.title3.copyWith(color: colors.textPrimary),
                    ),
                  ),
                ),
                Text(
                  context.l10n.memoriesCount(chapter.memories.length),
                  style: type.caption.copyWith(color: colors.textTertiary),
                ),
              ],
            ),
            const SizedBox(height: AtchaSpace.md),
            MemoryMosaic(memories: chapter.memories, onOpen: onOpen),
          ],
        ),
      ),
    );
  }
}

class _GallerySkeleton extends StatelessWidget {
  const _GallerySkeleton({required this.heroHeight});

  final double heroHeight;

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
    child: Skeleton(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SkeletonBox(
            height: heroHeight + MediaQuery.paddingOf(context).top,
            radius: BorderRadius.zero,
          ),
          const Padding(
            padding: EdgeInsets.all(AtchaSpace.gutter),
            child: AtchaCenteredColumn.hub(
              padding: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SkeletonBox(width: 140, height: 22),
                  SizedBox(height: AtchaSpace.md),
                  SizedBox(
                    height: 240,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          flex: 2,
                          child: SkeletonBox(
                            height: double.infinity,
                            radius: AtchaRadius.mdAll,
                          ),
                        ),
                        SizedBox(width: MemoryMosaic.gap),
                        Expanded(
                          child: Column(
                            children: [
                              Expanded(
                                child: SkeletonBox(
                                  height: double.infinity,
                                  radius: AtchaRadius.mdAll,
                                ),
                              ),
                              SizedBox(height: MemoryMosaic.gap),
                              Expanded(
                                child: SkeletonBox(
                                  height: double.infinity,
                                  radius: AtchaRadius.mdAll,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
