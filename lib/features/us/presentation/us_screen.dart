import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../insights/presentation/insights_providers.dart';
import '../../saved/presentation/saved_providers.dart';
import '../../session/domain/session_snapshot.dart';
import '../../session/presentation/avatar_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../domain/us_catalog.dart';
import 'us_providers.dart';
import 'widgets/biz_hero.dart';
import 'widgets/biz_sections.dart';
import 'widgets/timeline_row_views.dart';
import 'widgets/timeline_states.dart';

/// The widest Biz gets: a journal column, centered on wide screens.
const double bizMaxWidth = 720;

/// Biz: the couple's private space, and what accumulates in it. The two of
/// you and your day count on top; then what is coming up, your photos,
/// notes about you, the answers you kept; then the whole story, month by
/// month, with its milestones set in.
class UsScreen extends ConsumerWidget {
  const UsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).value;
    return Scaffold(
      body: switch (session) {
        null => const SizedBox.shrink(),
        final s => _BizSpace(session: s),
      },
    );
  }
}

/// Horizontal inset: the screen gutter, or more on wide screens so the
/// journal keeps its column.
double _sideInset(BuildContext context) => math.max(
  AtchaSpace.gutter,
  (MediaQuery.sizeOf(context).width - bizMaxWidth) / 2,
);

class _BizSpace extends ConsumerWidget {
  const _BizSpace({required this.session});

  final SessionSnapshot session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final connected = session.isConnected;
    final clock = ref.watch(usCoupleClockProvider);
    final online = ref.watch(isOnlineProvider);
    final side = _sideInset(context);
    final yourImage = ref.watch(myAvatarImageProvider);
    final partnerImage = ref.watch(partnerAvatarImageProvider);
    final today = ref.watch(usTodayProvider);
    final partnerName = session.partner?.firstName;

    // Read for everyone: a solo space keeps its own memories (they move into
    // the shared space when the partner joins), so the strip must show them.
    // The story below is the couple's and stays connected-only.
    final timeline = ref.watch(usTimelineProvider);
    final stale = timeline.value?.stale ?? false;
    final timelineController = ref.read(usTimelineProvider.notifier);
    final controller = connected ? timelineController : null;

    Future<void> openDates() async {
      await context.push(Routes.importantDates);
      ref.invalidate(usUpcomingDatesProvider);
    }

    void openSettings() => context.push(Routes.settings);
    void addMemory() => context.push(Routes.newMemory);
    void openMemory(String id) => context.push(Routes.memory(id));

    Widget padded(Widget child) => Padding(
      padding: EdgeInsets.symmetric(horizontal: side),
      child: child,
    );
    SliverToBoxAdapter box(Widget child) => SliverToBoxAdapter(child: child);
    Widget sectionGap() => const SizedBox(height: atchaSectionGap);

    final dates = ref.watch(usUpcomingDatesProvider);
    final sections = <Widget>[
      // ── Yaklaşan ──
      sectionGap(),
      padded(
        SectionHeader(
          title: l10n.usUpcomingTitle,
          actionLabel: l10n.usDatesLink,
          onAction: openDates,
        ),
      ),
      const SizedBox(height: AtchaSpace.md),
      UpcomingDatesShelf(
        dates: dates.value,
        today: today,
        side: side,
        onOpenDates: openDates,
      ),
      // ── Anılar ──
      sectionGap(),
      padded(
        SectionHeader(
          title: l10n.usMemoriesTitle,
          actionLabel: l10n.commonSeeAll,
          onAction: () => context.push(Routes.memories),
        ),
      ),
      const SizedBox(height: AtchaSpace.md),
      MemoriesStrip(
        memories: timeline.hasValue
            ? timeline.value!.recentMemories
            : (timeline.hasError ? const [] : null),
        side: side,
        onOpenMemory: openMemory,
        onAddMemory: addMemory,
        emptyBody: connected ? null : l10n.usMemoriesSoloBody,
      ),
      if (connected) ...[
        // ── Sizden notlar ──
        sectionGap(),
        padded(
          SectionHeader(
            title: l10n.usInsightsTitle,
            actionLabel: l10n.commonSeeAll,
            onAction: () => context.push(Routes.insights),
          ),
        ),
        const SizedBox(height: AtchaSpace.md),
        padded(
          InsightsTeaser(
            overview: ref.watch(insightsOverviewProvider),
            onOpen: () => context.push(Routes.insights),
          ),
        ),
        // ── Kaydedilenler ──
        sectionGap(),
        padded(
          SectionHeader(
            title: l10n.savedTitle,
            actionLabel: l10n.commonSeeAll,
            onAction: () => context.push(Routes.saved),
          ),
        ),
        const SizedBox(height: AtchaSpace.md),
        padded(
          _SavedSection(
            yourName: session.me.firstName,
            partnerName: partnerName ?? l10n.partnerFallbackName,
            yourImage: yourImage,
            partnerImage: partnerImage,
          ),
        ),
      ],
    ];

    final slivers = <Widget>[
      SliverSafeArea(
        bottom: false,
        sliver: SliverPadding(
          padding: EdgeInsets.fromLTRB(side, AtchaSpace.lg, side, 0),
          sliver: box(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BizTabHeader(
                  yourName: session.me.firstName,
                  partnerName: partnerName,
                  yourImage: yourImage,
                  partnerImage: partnerImage,
                  onAvatarsPressed: openSettings,
                  onAddMemory: addMemory,
                ),
                BizHero(
                  yourName: session.me.firstName,
                  partnerName: partnerName,
                  yourImage: yourImage,
                  partnerImage: partnerImage,
                  clock: clock,
                  onAvatarsPressed: openSettings,
                ),
              ],
            ),
          ),
        ),
      ),
      if (connected && (!online || stale))
        box(
          padded(
            Padding(
              padding: const EdgeInsets.only(bottom: AtchaSpace.md),
              child: StatusLine(
                kind: StatusKind.offline,
                label: l10n.usOfflineNote,
              ),
            ),
          ),
        ),
      if (!connected) box(padded(const _SoloInvite())),
      box(Column(children: sections)),
      if (controller != null) ..._story(context, ref, side, controller),
      SliverToBoxAdapter(
        child: SizedBox(
          height:
              AtchaSpace.navBarHeight +
              AtchaSpace.x3l +
              MediaQuery.paddingOf(context).bottom,
        ),
      ),
    ];

    final scroll = CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: slivers,
    );
    return AtchaRefresh(onRefresh: timelineController.refresh, child: scroll);
  }

  /// "Hikâyemiz": the timeline, with its loading, error, empty and paging
  /// states.
  List<Widget> _story(
    BuildContext context,
    WidgetRef ref,
    double side,
    UsTimelineController controller,
  ) {
    final l10n = context.l10n;
    final view = ref.watch(usTimelineViewProvider);
    final catalog = ref.watch(usCatalogProvider).value ?? UsCatalog.empty;
    final data = view.value;
    Widget padded(Widget child) => SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: side),
      sliver: SliverToBoxAdapter(child: child),
    );

    return [
      padded(
        Padding(
          padding: const EdgeInsets.only(top: atchaSectionGap),
          child: SectionHeader(
            title: l10n.usStoryTitle,
            subtitle: l10n.usStorySubtitle,
          ),
        ),
      ),
      if (data != null) ...[
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: side),
          sliver: SliverList.builder(
            itemCount: data.rows.length,
            itemBuilder: (context, i) {
              final row = data.rows[i];
              return TimelineRowView(
                key: ValueKey(row.key),
                row: row,
                catalog: catalog,
                partnerName: session.partner?.firstName,
                onOpenAnswers: (id) => context.push(Routes.answer(id)),
                onOpenMemory: (id) => context.push(Routes.memory(id)),
                onOpenGame: (id) => context.push(Routes.session(id)),
                onOpenIdeas: () => context.push(Routes.dateIdeas),
                onOpenGuide: (id) => context.push(Routes.guideSession(id)),
              );
            },
          ),
        ),
        if (data.isEmpty && !data.hasMore)
          padded(
            Padding(
              padding: const EdgeInsets.only(top: AtchaSpace.xl),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.usNewCoupleMessage,
                          style: context.type.body.copyWith(
                            color: context.colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AtchaSpace.lg),
                        AtchaButton.secondary(
                          label: l10n.usNewCoupleAction,
                          onPressed: () => context.go(Routes.today),
                          expand: false,
                          compact: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AtchaSpace.md),
                  const ArtObject(AtchaObject.openBook, size: 80),
                ],
              ),
            ),
          ),
        if (data.loadMoreError case final failure?)
          padded(
            Padding(
              padding: const EdgeInsets.only(top: AtchaSpace.x2l),
              child: ErrorState(
                compact: true,
                message: failure.message(l10n),
                onRetry: controller.loadMore,
              ),
            ),
          )
        else if (data.hasMore)
          padded(
            TimelineLoadMore(
              onLoadMore: controller.loadMore,
              loadedCount: data.rows.length,
            ),
          ),
      ] else if (view.hasError && !view.isLoading)
        padded(
          Padding(
            padding: const EdgeInsets.only(top: AtchaSpace.x2l),
            child: ErrorState(
              title: l10n.usLoadErrorTitle,
              message: mapError(view.error!).message(l10n),
              onRetry: controller.retry,
            ),
          ),
        )
      else
        padded(const TimelineSkeleton()),
    ];
  }
}

/// The saved teaser, or an invitation to keep a first answer.
class _SavedSection extends ConsumerWidget {
  const _SavedSection({
    required this.yourName,
    required this.partnerName,
    this.yourImage,
    this.partnerImage,
  });

  final String yourName;
  final String partnerName;
  final ImageProvider? yourImage;
  final ImageProvider? partnerImage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(savedItemsProvider);
    final l10n = context.l10n;
    final items = saved.value?.items;
    if (items == null) {
      return saved.isLoading
          ? Skeleton(child: SkeletonBox.lines(4))
          : const SizedBox.shrink();
    }
    if (items.isEmpty) {
      return GlassSurface(
        padding: const EdgeInsets.all(AtchaSpace.lg),
        child: Row(
          children: [
            const ArtObject(AtchaObject.bookmark, size: 56),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.usSavedEmptyTitle,
                    style: context.type.subhead.copyWith(
                      color: context.colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AtchaSpace.xxs),
                  Text(
                    l10n.usSavedEmptyBody,
                    style: context.type.footnote.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return SavedTeaser(
      saved: items.first,
      count: items.length,
      yourName: yourName,
      partnerName: partnerName,
      yourImage: yourImage,
      partnerImage: partnerImage,
      onOpen: () => context.push(Routes.saved),
    );
  }
}

/// Before a partner joins: the space is introduced on paper, with one way
/// in. Dates and memories below can already be started.
class _SoloInvite extends StatelessWidget {
  const _SoloInvite();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PaperCard(
      tilt: -0.006,
      child: Builder(
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AtchaArtWindow(
              AtchaArtwork.invite,
              height: 140,
              fallback: Center(
                child: AtchaScene(AtchaIllustration.connect, height: 140),
              ),
            ),
            const SizedBox(height: AtchaSpace.md),
            Text(
              l10n.usSoloTitle,
              style: context.type.title2.copyWith(color: context.ink),
            ),
            const SizedBox(height: AtchaSpace.sm),
            Text(
              l10n.usSoloMessage,
              style: context.type.callout.copyWith(color: context.inkSecondary),
            ),
            const SizedBox(height: AtchaSpace.xl),
            AtchaButton.primary(
              label: l10n.usSoloAction,
              icon: AtchaIcons.send,
              onPressed: () => context.push(Routes.connect),
            ),
          ],
        ),
      ),
    );
  }
}
