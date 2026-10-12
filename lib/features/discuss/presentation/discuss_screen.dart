import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_tab.dart';
import '../../../app/router.dart';
import '../../../core/analytics/analytics.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/time/relative_activity_time.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../domain/discussion.dart';
import 'discussion_labels.dart';
import 'discussion_providers.dart';

/// Konuş: everything you answered together, newest first, and the
/// conversations on it. One quiet filter row; each row opens its result
/// and its thread.
class DiscussScreen extends ConsumerStatefulWidget {
  const DiscussScreen({super.key});

  @override
  ConsumerState<DiscussScreen> createState() => _DiscussScreenState();
}

class _DiscussScreenState extends ConsumerState<DiscussScreen> {
  DiscussionFilter _filter = DiscussionFilter.all;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_maybeLoadMore);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _maybeLoadMore() {
    if (!_scroll.hasClients) return;
    final p = _scroll.position;
    if (p.maxScrollExtent - p.pixels < 600) {
      unawaited(
        ref.read(discussionHistoryProvider(_filter).notifier).loadMore(),
      );
    }
  }

  void _shown() {
    unawaited(ref.read(analyticsProvider).track(AnalyticsEvent.discussOpened));
    unawaited(
      ref.read(discussionHistoryProvider(_filter).notifier).refreshIfStale(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    ref.listen(appTabProvider, (previous, next) {
      if (next == AppTab.discuss && previous != AppTab.discuss) _shown();
    });
    final history = ref.watch(discussionHistoryProvider(_filter));
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    // Same quiet header as Anılar: the title with a small scene beside it,
    // one lead line and the saved shelf as a pill.
    final stacked = MediaQuery.textScalerOf(context).scale(13) > 19.5;
    final saved = AtchaPillButton(
      label: l10n.discussSaved,
      icon: AtchaIcons.bookmark,
      glass: true,
      onPressed: () => context.push(Routes.saved),
    );
    final lead = Text(
      l10n.discussSubtitle,
      style: type.subhead.copyWith(color: colors.textSecondary),
    );
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      // The pinned bar already says "Konuş".
                      child: Text(
                        Localizations.localeOf(context).languageCode == 'en'
                            ? 'Your conversations'
                            : 'Konuşmalarınız',
                        style: type.title1.copyWith(color: colors.textPrimary),
                        textScaler: AtchaType.displayScaler(context),
                      ),
                    ),
                  ),
                  if (!stacked) ...[
                    const SizedBox(width: AtchaSpace.md),
                    const ExcludeSemantics(
                      child: SizedBox(
                        key: ValueKey('discuss-art'),
                        width: 88,
                        height: 72,
                        child: CatalogArt(
                          CatalogVisual.conversation,
                          maxHeight: 72,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AtchaSpace.md),
              if (stacked) ...[
                lead,
                const SizedBox(height: AtchaSpace.md),
                Align(alignment: Alignment.centerLeft, child: saved),
              ] else
                Row(
                  children: [
                    Expanded(child: lead),
                    const SizedBox(width: AtchaSpace.md),
                    saved,
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: AtchaSpace.lg),
        SegmentedControl<DiscussionFilter>(
          segments: [
            for (final f in DiscussionFilter.values)
              Segment(
                value: f,
                label: switch (f) {
                  DiscussionFilter.all => l10n.discussFilterAll,
                  DiscussionFilter.questions => l10n.discussFilterQuestions,
                  DiscussionFilter.quizzes => l10n.discussFilterQuizzes,
                  DiscussionFilter.games => l10n.discussFilterGames,
                },
              ),
          ],
          selected: _filter,
          onChanged: (f) {
            if (_filter == f) return;
            setState(() => _filter = f);
            if (_scroll.hasClients) _scroll.jumpTo(0);
          },
        ),
        const SizedBox(height: AtchaSpace.lg),
      ],
    );

    final List<Widget> slivers;
    final data = history.value;
    if (data == null) {
      slivers = [
        SliverToBoxAdapter(
          child: history.hasError && !history.isLoading
              ? ErrorState(
                  message: mapError(history.error!).message(l10n),
                  onRetry: () =>
                      ref.invalidate(discussionHistoryProvider(_filter)),
                )
              : const _HistorySkeleton(),
        ),
      ];
    } else if (data.rows.isEmpty) {
      slivers = [
        SliverToBoxAdapter(
          child: EmptyState(
            title: l10n.discussEmptyTitle,
            message: _filter == DiscussionFilter.all
                ? l10n.discussEmptyBody
                : l10n.discussEmptyFilteredBody,
            art: const AtchaArt(AtchaArtwork.sharedHistory, maxHeight: 170),
          ),
        ),
      ];
    } else {
      slivers = [
        SliverList.separated(
          itemCount: data.rows.length,
          separatorBuilder: (context, _) =>
              const SizedBox(height: AtchaSpace.sm + 2),
          itemBuilder: (context, i) => _HistoryRow(
            summary: data.rows[i],
            onOpen: () => context.push(Routes.discussion(data.rows[i].id)),
          ),
        ),
        if (data.loadingMore || data.moreError != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: AtchaSpace.lg),
              child: data.moreError != null
                  ? TextButton(
                      onPressed: () => ref
                          .read(discussionHistoryProvider(_filter).notifier)
                          .loadMore(),
                      child: Text(l10n.commonRetry),
                    )
                  : const Center(child: AtchaPairLoader()),
            ),
          ),
      ];
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: AtchaRefresh(
          onRefresh: () =>
              ref.read(discussionHistoryProvider(_filter).notifier).refresh(),
          child: CustomScrollView(
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  AtchaSpace.gutter,
                  AtchaSpace.lg,
                  AtchaSpace.gutter,
                  AtchaSpace.x3l + bottomInset,
                ),
                sliver: SliverReadable(
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      SliverToBoxAdapter(child: header),
                      ...slivers,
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

/// A compact history row: title, last activity time and unread marker.
/// Answers, reactions and messages remain available in its detail screen.
class _HistoryRow extends ConsumerWidget {
  const _HistoryRow({required this.summary, required this.onOpen});

  final DiscussionSummary summary;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final s = summary;
    final title = discussionTitle(context, s).title;
    final at = s.partnerActionAt ?? s.lastMessage?.at ?? s.at ?? s.day;
    return AtchaPressable(
      onPressed: onOpen,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      semanticLabel: [
        discussionCategoryLabel(context, s),
        title,
        if (s.unread) l10n.discussUnreadSemantics,
        if (s.messageCount > 0) l10n.discussMessageCount(s.messageCount),
      ].join(', '),
      excludeChildSemantics: true,
      builder: (context, state) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.lgAll,
          color: state.highlighted
              ? context.veil(0.08)
              : colors.surfaceElevated.withValues(alpha: 0.42),
          border: Border.all(
            color: s.unread
                ? colors.rose.withValues(alpha: 0.4)
                : colors.borderSubtle,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: type.headline.copyWith(color: colors.textPrimary),
                  ),
                  if (at != null) ...[
                    const SizedBox(height: 4),
                    RelativeActivityLabel(at: at),
                  ],
                ],
              ),
            ),
            if (s.unread) ...[
              const SizedBox(width: 12),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: colors.rose,
                  shape: BoxShape.circle,
                ),
              ),
            ],
            const SizedBox(width: 10),
            Icon(AtchaIcons.forward, size: 16, color: colors.textTertiary),
          ],
        ),
      ),
    );
  }
}

class _HistorySkeleton extends StatelessWidget {
  const _HistorySkeleton();

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      child: Column(
        children: [
          for (var i = 0; i < 4; i++) ...[
            const SkeletonBox(height: 76, radius: AtchaRadius.lgAll),
            const SizedBox(height: AtchaSpace.md),
          ],
        ],
      ),
    );
  }
}
