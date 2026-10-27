import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../discuss/presentation/widgets/contextual_conversation.dart';
import '../../session/presentation/avatar_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../../us/presentation/us_providers.dart';
import '../data/memory_repository.dart';
import '../domain/memory.dart';
import 'memory_providers.dart';
import 'widgets/history_plates.dart' show plateObjectFor;
import 'widgets/memory_category.dart';
import 'widgets/memory_cover.dart';
import 'widgets/memory_mosaic.dart' show MemoryPeople;

/// One memory, set like a page of a journal: the first photo as a taped print
/// (or, without photos, the memory's paper-cut keepsake), the title with who
/// added it and where, the story on a paper, then the whole photo set as a
/// strip of small prints. Every photo opens the full-screen viewer. Edit and
/// delete sit in the top bar; delete always asks first.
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
      return AtPage(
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
    final hasPhotos = memory.photos.isNotEmpty;
    return AtPage(
      title: memoryCategoryName(l10n, memory.category),
      notice: _notice,
      actions: [
        AtIconButton(
          AtIcons.edit,
          semanticLabel: l10n.memoryEditAction,
          onPressed: _deleting ? null : _edit,
        ),
        const SizedBox(width: 8),
        AtIconButton(
          AtIcons.trash,
          semanticLabel: l10n.memoryDeleteAction,
          onPressed: _deleting ? null : _delete,
        ),
      ],
      children: [
        if (hasPhotos)
          _Print(memory: memory, onOpen: () => _openPhoto(0)).atchaEntrance()
        else
          _Keepsake(memory: memory).atchaEntrance(),
        const SizedBox(height: 24),
        _TitleBlock(memory: memory, people: people),
        if (memory.body != null || memory.photos.length > 1)
          _Body(memory: memory, people: people, onOpenPhoto: _openPhoto),
        const SizedBox(height: 32),
        ContextualConversation(activityId: 'memory:${widget.memoryId}'),
      ],
    );
  }
}

/// The first photo as a taped print on paper, tilted a little. Opens the
/// viewer.
class _Print extends StatelessWidget {
  const _Print({required this.memory, required this.onOpen});

  final Memory memory;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cover = memory.photos.first;
    final ratio = cover.aspectRatio.clamp(0.8, 1.45);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return Padding(
          padding: const EdgeInsets.only(top: 10),
          child: AtPaper(
            width: width,
            padding: const EdgeInsets.all(10),
            radius: 18,
            stitched: false,
            tilt: -1.2,
            tapes: [AtTapeSpec(AtHue.kraft, left: (width - 84) / 2, tilt: -3)],
            onPressed: onOpen,
            semanticLabel: l10n.memoryOpenPhotos,
            child: AspectRatio(
              aspectRatio: ratio.toDouble(),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: memoryPhotoHeroTag(cover.id),
                      child: MemoryCoverImage(path: cover.storagePath),
                    ),
                    if (memory.photos.length > 1)
                      PositionedDirectional(
                        end: 8,
                        bottom: 8,
                        child: IgnorePointer(
                          child: _CountPill(count: memory.photos.length),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(8, 4, 10, 4),
    decoration: BoxDecoration(
      color: const Color(0x99120408),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const AtIcon(AtIcons.image, size: 14, color: Color(0xFFFFEFE4)),
        const SizedBox(width: 6),
        Text(
          context.l10n.memoriesPhotoCount(count),
          style: AtType.cap.copyWith(color: const Color(0xFFFFEFE4)),
          textScaler: MediaQuery.textScalerOf(context)
              .clamp(maxScaleFactor: 1.3),
        ),
      ],
    ),
  );
}

/// A memory without photos: its paper-cut keepsake, set on the right like a
/// sticker (the same object and colour as its plate in Geçmiş).
class _Keepsake extends StatelessWidget {
  const _Keepsake({required this.memory});

  final Memory memory;

  @override
  Widget build(BuildContext context) {
    final (object, hue) = plateObjectFor(memory);
    final at = context.at;
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: Container(
        width: 156,
        height: 128,
        decoration: BoxDecoration(
          color: at.hue(hue).paper,
          borderRadius: BorderRadius.circular(18),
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
        transform: Matrix4.rotationZ(2.4 * math.pi / 180),
        transformAlignment: Alignment.center,
        child: Center(child: AtObject(object, hue, size: 84)),
      ),
    );
  }
}

/// Day and kind, the title in large type, who added it and where.
class _TitleBlock extends StatelessWidget {
  const _TitleBlock({required this.memory, required this.people});

  final Memory memory;
  final MemoryPeople people;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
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
    final meta = AtType.small.copyWith(color: at.ivory2);
    final face =
        (mine ? people.myImage : people.partnerImage) ??
        AssetImage(
          mine
              ? 'assets/atcha/cast/avatar_hilo.webp'
              : 'assets/atcha/cast/avatar_selo.webp',
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AtEyebrow(DateFormat.yMMMMd(locale).format(memory.happenedOn)),
        const SizedBox(height: 8),
        Semantics(
          header: true,
          child: Text(
            memory.title,
            style: AtType.h2.copyWith(color: at.ivory),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 18,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: at.felt,
                    image: DecorationImage(image: face, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(width: 8),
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
                  AtIcon(AtIcons.map, size: 18, color: at.ivory2),
                  const SizedBox(width: 6),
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
    final at = context.at;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final mine = people.isMine(memory);
    final signer = mine
        ? people.myName
        : (people.partnerName ?? l10n.partnerFallbackName);
    final photos = memory.photos;
    final (_, hue) = plateObjectFor(memory);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (memory.body case final body?) ...[
          const SizedBox(height: 28),
          AtPaper(
            tilt: -0.6,
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
            tapes: [AtTapeSpec(hue, left: 24, tilt: -4)],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AtIcon(AtIcons.quote, size: 22, color: at.ink2),
                    const Spacer(),
                    AtEyebrow(
                      DateFormat.MMMMEEEEd(locale).format(memory.happenedOn),
                      onPaper: true,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(body, style: AtType.lead.copyWith(color: at.ink)),
                if (signer.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(
                      l10n.memoryStorySignature(signer),
                      style: AtType.small.copyWith(
                        color: at.ink2,
                        fontFamily: 'Fraunces',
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
          AtSectionHeader(
            l10n.memoryPhotosTitle,
            meta: l10n.memoriesPhotoCount(photos.length),
            top: 36,
            bottom: 14,
          ),
          _PhotoStrip(photos: photos, onOpen: onOpenPhoto),
        ],
      ],
    );
  }
}

/// The whole set as small prints of their natural shape, swiped sideways.
/// The first print has no Hero (the page's photo carries it).
class _PhotoStrip extends StatelessWidget {
  const _PhotoStrip({required this.photos, required this.onOpen});

  final List<MemoryPhoto> photos;
  final void Function(int index) onOpen;

  static const _tilts = [-1.4, 1.1, -0.8, 1.5];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    const height = 150.0;
    // Aligned with the page's gutter, bleeding to the screen edge.
    final screen = MediaQuery.sizeOf(context).width;
    final gutter = math.max(0.0, (screen - 560) / 2) + 24;
    return SizedBox(
      height: height + 12,
      child: OverflowBox(
        maxWidth: screen,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          padding: EdgeInsets.fromLTRB(gutter, 6, gutter, 6),
          itemCount: photos.length,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (context, i) {
            final p = photos[i];
            final w = height * p.aspectRatio.clamp(0.72, 1.5);
            final image = MemoryCoverImage(path: p.storagePath);
            return Transform.rotate(
              angle: _tilts[i % _tilts.length] * math.pi / 180,
              child: AtchaPressable(
                onPressed: () => onOpen(i),
                semanticLabel: l10n.memoryPhotoOf(i + 1),
                excludeChildSemantics: true,
                borderRadius: BorderRadius.circular(14),
                minSize: Size.zero,
                builder: (context, _) => Container(
                  width: w,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: at.paper,
                    borderRadius: BorderRadius.circular(14),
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
                    borderRadius: BorderRadius.circular(10),
                    child: i == 0
                        ? image
                        : Hero(tag: memoryPhotoHeroTag(p.id), child: image),
                  ),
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
            radius: BorderRadius.all(Radius.circular(18)),
          ),
        ),
        const SizedBox(height: 24),
        const SkeletonBox(width: 140, height: 12),
        const SizedBox(height: 12),
        const SkeletonBox(height: 36),
        const SizedBox(height: 24),
        SkeletonBox.lines(3),
      ],
    ),
  );
}
