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
    var showAdd = true;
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
        showAdd = false;
        children = [
          _Header(people: people),
          const SizedBox(height: AtchaSpace.x2l),
          const _MosaicSkeleton(),
        ];
      }
    } else if (memories.isEmpty) {
      showAdd = false;
      children = [_Empty(people: people, onAdd: add)];
    } else {
      children = [
        _Header(people: people, memories: memories),
        const SizedBox(height: AtchaSpace.x2l),
        MemoryMosaic(
          memories: memories,
          people: people,
          onOpen: (m) => context.push(Routes.memory(m.id)),
        ),
      ];
    }

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          AtchaPage(
            maxWidth: AtchaSpace.hub,
            onRefresh: memories == null ? null : refresh,
            padding: EdgeInsets.fromLTRB(
              AtchaSpace.gutter - AtchaSpace.xs,
              AtchaSpace.sm,
              AtchaSpace.gutter - AtchaSpace.xs,
              showAdd ? AtchaSpace.x5l + AtchaSpace.xl : AtchaSpace.x3l,
            ),
            children: children,
          ),
          if (showAdd)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                top: false,
                minimum: const EdgeInsets.only(bottom: AtchaSpace.lg),
                child: Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: AtchaRadius.pillAll,
                      boxShadow: context.colors.floatingShadow,
                    ),
                    child: AtchaPillButton(
                      label: l10n.memoriesAdd,
                      icon: AtchaIcons.add,
                      onPressed: add,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// "Anılarınız", the count of memories and photos, and the two of you.
class _Header extends StatelessWidget {
  const _Header({required this.people, this.memories});

  final MemoryPeople people;
  final List<Memory>? memories;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final list = memories;
    final photos = list?.fold<int>(0, (n, m) => n + m.photos.length) ?? 0;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.memoriesTitle,
                    style: type.title1.copyWith(color: colors.textPrimary),
                    textScaler: AtchaType.displayScaler(context),
                  ),
                ),
                const SizedBox(height: AtchaSpace.sm),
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
                        style: type.caption.copyWith(
                          color: colors.textTertiary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AtchaSpace.md),
          ExcludeSemantics(
            child: PairedAvatars(
              yourName: people.myName,
              partnerName: people.partnerName,
              yourImage: people.myImage,
              partnerImage: people.partnerImage,
              size: 40,
            ),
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
            Stack(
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
