import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_tab.dart';
import '../../../app/router.dart';
import '../../../core/analytics/analytics.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../together/presentation/talk_topic_sheet.dart';
import '../domain/discussion.dart';
import 'discussion_providers.dart';
import 'widgets/konus_row.dart';
import 'widgets/talk_topic_cards.dart';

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

    // A short header, so the first conversation is on the first screen: the
    // title, the saved shelf as a round button, then the filters.
    final saved = AtchaIconButton(
      icon: AtchaIcons.bookmark,
      semanticLabel: l10n.discussSaved,
      style: AtchaIconButtonStyle.glass,
      onPressed: () => context.push(Routes.saved),
    );
    // "Konuşalım mı?": something to talk about, in your words or at a time.
    final add = AtchaIconButton(
      key: const ValueKey('konus-add-topic'),
      icon: AtchaIcons.edit,
      semanticLabel: l10n.talkAddSemantics,
      style: AtchaIconButtonStyle.glass,
      onPressed: () => unawaited(showTalkTopicSheet(context)),
    );
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.xs),
          // The two round buttons take their share; the title gets the rest
          // and eases back at large text before a word would break.
          child: LayoutBuilder(
            builder: (context, constraints) {
              const buttons = 44.0 * 2 + AtchaSpace.sm * 2;
              final title = context.l10n.discussConversations;
              return Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      // The pinned bar already says "Konuş".
                      child: Text(
                        title,
                        style: type.pageTitle.copyWith(
                          color: colors.textPrimary,
                        ),
                        textScaler: AtchaType.wordSafeDisplayScaler(
                          context,
                          text: title,
                          style: type.pageTitle,
                          maxWidth: constraints.maxWidth - buttons,
                        ),
                      ),
                    ),
                  ),
                  add,
                  const SizedBox(width: AtchaSpace.sm),
                  saved,
                ],
              );
            },
          ),
        ),
        const SizedBox(height: AtchaSpace.md),
        // What needs you first (unread), then the kinds.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: [
              for (final f in DiscussionFilter.values) ...[
                AtchaChip(
                  key: ValueKey('konus-filter-${f.wire}'),
                  label: switch (f) {
                    DiscussionFilter.all => l10n.discussFilterAll,
                    DiscussionFilter.unread => l10n.konusFilterUnread,
                    DiscussionFilter.questions => l10n.discussFilterQuestions,
                    DiscussionFilter.quizzes => l10n.discussFilterQuizzes,
                    DiscussionFilter.games => l10n.discussFilterGames,
                  },
                  selected: _filter == f,
                  onPressed: () {
                    if (_filter == f) return;
                    setState(() => _filter = f);
                    if (_scroll.hasClients) _scroll.jumpTo(0);
                  },
                ),
                const SizedBox(width: AtchaSpace.sm),
              ],
            ],
          ),
        ),
        const SizedBox(height: AtchaSpace.md),
        // What you saved to talk about, as paper cards (only on Tümü).
        if (_filter == DiscussionFilter.all) const TalkTopicsSection(),
        // The newest conversation on the left, the couple standing on the
        // list on the right.
        if (history.value?.rows case final rows? when rows.isNotEmpty)
          LoveBand(
            love: pickLove(LoveSpot.discuss, loveClock()),
            child: Padding(
              padding: const EdgeInsets.only(bottom: AtchaSpace.sm),
              child: KonusLatest(
                summary: rows.first,
                onOpen: () => context.push(Routes.discussion(rows.first.id)),
              ),
            ),
          ),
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
            art: const LoveScene(
              LoveSpot.discussEnd,
              height: 150,
              settle: false,
            ),
          ),
        ),
      ];
    } else {
      slivers = [
        // The newest one sits beside the couple above; the rest follow.
        SliverList.builder(
          itemCount: data.rows.length - 1,
          itemBuilder: (context, i) => KonusRow(
            summary: data.rows[i + 1],
            onOpen: () => context.push(Routes.discussion(data.rows[i + 1].id)),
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
        // The list ends with the two of you curled up.
        const SliverToBoxAdapter(child: LoveInterlude(LoveSpot.discussEnd)),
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
                      if (_filter == DiscussionFilter.all)
                        SliverToBoxAdapter(
                          child: KonusPinsSection(
                            onOpen: (id, source) {
                              unawaited(
                                ref
                                    .read(analyticsProvider)
                                    .track(
                                      AnalyticsEvent.konusPinOpened,
                                      props: {AnalyticsProp.source: source},
                                    ),
                              );
                              unawaited(context.push(Routes.discussion(id)));
                            },
                          ),
                        ),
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
