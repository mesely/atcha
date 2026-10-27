import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/text/tr_case.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../discuss/presentation/widgets/contextual_conversation.dart';
import '../../session/presentation/avatar_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../../us/presentation/us_providers.dart';
import '../data/memory_repository.dart';
import '../domain/memory.dart';

import 'memory_providers.dart';
import 'widgets/memory_category.dart';
import 'widgets/memory_cover.dart';
import 'widgets/memory_mosaic.dart' show MemoryPeople;

/// One memory, set like a page of a journal: the first photo full bleed
/// under a gentle scrim with the title on it, who added it and where, the
/// story on ivory paper, then the whole photo set as a strip of prints.
/// Every photo opens the full-screen viewer. Edit and delete sit in glass
/// over the photo; delete always asks first.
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

  void _openPhoto(int index) =>
      context.push(Routes.photo(widget.memoryId, index));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(memoryProvider(widget.memoryId));
    final memory = async.value;
    final session = ref.watch(sessionProvider).value;

    if (memory == null) {
      final failure = async.hasError ? mapError(async.error!) : null;
      return AtchaPage(
        children: [
          if (failure == const BackendFailure(BackendCode.notFound))
            EmptyState(
              title: l10n.memoryNotFoundTitle,
              motif: AtchaStateKind.missing,
              message: l10n.memoryNotFoundBody,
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

    final partnerName = session?.partner?.firstName;
    final people = MemoryPeople(
      myId: session?.userId,
      myName: session?.me.firstName ?? '',
      partnerName: partnerName == null || partnerName.isEmpty
          ? null
          : partnerName,
      myImage: ref.watch(myAvatarImageProvider),
      partnerImage: ref.watch(partnerAvatarImageProvider),
    );
    final actions = [
      AtchaIconButton(
        icon: AtchaIcons.edit,
        style: AtchaIconButtonStyle.glass,
        size: 40,
        semanticLabel: l10n.memoryEditAction,
        onPressed: _deleting ? null : _edit,
      ),
      const SizedBox(width: AtchaSpace.xs),
      AtchaIconButton(
        icon: AtchaIcons.delete,
        style: AtchaIconButtonStyle.glass,
        size: 40,
        semanticLabel: l10n.memoryDeleteAction,
        onPressed: _deleting ? null : _delete,
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final media = MediaQuery.of(context);
          final wide = width > AtchaSpace.readable + AtchaSpace.gutter * 2;
          final hasPhotos = memory.photos.isNotEmpty;
          return Stack(
            children: [
              ListView(
                padding: EdgeInsets.only(
                  top: hasPhotos && !wide
                      ? 0
                      : media.padding.top + AtchaSpace.x4l,
                  bottom: media.padding.bottom + AtchaSpace.x3l,
                ),
                children: [
                  if (hasPhotos)
                    _Hero(
                      memory: memory,
                      people: people,
                      width: wide ? AtchaSpace.readable : width,
                      height: wide
                          ? AtchaSpace.readable * 0.72
                          : math.min(constraints.maxHeight * 0.62, width * 1.3),
                      topInset: wide ? 0 : media.padding.top,
                      rounded: wide,
                      onOpen: () => _openPhoto(0),
                    )
                  else
                    _Center(
                      child: _Masthead(memory: memory, people: people),
                    ),
                  _Center(
                    child: _Body(
                      memory: memory,
                      people: people,
                      onOpenPhoto: _openPhoto,
                    ),
                  ),
                  const SizedBox(height: AtchaSpace.x2l),
                  _Center(
                    child: ContextualConversation(
                      activityId: 'memory:${widget.memoryId}',
                    ),
                  ),
                ],
              ),
              // The bar floats over the photo, in glass.
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AtchaSpace.md,
                      AtchaSpace.xs,
                      AtchaSpace.md,
                      0,
                    ),
                    child: _OverPhoto(
                      over: hasPhotos && !wide,
                      child: Row(
                        children: [
                          const AtchaBackButton(),
                          const SizedBox(width: AtchaSpace.sm),
                          Expanded(child: _Notice(text: _notice)),
                          ...actions,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Center extends StatelessWidget {
  const _Center({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AtchaSpace.readable),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.gutter),
        child: child,
      ),
    ),
  );
}

class _Notice extends StatelessWidget {
  const _Notice({this.text});

  final String? text;

  @override
  Widget build(BuildContext context) {
    final t = text;
    return AnimatedSwitcher(
      duration: context.motion.base,
      child: t == null
          ? const SizedBox.shrink()
          : Align(
              key: ValueKey(t),
              alignment: AlignmentDirectional.centerStart,
              child: Semantics(
                liveRegion: true,
                child: GlassSurface(
                  floating: true,
                  borderRadius: AtchaRadius.pillAll,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AtchaSpace.md,
                    vertical: AtchaSpace.sm,
                  ),
                  child: Text(
                    t,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.type.caption.copyWith(
                      color: context.colors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

/// The first photo, full bleed on a phone (a rounded print on wide
/// screens), with the title set on its scrim.
class _Hero extends StatelessWidget {
  const _Hero({
    required this.memory,
    required this.people,
    required this.width,
    required this.height,
    required this.topInset,
    required this.rounded,
    required this.onOpen,
  });

  final Memory memory;
  final MemoryPeople people;
  final double width;
  final double height;
  final double topInset;
  final bool rounded;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final cover = memory.photos.first;
    final radius = rounded ? AtchaRadius.lgAll : BorderRadius.zero;
    // The photo melts into the page itself (an alpha fade, so the page's
    // glow and grain show through), and darkens a little under the title.
    final photo = ClipRRect(
      borderRadius: radius,
      child: SizedBox(
        width: width,
        height: height,
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (rect) => LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: rounded ? const [0, 1] : const [0.62, 1],
            colors: [
              const Color(0xFFFFFFFF),
              Color(rounded ? 0xFFFFFFFF : 0x00FFFFFF),
            ],
          ).createShader(rect),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Hero(
                tag: memoryPhotoHeroTag(cover.id),
                child: MemoryCoverImage(path: cover.storagePath),
              ),
              // Glass buttons stay legible over a bright sky.
              Align(
                alignment: Alignment.topCenter,
                child: Container(
                  height: topInset + 96,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [colors.photoScrim(0.55), colors.photoScrim(0)],
                    ),
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.4, 1],
                    // The photo dissolves into the page.
                    colors: [
                      colors.backgroundPrimary.withValues(alpha: 0),
                      colors.backgroundPrimary.withValues(alpha: 0.78),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return Center(
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          children: [
            Positioned.fill(
              child: AtchaPressable(
                onPressed: onOpen,
                semanticLabel: l10n.memoryOpenPhotos,
                excludeChildSemantics: true,
                borderRadius: radius,
                scaleOnPress: false,
                builder: (context, _) => photo,
              ),
            ),
            PositionedDirectional(
              start: AtchaSpace.gutter,
              end: AtchaSpace.gutter,
              bottom: AtchaSpace.lg,
              child: IgnorePointer(
                child: _TitleBlock(memory: memory, people: people),
              ),
            ),
            if (memory.photos.length > 1)
              PositionedDirectional(
                end: AtchaSpace.lg,
                top: topInset + AtchaSpace.x4l + AtchaSpace.xs,
                child: IgnorePointer(
                  child: GlassSurface(
                    floating: true,
                    borderRadius: AtchaRadius.pillAll,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AtchaSpace.md,
                      vertical: AtchaSpace.xs + 2,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          AtchaIcons.gallery,
                          size: 14,
                          color: colors.textPrimary,
                        ),
                        const SizedBox(width: AtchaSpace.xs + 2),
                        Text(
                          l10n.memoriesPhotoCount(memory.photos.length),
                          style: context.type.caption.copyWith(
                            color: colors.textPrimary,
                          ),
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

/// A memory without photos: its keepsake object on a glow, then the title.
class _Masthead extends StatelessWidget {
  const _Masthead({required this.memory, required this.people});

  final Memory memory;
  final MemoryPeople people;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: ArtObject(
            memoryCategoryObject(memory.category),
            size: 150,
            tilt: 8,
            glowColor: context.colors.rose,
          ),
        ).atchaEntrance(),
        _TitleBlock(memory: memory, people: people),
      ],
    );
  }
}

/// Category and day, the title in large type, who added it and where.
class _TitleBlock extends StatelessWidget {
  const _TitleBlock({required this.memory, required this.people});

  final Memory memory;
  final MemoryPeople people;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final mine = people.isMine(memory);
    String nameOf(String? id) => id != null && id == people.myId
        ? people.myName
        : (people.partnerName ?? l10n.partnerFallbackName);
    // The creator stays the creator; a partner's later edit is added after.
    final editor = memory.editedBy;
    final author = [
      l10n.timelineMemoryByPartner(nameOf(memory.createdBy)),
      if (editor != null && editor != memory.createdBy)
        l10n.memoryEditedBy(nameOf(editor)),
    ].join(' · ');
    final meta = type.subhead.copyWith(color: colors.textSecondary);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Eyebrow.parts([
          memoryCategoryName(l10n, memory.category),
          DateFormat.yMMMMd(locale).format(memory.happenedOn),
        ], color: colors.textSecondary),
        const SizedBox(height: AtchaSpace.sm + 2),
        Semantics(
          header: true,
          child: Text(
            memory.title,
            style: type.display.copyWith(color: colors.textPrimary),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        const SizedBox(height: AtchaSpace.md),
        Wrap(
          spacing: AtchaSpace.lg,
          runSpacing: AtchaSpace.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Avatar(
                  initial: mine ? people.myName : people.partnerName,
                  role: mine ? AvatarRole.you : AvatarRole.partner,
                  image: mine ? people.myImage : people.partnerImage,
                  size: 24,
                ),
                const SizedBox(width: AtchaSpace.sm),
                Flexible(
                  child: Text(
                    author,
                    key: const ValueKey('memory-author'),
                    style: meta,
                  ),
                ),
              ],
            ),
            if (memory.locationLabel case final place?)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    AtchaIcons.location,
                    size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
                    color: colors.textSecondary,
                  ),
                  const SizedBox(width: AtchaSpace.xs),
                  Flexible(child: Text(place, style: meta)),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

/// The story on paper, then the photo set.
class _Body extends StatelessWidget {
  const _Body({
    required this.memory,
    required this.people,
    required this.onOpenPhoto,
  });

  final Memory memory;
  final MemoryPeople people;
  final void Function(int index) onOpenPhoto;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final mine = people.isMine(memory);
    final signer = mine
        ? people.myName
        : (people.partnerName ?? l10n.partnerFallbackName);
    final photos = memory.photos;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (memory.body case final body?) ...[
          const SizedBox(height: AtchaSpace.x2l),
          PaperCard(
            tilt: -0.012,
            padding: const EdgeInsets.fromLTRB(
              AtchaSpace.xl,
              AtchaSpace.xl,
              AtchaSpace.xl,
              AtchaSpace.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      AtchaIcons.quote,
                      size: 22,
                      color: colors.accentOnInverse,
                    ),
                    const Spacer(),
                    Text(
                      localUpper(
                        context,
                        DateFormat.MMMMEEEEd(locale).format(memory.happenedOn),
                      ),
                      style: type.overline.copyWith(
                        color: colors.onPaperTertiary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AtchaSpace.md),
                Text(body, style: type.quote.copyWith(color: colors.onPaper)),
                if (signer.isNotEmpty) ...[
                  const SizedBox(height: AtchaSpace.lg),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(
                      l10n.memoryStorySignature(signer),
                      style: type.subhead.copyWith(
                        color: colors.onPaperSecondary,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ).atchaEntrance(index: 1),
        ],
        if (photos.length > 1) ...[
          const SizedBox(height: AtchaSpace.x2l + AtchaSpace.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  l10n.memoryPhotosTitle,
                  style: type.title3.copyWith(color: colors.textPrimary),
                ),
              ),
              Text(
                l10n.memoriesPhotoCount(photos.length),
                style: type.caption.copyWith(color: colors.textTertiary),
              ),
            ],
          ),
          const SizedBox(height: AtchaSpace.md),
          _PhotoStrip(photos: photos, onOpen: onOpenPhoto),
        ],
      ],
    );
  }
}

/// The whole set as prints of their natural shape, swiped sideways. The
/// first print has no Hero (the page's photo carries it).
class _PhotoStrip extends StatelessWidget {
  const _PhotoStrip({required this.photos, required this.onOpen});

  final List<MemoryPhoto> photos;
  final void Function(int index) onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const height = 176.0;
    // Aligned with the reading column's text, bleeding to the screen edge.
    final screen = MediaQuery.sizeOf(context).width;
    final gutter =
        math.max(0.0, (screen - AtchaSpace.readable) / 2) + AtchaSpace.gutter;
    return SizedBox(
      height: height,
      child: OverflowBox(
        maxWidth: screen,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: gutter),
          itemCount: photos.length,
          separatorBuilder: (_, _) => const SizedBox(width: AtchaSpace.sm + 2),
          itemBuilder: (context, i) {
            final p = photos[i];
            final w = height * p.aspectRatio.clamp(0.72, 1.5);
            final image = MemoryCoverImage(path: p.storagePath);
            return AtchaPressable(
              onPressed: () => onOpen(i),
              semanticLabel: l10n.memoryPhotoOf(i + 1),
              excludeChildSemantics: true,
              builder: (context, _) => Container(
                width: w,
                decoration: BoxDecoration(
                  borderRadius: AtchaRadius.mdAll,
                  boxShadow: [
                    BoxShadow(
                      color: context.colors.shade(0.4),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: AtchaRadius.mdAll,
                  child: i == 0
                      ? image
                      : Hero(tag: memoryPhotoHeroTag(p.id), child: image),
                ),
              ),
            );
          },
        ),
      ),
    );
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
          aspectRatio: 4 / 5,
          child: SkeletonBox(
            height: double.infinity,
            radius: AtchaRadius.lgAll,
          ),
        ),
        const SizedBox(height: AtchaSpace.xl),
        const SkeletonBox(width: 140, height: 12),
        const SizedBox(height: AtchaSpace.md),
        const SkeletonBox(height: 36),
        const SizedBox(height: AtchaSpace.xl),
        SkeletonBox.lines(3),
      ],
    ),
  );
}

/// The top bar's controls over the cover photo read light in every theme.
class _OverPhoto extends StatelessWidget {
  const _OverPhoto({required this.over, required this.child});

  final bool over;
  final Widget child;

  @override
  Widget build(BuildContext context) => over ? PhotoScope(child: child) : child;
}
