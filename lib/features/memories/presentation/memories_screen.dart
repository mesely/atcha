import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../session/presentation/avatar_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../domain/memory.dart';
import 'memory_providers.dart';
import 'widgets/memory_mosaic.dart';

/// The memories gallery: every memory the two of you kept, month by month,
/// photos first. A memory without photos is a note on paper. "Anı ekle"
/// floats in thumb reach.
class MemoriesScreen extends ConsumerWidget {
  const MemoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(memoriesProvider);
    final session = ref.watch(sessionProvider).value;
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
    final memories = async.value;

    Future<void> add() async {
      await context.push(Routes.newMemory);
    }

    Future<void> refresh() async {
      ref.invalidate(memoriesProvider);
      await ref
          .read(memoriesProvider.future)
          .catchError((Object _) => const <Memory>[]);
    }

    final List<Widget> children;
    if (memories == null) {
      if (async.hasError && !async.isLoading) {
        children = [
          _Header(people: people),
          const SizedBox(height: AtchaSpace.x2l),
          ErrorState(
            title: l10n.memoriesLoadErrorTitle,
            message: mapError(async.error!).message(l10n),
            onRetry: () => ref.invalidate(memoriesProvider),
          ),
        ];
      } else {
        children = [
          _Header(people: people),
          const SizedBox(height: AtchaSpace.x2l),
          const _MosaicSkeleton(),
        ];
      }
    } else if (memories.isEmpty) {
      children = [_Empty(people: people, onAdd: add)];
    } else {
      children = [
        // While there are only a few, the memories art (#51/52) sets the
        // page; it yields to the photographs as they gather.
        if (memories.length <= 3) ...[
          const AtchaHeroArt(
            AtchaArtwork.memoriesHero,
            heightFraction: 0.2,
            maxHeight: 150,
          ),
          const SizedBox(height: AtchaSpace.md),
        ],
        _Header(people: people, memories: memories, onAdd: add),
        const SizedBox(height: AtchaSpace.x2l),
        MemoryMosaic(
          memories: memories,
          people: people,
          onOpen: (m) => context.push(Routes.memory(m.id)),
        ),
      ];
    }

    final page = AtchaPage(
      maxWidth: AtchaSpace.hub,
      onRefresh: memories == null ? null : refresh,
      padding: const EdgeInsets.fromLTRB(
        AtchaSpace.gutter - AtchaSpace.xs,
        AtchaSpace.sm,
        AtchaSpace.gutter - AtchaSpace.xs,
        AtchaSpace.x3l,
      ),
      children: children,
    );
    return Material(type: MaterialType.transparency, child: page);
  }
}

/// "Anılarınız", the count of memories and photos, and the two of you.
class _Header extends StatelessWidget {
  const _Header({required this.people, this.memories, this.onAdd});

  final MemoryPeople people;
  final List<Memory>? memories;

  /// "Anı ekle" lives here, in the header, never floating over the photos.
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final list = memories;
    final photos = list?.fold<int>(0, (n, m) => n + m.photos.length) ?? 0;
    final title = Semantics(
      header: true,
      child: LayoutBuilder(
        builder: (context, constraints) => Text(
          l10n.memoriesTitle,
          style: type.title1.copyWith(color: colors.textPrimary),
          textScaler: AtchaType.wordSafeDisplayScaler(
            context,
            text: l10n.memoriesTitle,
            style: type.title1,
            maxWidth: constraints.maxWidth,
          ),
        ),
      ),
    );
    final avatars = ExcludeSemantics(
      child: PairedAvatars(
        yourName: people.myName,
        partnerName: people.partnerName,
        yourImage: people.myImage,
        partnerImage: people.partnerImage,
        size: 40,
      ),
    );
    final add = onAdd == null
        ? null
        : AtchaPillButton(
            label: l10n.memoriesAdd,
            icon: AtchaIcons.add,
            onPressed: onAdd!,
          );
    final facts = <Widget>[
      if (list != null)
        Text(
          [
            l10n.memoriesCount(list.length),
            if (photos > 0) l10n.memoriesPhotoCount(photos),
          ].join('  ·  '),
          style: type.callout.copyWith(color: colors.textSecondary),
        ),
      const SizedBox(height: AtchaSpace.xs),
      Row(
        children: [
          Icon(
            AtchaIcons.lock,
            size: AtchaIcons.scaled(context, 14),
            color: colors.textTertiary,
          ),
          const SizedBox(width: AtchaSpace.xs),
          Flexible(
            child: Text(
              l10n.memoriesOnlyYou,
              style: type.caption.copyWith(color: colors.textTertiary),
            ),
          ),
        ],
      ),
    ];
    // At large text the words take the full width (a title never breaks
    // inside a word) and the action moves under them.
    final stacked = MediaQuery.textScalerOf(context).scale(13) > 19.5;
    if (stacked) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.xs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: title),
                const SizedBox(width: AtchaSpace.md),
                avatars,
              ],
            ),
            const SizedBox(height: AtchaSpace.sm),
            ...facts,
            if (add != null) ...[const SizedBox(height: AtchaSpace.lg), add],
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                title,
                const SizedBox(height: AtchaSpace.sm),
                ...facts,
              ],
            ),
          ),
          const SizedBox(width: AtchaSpace.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              avatars,
              if (add != null) ...[const SizedBox(height: AtchaSpace.md), add],
            ],
          ),
        ],
      ),
    );
  }
}

/// No memories yet: the polaroid scene, a warm invitation, one action.
class _Empty extends StatelessWidget {
  const _Empty({required this.people, required this.onAdd});

  final MemoryPeople people;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Column(
          children: [
            const SizedBox(height: AtchaSpace.xl),
            AtchaArt(
              AtchaArtwork.memoriesEmpty,
              width: 300,
              maxHeight: math.min(240, MediaQuery.sizeOf(context).height * 0.3),
              fallback: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  const AtchaScene(AtchaIllustration.emptyMemories, width: 300),
                  Positioned(
                    right: -AtchaSpace.sm,
                    bottom: -AtchaSpace.lg,
                    child: ArtObject(
                      AtchaObject.camera,
                      size: 92,
                      tilt: 12,
                      glowColor: colors.rose,
                    ),
                  ),
                ],
              ),
            ).atchaEntrance(),
            const SizedBox(height: AtchaSpace.x3l),
            Semantics(
              header: true,
              child: Text(
                l10n.memoriesEmptyTitle,
                textAlign: TextAlign.center,
                style: type.title1.copyWith(color: colors.textPrimary),
                textScaler: AtchaType.displayScaler(context),
              ),
            ).atchaEntrance(index: 1),
            const SizedBox(height: AtchaSpace.md),
            Text(
              l10n.memoriesEmptyBody,
              textAlign: TextAlign.center,
              style: type.callout.copyWith(color: colors.textSecondary),
            ).atchaEntrance(index: 2),
            const SizedBox(height: AtchaSpace.xl),
            ExcludeSemantics(
              child: PairedAvatars(
                yourName: people.myName,
                partnerName: people.partnerName,
                yourImage: people.myImage,
                partnerImage: people.partnerImage,
              ),
            ).atchaEntrance(index: 3),
            const SizedBox(height: AtchaSpace.x2l),
            AtchaButton.primary(
              label: l10n.memoriesEmptyAction,
              icon: AtchaIcons.addPhoto,
              onPressed: onAdd,
            ).atchaEntrance(index: 4),
          ],
        ),
      ),
    );
  }
}

/// The gallery's shape while it loads: a feature tile, then a tall tile
/// beside two small ones.
class _MosaicSkeleton extends StatelessWidget {
  const _MosaicSkeleton();

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final n = MemoryMosaic.columnsFor(w);
          final col = (w - 10 * (n - 1)) / n;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SkeletonBox(width: 140, height: 24),
              const SizedBox(height: AtchaSpace.lg),
              SkeletonBox(
                height: n == 2 ? w * 1.0 : w * 0.48,
                radius: AtchaRadius.lgAll,
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: col * 1.7,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Expanded(
                      child: SkeletonBox(
                        height: double.infinity,
                        radius: AtchaRadius.mdAll,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: n - 1,
                      child: const Column(
                        children: [
                          Expanded(
                            child: SkeletonBox(
                              height: double.infinity,
                              radius: AtchaRadius.mdAll,
                            ),
                          ),
                          SizedBox(height: 10),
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
          );
        },
      ),
    );
  }
}
