import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_tab.dart';
import '../../../app/router.dart';
import '../../../core/analytics/analytics.dart';
import '../../../core/storage/preferences.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/time/clock.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../saved/domain/saved_item.dart';
import '../../saved/presentation/saved_providers.dart';
import '../../session/presentation/avatar_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../data/history_repository.dart';
import '../domain/memory.dart';
import '../domain/memory_albums.dart';
import 'memory_providers.dart';
import 'memory_resurfacing.dart';
import 'memory_suggestions.dart';
import 'widgets/history_widgets.dart';
import 'widgets/memory_albums_shelf.dart';
import 'widgets/memory_journal_entry.dart';
import 'widgets/memory_mosaic.dart';

/// Geçmiş: the couple's story, newest month first: the memories you add
/// and, without adding anything, each day's answers (how alike you were,
/// what you learned about each other) and the rounds and journeys you
/// finished. Memories still sit as a quilt under month dividers. A tab root: no back
/// button, kept alive across tab switches, and lazy (only the rows on
/// screen are built, so photos further down are neither signed nor
/// decoded until they scroll in). "Anı ekle" sits in the header.
class MemoriesScreen extends ConsumerStatefulWidget {
  const MemoriesScreen({super.key});

  @override
  ConsumerState<MemoriesScreen> createState() => _MemoriesScreenState();
}

class _MemoriesScreenState extends ConsumerState<MemoriesScreen> {
  /// The album being browsed, or null for the whole archive.
  MemoryAlbum? _album;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    ref.listen(appTabProvider, (previous, next) {
      if (next == AppTab.timeline && previous != AppTab.timeline) {
        unawaited(
          ref.read(analyticsProvider).track(AnalyticsEvent.timelineOpened),
        );
      }
    });
    final async = ref.watch(memoriesProvider);
    final history = ref.watch(historyProvider);
    // A conversation joins Geçmiş only when one of you pressed Save on it:
    // never because it happened, was revealed or got a reaction.
    final saved = {
      for (final s
          in ref.watch(savedItemsProvider).value?.items ?? const <SavedItem>[])
        s.item.activityId,
    };
    final days = savedConversationDays(
      history.value ?? const <HistoryDay>[],
      saved,
    );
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
      ref
        ..invalidate(memoriesProvider)
        ..invalidate(historyProvider)
        ..invalidate(savedItemsProvider)
        ..invalidate(memoryResurfacingProvider);
      await ref
          .read(memoriesProvider.future)
          .catchError((Object _) => const <Memory>[]);
    }

    final List<Widget> slivers;
    if (memories == null) {
      slivers = [
        const SliverToBoxAdapter(child: SizedBox(height: AtchaSpace.md)),
        SliverToBoxAdapter(
          child: async.hasError && !async.isLoading
              ? ErrorState(
                  title: l10n.memoriesLoadErrorTitle,
                  message: mapError(async.error!).message(l10n),
                  onRetry: () => ref.invalidate(memoriesProvider),
                )
              : const _MosaicSkeleton(),
        ),
      ];
    } else if (memories.isEmpty && days.isEmpty) {
      slivers = [
        SliverToBoxAdapter(
          child: _Empty(people: people, onAdd: add),
        ),
      ];
    } else {
      final start = session?.couple?.relationshipStart;
      final albums = albumsFor(memories, start);
      final album = albums.contains(_album) ? _album : null;
      final rewind = rewindYears(start, ref.read(clockProvider)());
      final rewindAlbum = rewind == null ? null : MemoryAlbum.year(rewind);
      slivers = [
        if (rewindAlbum != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: AtchaSpace.xl),
              child: AnniversaryRewindCard(
                years: rewind!,
                count: memories
                    .where((m) => rewindAlbum.contains(m, start))
                    .length,
                onRewind: () => setState(() => _album = rewindAlbum),
                onAdd: add,
              ),
            ),
          ),
        const SliverToBoxAdapter(child: MemoryResurfacing()),
        const SliverToBoxAdapter(child: PastPlansPrompt()),
        SliverToBoxAdapter(
          child: MemoryAlbumsShelf(
            albums: albums,
            counts: {
              for (final a in albums)
                a: memories.where((m) => a.contains(m, start)).length,
            },
            selected: album,
            onSelect: (a) => setState(() => _album = a),
            // The gallery starts right under: adding is a round button on
            // the chip row, never a header that pushes the photos down.
            trailing: AtchaIconButton(
              icon: AtchaIcons.add,
              semanticLabel: l10n.memoriesAdd,
              style: AtchaIconButtonStyle.glass,
              onPressed: add,
            ),
          ),
        ),
        // The idea card is for a thin archive; once there is a gallery the
        // photos come first.
        if (memories.length < 6) ...[
          const SliverToBoxAdapter(child: SizedBox(height: AtchaSpace.md)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.xs),
              child: _PromptCard(onAdd: add),
            ),
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: AtchaSpace.lg)),
        _Gallery(
          // An album shows its memories only (no learned-day cards).
          memories: album == null
              ? memories
              : [
                  for (final m in memories)
                    if (album.contains(m, start)) m,
                ],
          days: album == null ? days : const [],
          partnerName: partnerName ?? l10n.partnerFallbackName,
          onOpen: (m) => context.push(Routes.memory(m.id)),
        ),
        if (album != null && ref.read(memoriesProvider.notifier).hasMore)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.xs),
              child: Text(
                l10n.albumOlderHint,
                textAlign: TextAlign.center,
                style: context.type.footnote.copyWith(
                  color: context.inkSecondary,
                ),
              ),
            ),
          ),
        if (ref.read(memoriesProvider.notifier).hasMore ||
            ref.read(historyProvider.notifier).hasMore)
          SliverToBoxAdapter(
            child: AtchaButton.tertiary(
              label: l10n.memoriesOlder,
              onPressed: () async {
                try {
                  await Future.wait([
                    ref.read(memoriesProvider.notifier).loadMore(),
                    ref.read(historyProvider.notifier).loadMore(),
                  ]);
                } catch (e) {
                  if (context.mounted) {
                    Toast.show(
                      context,
                      mapError(e).message(l10n),
                      kind: ToastKind.error,
                    );
                  }
                }
              },
            ),
          ),
        // With a real gallery the pair closes the page: an empty frame and
        // the next memory, one tap away.
        if (memories.length >= 6 && album == null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: AtchaSpace.x2l),
              child: _AddMemoryFooter(
                onAdd: add,
                now: ref.read(clockProvider)(),
              ),
            ),
          ),
      ];
    }

    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: AtchaRefresh(
          onRefresh: refresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                // The gallery runs edge to edge; everything else keeps the
                // page margin.
                padding: EdgeInsets.fromLTRB(
                  0,
                  AtchaSpace.lg,
                  0,
                  AtchaSpace.x3l + bottomInset,
                ),
                sliver: SliverReadable(
                  maxWidth: AtchaSpace.hub,
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      for (final sliver in slivers)
                        if (sliver is SliverToBoxAdapter)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AtchaSpace.gutter - AtchaSpace.xs,
                              ),
                              child: sliver.child,
                            ),
                          )
                        else
                          sliver,
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Memories and Geçmiş days by month, newest first, built lazily row by
/// row: a day's summary card, then that day's memories two side by side.
class _Gallery extends StatelessWidget {
  const _Gallery({
    required this.memories,
    required this.days,
    required this.partnerName,
    required this.onOpen,
  });

  final List<Memory> memories;
  final List<HistoryDay> days;
  final String partnerName;
  final void Function(Memory) onOpen;

  @override
  Widget build(BuildContext context) {
    // Everything on one dated line: a day's card before its memories.
    final entries =
        <(DateTime, Object)>[
          for (final d in days)
            if (d.learned != null) (d.day, d),
          for (final m in memories) (m.happenedOn, m),
        ]..sort((a, b) {
          final byDay = DateUtils.dateOnly(b.$1)
              .compareTo(DateUtils.dateOnly(a.$1));
          if (byDay != 0) return byDay;
          return (a.$2 is HistoryDay ? 0 : 1).compareTo(
            b.$2 is HistoryDay ? 0 : 1,
          );
        });
    // A year header when the year turns, then memory pairs: two columns, a
    // hairline of space between, edge to edge.
    final rows = <Object>[];
    int? year;
    for (final (date, entry) in entries) {
      if (year != date.year) {
        year = date.year;
        rows.add(year);
      }
      if (rows.last case final List<Object> pair when pair.length < 2) {
        pair.add(entry);
      } else {
        rows.add(<Object>[entry]);
      }
    }
    final colors = context.colors;
    final type = context.type;
    const gap = 3.0;
    return SliverList.builder(
      itemCount: rows.length,
      itemBuilder: (context, index) => switch (rows[index]) {
        final int year => Padding(
          padding: EdgeInsets.fromLTRB(
            AtchaSpace.gutter,
            index == 0 ? 0 : AtchaSpace.xl,
            AtchaSpace.gutter,
            AtchaSpace.md,
          ),
          child: Semantics(
            header: true,
            child: Text(
              '$year',
              style: type.title2.copyWith(color: colors.textSecondary),
            ),
          ),
        ),
        final List<Object> pair => Padding(
          padding: const EdgeInsets.only(bottom: gap),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var c = 0; c < 2; c++) ...[
                if (c > 0) const SizedBox(width: gap),
                Expanded(
                  child: switch (c < pair.length ? pair[c] : null) {
                    final Memory m => MemoryGridTile(
                      memory: m,
                      onOpen: () => onOpen(m),
                    ),
                    final HistoryDay d => LearnedTile(
                      learned: d.learned!,
                      day: d.day,
                      partnerName: partnerName,
                    ),
                    _ => const SizedBox.shrink(),
                  },
                ),
              ],
            ],
          ),
        ),
        _ => const SizedBox.shrink(),
      },
    );
  }
}

/// An idea for what to add next, in a card: the picture, one line (a
/// different idea each hour), a link to add it, and a quiet way to put it
/// away for today (it comes back tomorrow; adding is always one tap on the
/// round button that replaces it).
class _PromptCard extends ConsumerStatefulWidget {
  const _PromptCard({required this.onAdd});

  final VoidCallback onAdd;

  @override
  ConsumerState<_PromptCard> createState() => _PromptCardState();
}

class _PromptCardState extends ConsumerState<_PromptCard> {
  static String _key(DateTime now) =>
      'memories.prompt.away.${now.year}-${now.month}-${now.day}';

  bool? _away;

  bool _isAway() {
    if (_away != null) return _away!;
    try {
      return ref
              .read(sharedPreferencesProvider)
              .getBool(_key(ref.read(clockProvider)())) ??
          false;
    } on Object {
      return false;
    }
  }

  void _putAway() {
    setState(() => _away = true);
    try {
      unawaited(
        ref
            .read(sharedPreferencesProvider)
            .setBool(_key(ref.read(clockProvider)()), true),
      );
    } on Object {
      // Away for this run only.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    if (_isAway()) {
      // Adding stays one tap away on the round button beside the title.
      return AtchaPressable(
        onPressed: widget.onAdd,
        semanticLabel: l10n.memoriesAdd,
        excludeChildSemantics: true,
        builder: (context, state) => Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            l10n.memoriesAdd,
            style: type.buttonSmall.copyWith(
              color: colors.textSecondary,
              decoration: TextDecoration.underline,
              decorationColor: colors.rose,
            ),
          ),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AtchaSpace.md,
        AtchaSpace.sm,
        AtchaSpace.xxs,
        AtchaSpace.sm,
      ),
      decoration: BoxDecoration(
        borderRadius: AtchaRadius.mdAll,
        // A quiet functional tone: the memories tint went muddy on wine.
        color: context.veil(0.08),
      ),
      child: Row(
        children: [
          const TopicMedal('anilar', size: 48),
          const SizedBox(width: AtchaSpace.md),
          Expanded(
            child: AtchaPressable(
              onPressed: widget.onAdd,
              semanticLabel:
                  '${memorySuggestion(Localizations.localeOf(context).languageCode, ref.read(clockProvider)())} ${l10n.memoriesAdd}',
              excludeChildSemantics: true,
              builder: (context, state) => Padding(
                padding: const EdgeInsets.symmetric(vertical: AtchaSpace.xs),
                child: Text(
                  memorySuggestion(
                    Localizations.localeOf(context).languageCode,
                    ref.read(clockProvider)(),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: type.question.copyWith(
                    fontSize: 16,
                    height: 1.22,
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
          AtchaIconButton(
            icon: AtchaIcons.close,
            semanticLabel: l10n.commonClose,
            onPressed: _putAway,
          ),
        ],
      ),
    );
  }
}

/// The end of a full gallery: the pair holding an empty frame, a line to
/// start the next memory from, and the one action.
class _AddMemoryFooter extends StatelessWidget {
  const _AddMemoryFooter({required this.onAdd, required this.now});

  final VoidCallback onAdd;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final suggestion = memorySuggestion(
      Localizations.localeOf(context).languageCode,
      now,
    );
    return PaperCard(
      hue: AtchaHue.memories,
      padding: const EdgeInsets.fromLTRB(AtchaSpace.xl, AtchaSpace.xl, 0, 0),
      borderRadius: AtchaRadius.xlAll,
      semanticLabel: '$suggestion ${l10n.memoriesAdd}',
      onPressed: onAdd,
      child: Builder(
        builder: (context) => Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: AtchaSpace.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      suggestion,
                      style: context.type.question.copyWith(
                        fontSize: 19,
                        height: 1.25,
                        color: context.colors.onPaper,
                      ),
                    ),
                    const SizedBox(height: AtchaSpace.lg),
                    ExcludeSemantics(
                      child: AtchaButton.primary(
                        label: l10n.memoriesAdd,
                        icon: AtchaIcons.addPhoto,
                        expand: false,
                        onPressed: onAdd,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const PairArt(AtchaPairArt.frame, height: 170),
          ],
        ),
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
            const PairArt(AtchaPairArt.frame, height: 240).atchaEntrance(),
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
