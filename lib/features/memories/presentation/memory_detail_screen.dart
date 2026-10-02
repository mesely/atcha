import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../us/presentation/us_providers.dart';
import '../data/memory_repository.dart';
import '../domain/memory.dart';
import 'memory_providers.dart';
import 'memory_visuals.dart';
import 'widgets/memory_tile.dart';

export 'memory_visuals.dart' show memoryCategoryName;

/// Opening a memory feels like opening the moment: its photo full-bleed
/// (it shrinks into a glass bar as you read), an editorial title, the day
/// in words, the place, who kept it and the story, then a strip of the
/// other photos that open the viewer. A memory without photos is a sheet
/// of paper. Edit and delete sit in the bar; delete always asks first.
class MemoryDetailScreen extends ConsumerStatefulWidget {
  const MemoryDetailScreen({super.key, required this.memoryId});

  final String memoryId;

  @override
  ConsumerState<MemoryDetailScreen> createState() => _MemoryDetailScreenState();
}

class _MemoryDetailScreenState extends ConsumerState<MemoryDetailScreen> {
  bool _deleting = false;
  String? _notice;

  Future<void> _delete() async {
    final l10n = context.l10n;
    final confirmed = await showAtchaConfirm(
      context,
      title: l10n.memoryDeleteTitle,
      message: l10n.memoryDeleteBody,
      confirmLabel: l10n.memoryDeleteConfirm,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _deleting = true;
      _notice = null;
    });
    try {
      await ref.read(memoryRepositoryProvider).delete(widget.memoryId);
      ref
        ..invalidate(usTimelineProvider)
        ..invalidate(memoriesProvider);
      if (!mounted) return;
      await Navigator.of(context).maybePop();
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _deleting = false;
          _notice = mapError(e).message(l10n);
        });
      }
    }
  }

  Future<void> _edit() async {
    await context.push(Routes.editMemory(widget.memoryId));
    if (mounted) ref.invalidate(memoryProvider(widget.memoryId));
  }

  void _view(int index) => context.push(Routes.photo(widget.memoryId, index));

  Future<void> _refresh(Memory current) async {
    ref.invalidate(memoryProvider(widget.memoryId));
    await ref
        .read(memoryProvider(widget.memoryId).future)
        .catchError((Object _) => current);
  }

  List<Widget> _actions(BuildContext context, {bool glass = false}) {
    final l10n = context.l10n;
    final style = glass
        ? AtchaIconButtonStyle.glass
        : AtchaIconButtonStyle.plain;
    return [
      AtchaIconButton(
        icon: AtchaIcons.edit,
        semanticLabel: l10n.memoryEditAction,
        style: style,
        onPressed: _deleting ? null : _edit,
      ),
      const SizedBox(width: AtchaSpace.xs),
      AtchaIconButton(
        icon: AtchaIcons.delete,
        semanticLabel: l10n.memoryDeleteAction,
        style: style,
        onPressed: _deleting ? null : _delete,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(memoryProvider(widget.memoryId));
    final memory = async.value;

    if (memory == null) {
      final failure = async.hasError ? mapError(async.error!) : null;
      return AtchaPage(
        children: [
          if (failure == const BackendFailure(BackendCode.notFound))
            EmptyState(
              art: const AtchaScene(
                AtchaIllustration.emptyMemories,
                width: 220,
              ),
              title: l10n.memoryNotFoundTitle,
              message: l10n.memoryNotFoundBody,
              centered: true,
            )
          else if (failure != null && !async.isLoading)
            ErrorState(
              title: l10n.memoryLoadErrorTitle,
              message: failure.message(l10n),
              onRetry: () => ref.invalidate(memoryProvider(widget.memoryId)),
            )
          else
            const _DetailSkeleton(),
        ],
      );
    }

    if (memory.photos.isEmpty) {
      return AtchaPage(
        notice: _notice,
        onRefresh: () => _refresh(memory),
        actions: _actions(context),
        children: [
          const SizedBox(height: AtchaSpace.md),
          _PaperMemory(memory: memory),
          const SizedBox(height: AtchaSpace.x3l),
        ],
      );
    }

    final size = MediaQuery.sizeOf(context);
    final top = MediaQuery.paddingOf(context).top;
    final heroHeight = math.min(size.width * 1.05, size.height * 0.62);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AtchaRefresh(
        onRefresh: () => _refresh(memory),
        edgeOffset: top + AtchaSpace.topBarHeight,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPersistentHeader(
              pinned: true,
              delegate: _HeroHeader(
                memory: memory,
                maxHeight: heroHeight + top,
                minHeight: top + AtchaSpace.topBarHeight,
                topInset: top,
                notice: _notice,
                actions: _actions(context, glass: true),
                onOpen: () => _view(0),
                openLabel: l10n.photoViewerOpen,
              ),
            ),
            SliverToBoxAdapter(
              child: AtchaCenteredColumn(
                child: _Story(memory: memory, onView: _view),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: AtchaSpace.x4l + MediaQuery.paddingOf(context).bottom,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The photo hero: it scrolls slower than the page (parallax) and, as it
/// shrinks, a glass bar with the title fades in over it. The back circle
/// and the actions stay put.
class _HeroHeader extends SliverPersistentHeaderDelegate {
  _HeroHeader({
    required this.memory,
    required this.maxHeight,
    required this.minHeight,
    required this.topInset,
    required this.actions,
    required this.onOpen,
    required this.openLabel,
    this.notice,
  });

  final Memory memory;
  final double maxHeight;
  final double minHeight;
  final double topInset;
  final List<Widget> actions;
  final VoidCallback onOpen;
  final String openLabel;
  final String? notice;

  @override
  double get maxExtent => maxHeight;

  @override
  double get minExtent => minHeight;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    final colors = context.colors;
    final range = maxHeight - minHeight;
    final t = range <= 0 ? 1.0 : (shrinkOffset / range).clamp(0.0, 1.0);
    final barOpacity = ((t - 0.6) / 0.4).clamp(0.0, 1.0);
    final reduce = context.reduceMotion;
    return Stack(
      fit: StackFit.expand,
      children: [
        // The fade follows the header's current bottom edge.
        Positioned.fill(
          child: MemoryPhotoFade(
            from: 0.62,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: reduce ? -shrinkOffset : -shrinkOffset * 0.45,
                  height: maxHeight,
                  child: Semantics(
                    button: true,
                    label: openLabel,
                    onTap: onOpen,
                    child: GestureDetector(
                      onTap: onOpen,
                      child: Hero(
                        tag: memoryPhotoHeroTag(memory.id, 0),
                        child: MemoryPhotoImage(
                          path: memory.photos.first.storagePath,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0, 0.25],
                colors: [
                  colors.wine950.withValues(alpha: 0.5),
                  colors.wine950.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ),
        if (barOpacity > 0)
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: minHeight,
            child: Opacity(
              opacity: barOpacity,
              child: const GlassBar(
                edge: GlassEdge.bottom,
                child: SizedBox.expand(),
              ),
            ),
          ),
        Positioned(
          left: 0,
          right: 0,
          top: topInset,
          height: AtchaSpace.topBarHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.md),
            child: Row(
              children: [
                const AtchaBackButton(),
                const SizedBox(width: AtchaSpace.sm),
                Expanded(
                  child: notice != null
                      ? _NoticeLine(notice: notice!)
                      : barOpacity == 0
                      ? const SizedBox.shrink()
                      : Opacity(
                          opacity: barOpacity,
                          child: ExcludeSemantics(
                            child: Text(
                              memory.title,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.type.headline.copyWith(
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                ),
                const SizedBox(width: AtchaSpace.sm),
                ...actions,
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  bool shouldRebuild(_HeroHeader old) =>
      old.memory != memory ||
      old.maxHeight != maxHeight ||
      old.minHeight != minHeight ||
      old.notice != notice ||
      old.actions != actions;
}

class _NoticeLine extends StatelessWidget {
  const _NoticeLine({required this.notice});

  final String notice;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: GlassSurface(
      borderRadius: AtchaRadius.pillAll,
      padding: const EdgeInsets.symmetric(
        horizontal: AtchaSpace.md,
        vertical: AtchaSpace.sm,
      ),
      child: Text(
        notice,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: context.type.caption.copyWith(color: context.colors.error),
      ),
    ),
  );
}

/// Title, day, place, author, story and the photo strip.
class _Story extends ConsumerWidget {
  const _Story({required this.memory, required this.onView});

  final Memory memory;
  final void Function(int index) onView;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final author = memoryAuthorOf(context, ref, memory);
    final more = memory.photos.skip(1).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: MemoryCategoryTag(category: memory.category),
        ),
        const SizedBox(height: AtchaSpace.md),
        Semantics(
          header: true,
          child: Text(
            memory.title,
            style: type.display.copyWith(color: colors.textPrimary),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        const SizedBox(height: AtchaSpace.lg),
        _MetaLines(memory: memory, author: author),
        if (memory.body case final body?) ...[
          const SizedBox(height: AtchaSpace.x2l),
          _Body(text: body),
        ],
        if (more.isNotEmpty) ...[
          const SizedBox(height: AtchaSpace.x2l + AtchaSpace.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.memoryPhotosTitle,
                    style: type.title3.copyWith(color: colors.textPrimary),
                  ),
                ),
              ),
              Text(
                l10n.memoriesPhotoCount(memory.photos.length),
                style: type.caption.copyWith(color: colors.textTertiary),
              ),
            ],
          ),
          const SizedBox(height: AtchaSpace.md),
          _PhotoStrip(memory: memory, onView: onView),
        ],
      ],
    ).atchaEntrance();
  }
}

class _MetaLines extends StatelessWidget {
  const _MetaLines({required this.memory, required this.author});

  final Memory memory;
  final MemoryAuthor author;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final secondary = context.inkSecondary;
    Widget line(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(bottom: AtchaSpace.sm),
      child: Row(
        children: [
          Icon(
            icon,
            size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
            color: context.inkTertiary,
          ),
          const SizedBox(width: AtchaSpace.sm),
          Expanded(
            child: Text(text, style: type.callout.copyWith(color: secondary)),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        line(AtchaIcons.calendar, memoryLongDay(context, memory.happenedOn)),
        if (memory.locationLabel case final place?)
          line(AtchaIcons.location, place),
        const SizedBox(height: AtchaSpace.xs),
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
                style: type.subhead.copyWith(color: secondary),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// The story: short ones read like a quote, long ones as calm body text.
class _Body extends StatelessWidget {
  const _Body({required this.text});

  final String text;

  static const _quoteUpTo = 220;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final short = text.length <= _quoteUpTo;
    return Text(
      text,
      style: (short ? type.quote : type.body).copyWith(color: context.ink),
    );
  }
}

/// The other photos, each at its own shape, opening the viewer.
class _PhotoStrip extends StatelessWidget {
  const _PhotoStrip({required this.memory, required this.onView});

  final Memory memory;
  final void Function(int index) onView;

  static const _height = 168.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final photos = memory.photos;
    return SizedBox(
      height: _height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: photos.length - 1,
        separatorBuilder: (_, _) => const SizedBox(width: AtchaSpace.sm),
        itemBuilder: (context, i) {
          final index = i + 1;
          final photo = photos[index];
          final width = _height * photo.aspectRatio.clamp(0.72, 1.5);
          return AtchaPressable(
            onPressed: () => onView(index),
            semanticLabel: l10n.photoViewerLabel(index + 1, photos.length),
            excludeChildSemantics: true,
            pressScale: context.motion.pressScaleSubtle,
            builder: (context, _) => SizedBox(
              width: width,
              child: ClipRRect(
                borderRadius: AtchaRadius.mdAll,
                child: Hero(
                  tag: memoryPhotoHeroTag(memory.id, index),
                  child: MemoryPhotoImage(path: photo.storagePath),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A memory without photos: one sheet of paper with its object.
class _PaperMemory extends ConsumerWidget {
  const _PaperMemory({required this.memory});

  final Memory memory;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final author = memoryAuthorOf(context, ref, memory);
    return Hero(
      tag: memoryPaperHeroTag(memory.id),
      flightShuttleBuilder: paperHeroShuttle,
      child: PaperCard(
        tilt: -0.012,
        padding: EdgeInsets.zero,
        child: Stack(
          children: [
            PositionedDirectional(
              top: -AtchaSpace.md,
              end: -AtchaSpace.md,
              child: ArtObject(
                memoryCategoryObject(memory.category),
                size: 132,
                glowColor: context.colors.roseLight,
                tilt: 8,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AtchaSpace.xl,
                AtchaSpace.x2l,
                AtchaSpace.xl,
                AtchaSpace.xl,
              ),
              child: Builder(
                builder: (context) {
                  final type = context.type;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: MemoryCategoryTag(category: memory.category),
                      ),
                      const SizedBox(height: AtchaSpace.x3l),
                      Semantics(
                        header: true,
                        child: Text(
                          memory.title,
                          style: type.title1.copyWith(color: context.ink),
                          textScaler: AtchaType.displayScaler(context),
                        ),
                      ),
                      const SizedBox(height: AtchaSpace.lg),
                      _MetaLines(memory: memory, author: author),
                      if (memory.body case final body?) ...[
                        const SizedBox(height: AtchaSpace.xl),
                        Container(height: 1, color: context.hairline),
                        const SizedBox(height: AtchaSpace.xl),
                        _Body(text: body),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ).atchaEntrance();
  }
}

class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) => Skeleton(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AspectRatio(
          aspectRatio: 4 / 3,
          child: SkeletonBox(
            height: double.infinity,
            radius: AtchaRadius.mdAll,
          ),
        ),
        const SizedBox(height: AtchaSpace.xl),
        const SkeletonBox(width: 140, height: 12),
        const SizedBox(height: AtchaSpace.md),
        const SkeletonBox(height: 28),
        const SizedBox(height: AtchaSpace.xl),
        SkeletonBox.lines(3),
      ],
    ),
  );
}
