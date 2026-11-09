import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_tab.dart';
import '../../../app/router.dart';
import '../../../app/top_actions.dart';
import '../../../core/analytics/analytics.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/time/clock.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../saved/domain/saved_item.dart';
import '../../saved/presentation/saved_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../data/history_repository.dart';
import '../domain/memory.dart';
import '../domain/memory_albums.dart';
import 'answer_echo.dart';
import 'memory_providers.dart';
import 'memory_resurfacing.dart';
import 'memory_suggestions.dart';
import 'widgets/history_plates.dart';
import 'widgets/history_widgets.dart';
import 'widgets/memory_albums_shelf.dart';

/// Geçmiş (the board's frame): "Geçmiş" and the plus, a line under it, the
/// taped "Bir an ekleyin" paper with the pair, then the months with their
/// photo plates, newest first. A plate is a memory (its photo, or its object
/// when it has none) or a day on which one of you saved a conversation.
///
/// A tab root: kept alive across tab switches, and lazy (only the rows on
/// screen are built, so photos further down are neither signed nor decoded
/// until they scroll in).
class MemoriesScreen extends ConsumerStatefulWidget {
  const MemoriesScreen({super.key});

  @override
  ConsumerState<MemoriesScreen> createState() => _MemoriesScreenState();
}

/// Albums (the filter row) appear once the archive is a real gallery.
const int _albumsFrom = 12;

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

    // The page in three parts: what sits in the gutter above the tiles, the
    // tiles (edge to edge), and what follows them.
    final List<Widget> lead;
    Widget? plates;
    var tail = <Widget>[];
    if (memories == null) {
      lead = [
        SliverToBoxAdapter(
          child: async.hasError && !async.isLoading
              ? ErrorState(
                  title: l10n.memoriesLoadErrorTitle,
                  message: mapError(async.error!).message(l10n),
                  onRetry: () => ref.invalidate(memoriesProvider),
                )
              : const _PlateSkeleton(),
        ),
      ];
    } else if (memories.isEmpty && days.isEmpty) {
      lead = [
        SliverToBoxAdapter(child: _EmptyInvite(onAdd: add)),
        const SliverToBoxAdapter(child: AnswerEchoPaper()),
      ];
    } else {
      final start = session?.couple?.relationshipStart;
      final albums = albumsFor(memories, start);
      final album = albums.contains(_album) ? _album : null;
      final rewind = rewindYears(start, ref.read(clockProvider)());
      final rewindAlbum = rewind == null ? null : MemoryAlbum.year(rewind);
      final shown = album == null
          ? memories
          : [
              for (final m in memories)
                if (album.contains(m, start)) m,
            ];
      lead = [
        SliverToBoxAdapter(child: _PromptPaper(onAdd: add)),
        const SliverToBoxAdapter(child: AnswerEchoPaper()),
        if (rewindAlbum != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 22),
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
        if (memories.length >= _albumsFrom)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 18),
              child: MemoryAlbumsShelf(
                albums: albums,
                counts: {
                  for (final a in albums)
                    a: memories.where((m) => a.contains(m, start)).length,
                },
                selected: album,
                onSelect: (a) => setState(() => _album = a),
              ),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 6)),
      ];
      plates = SliverHistoryPlates(
        // An album shows its memories only (no saved-conversation days).
        entries: [
          for (final m in shown) PlateEntry.memory(m),
          if (album == null)
            for (final d in days)
              if (d.learned != null) PlateEntry.day(d),
        ],
        partnerName: partnerName ?? l10n.partnerFallbackName,
        onOpenMemory: (m) => context.push(Routes.memory(m.id)),
        onOpenDay: (d) =>
            context.push(Routes.discussion(d.learned!.activityId, recap: true)),
      );
      tail = [
        if (album != null && ref.read(memoriesProvider.notifier).hasMore)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l10n.albumOlderHint,
                textAlign: TextAlign.center,
                style: AtType.cap.copyWith(color: context.at.ivory3),
              ),
            ),
          ),
        if (ref.read(memoriesProvider.notifier).hasMore ||
            ref.read(historyProvider.notifier).hasMore)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Center(
                child: AtButton(
                  label: l10n.memoriesOlder,
                  kind: AtButtonKind.ghost,
                  small: true,
                  expand: false,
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
            ),
          ),
      ];
    }

    final inset = MediaQuery.paddingOf(context);
    final width = MediaQuery.sizeOf(context).width;
    final gutter = math.max(24.0, (width - AtchaSpace.hub) / 2);
    return Scaffold(
      body: AtchaRefresh(
        onRefresh: refresh,
        edgeOffset: inset.top + AtTabHeader.bar,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            AtTabHeader(
              title: l10n.navTimeline,
              side: gutter,
              leading: const BellTopButton(scope: 'timeline'),
              trailing: AtIconButton(
                AtIcons.plus,
                key: const ValueKey('memories-add'),
                semanticLabel: l10n.memoriesAdd,
                onPressed: add,
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: gutter),
              sliver: SliverMainAxisGroup(
                slivers: [
                  SliverToBoxAdapter(child: _Subtitle()),
                  ...lead,
                ],
              ),
            ),
            // The tiles reach the edges of the screen (on a wide window, the
            // edges of the column).
            if (plates != null)
              SliverReadable(
                maxWidth: width < AtchaSpace.hub ? width : AtchaSpace.hub,
                sliver: plates,
              ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                gutter,
                0,
                gutter,
                inset.bottom + 26,
              ),
              sliver: SliverMainAxisGroup(slivers: tail),
            ),
          ],
        ),
      ),
    );
  }
}

/// The quiet line under the page's title.
class _Subtitle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        l10n.memoriesSubtitle,
        style: AtType.small.copyWith(color: context.at.ivory2),
      ),
    );
  }
}

/// The memory idea at the top of Geçmiş: a different line every eight hours
/// on a taped paper with the pair reading their album. Pressing it adds.
class _PromptPaper extends ConsumerWidget {
  const _PromptPaper({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final at = context.at;
    final suggestion = memorySuggestion(
      Localizations.localeOf(context).languageCode,
      ref.read(clockProvider)(),
    );
    return AtPaper(
      key: const ValueKey('memories-prompt'),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      tapes: const [AtTapeSpec(AtHue.kraft, right: 26, tilt: 4)],
      onPressed: onAdd,
      semanticLabel: '$suggestion ${l10n.memoriesAdd}',
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AtEyebrow(l10n.memoriesPromptEyebrow, onPaper: true),
                const SizedBox(height: 4),
                Text(
                  suggestion,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: AtType.lead.copyWith(
                    fontSize: 18,
                    height: 23 / 18,
                    color: at.ink,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // The pair reading their album: art beside the words, never on them.
          Image.asset(
            AtchaLove.album.asset,
            height: 84,
            excludeFromSemantics: true,
          ),
        ],
      ),
    );
  }
}

/// No memories yet: the same taped paper, larger, with the album scene and
/// one invitation.
class _EmptyInvite extends StatelessWidget {
  const _EmptyInvite({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PromptPaperFrame(
          child: Column(
            children: [
              Image.asset(
                AtchaLove.album.asset,
                height: 150,
                excludeFromSemantics: true,
              ),
              const SizedBox(height: 14),
              Semantics(
                header: true,
                child: Text.rich(
                  atRich(
                    l10n.memoriesEmptyHeadline,
                    AtType.h3.copyWith(color: at.ink),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.memoriesEmptyBody,
                textAlign: TextAlign.center,
                style: AtType.small.copyWith(color: at.ink2),
              ),
              const SizedBox(height: 20),
              AtButton(label: l10n.memoriesEmptyAction, onPressed: onAdd),
            ],
          ),
        ),
      ],
    );
  }
}

class _PromptPaperFrame extends StatelessWidget {
  const _PromptPaperFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => AtPaper(
    padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
    tapes: const [AtTapeSpec(AtHue.kraft, left: 24, tilt: -3)],
    child: child,
  );
}

/// The plates' shape while they load: a big plate beside two small ones.
class _PlateSkeleton extends StatelessWidget {
  const _PlateSkeleton();

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      child: LayoutBuilder(
        builder: (context, constraints) {
          const gap = 12.0;
          final col = (constraints.maxWidth - gap) / 2;
          final small = math.min(col * .536, 150.0);
          final radius = BorderRadius.circular(14);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SkeletonBox(
                height: 116,
                radius: BorderRadius.all(Radius.circular(22)),
              ),
              const SizedBox(height: 22),
              const SkeletonBox(width: 120, height: 16),
              const SizedBox(height: gap),
              Row(
                children: [
                  SkeletonBox(
                    width: col,
                    height: small * 2 + gap,
                    radius: radius,
                  ),
                  const SizedBox(width: gap),
                  Column(
                    children: [
                      SkeletonBox(width: col, height: small, radius: radius),
                      const SizedBox(height: gap),
                      SkeletonBox(width: col, height: small, radius: radius),
                    ],
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
