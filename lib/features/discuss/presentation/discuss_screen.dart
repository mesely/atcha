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
/// conversations on it, as the Atölye board draws it: the title with the
/// pencil, one line, tonight's taped paper with the two of you standing on
/// its corner, then the conversations. Each row opens its result and its
/// thread.
class DiscussScreen extends ConsumerStatefulWidget {
  const DiscussScreen({super.key});

  @override
  ConsumerState<DiscussScreen> createState() => _DiscussScreenState();
}

class _DiscussScreenState extends ConsumerState<DiscussScreen> {
  DiscussionFilter _filter = DiscussionFilter.all;
  final _scroll = ScrollController();

  /// Below this many conversations the filters would only add noise (the
  /// board's inbox is a short list); above it they appear.
  static const _filtersFrom = 7;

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

  void _open(String id, {String? pinSource}) {
    if (pinSource != null) {
      unawaited(
        ref
            .read(analyticsProvider)
            .track(
              AnalyticsEvent.konusPinOpened,
              props: {AnalyticsProp.source: pinSource},
            ),
      );
    }
    unawaited(context.push(Routes.discussion(id)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    ref.listen(appTabProvider, (previous, next) {
      if (next == AppTab.discuss && previous != AppTab.discuss) _shown();
    });
    final history = ref.watch(discussionHistoryProvider(_filter));
    final pins = ref.watch(konusPinsProvider).value;
    final data = history.value;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    // What waits for you comes first (no heading: its row already says
    // whose turn it is), then the rest, each conversation once.
    final turn = _filter == DiscussionFilter.all
        ? (pins?.turn ?? const <DiscussionSummary>[])
        : const <DiscussionSummary>[];
    final turnIds = {for (final r in turn) r.id};
    final rows = data == null
        ? const <DiscussionSummary>[]
        : [
            ...turn,
            for (final r in data.rows)
              if (!turnIds.contains(r.id)) r,
          ];
    final hasTopics =
        _filter == DiscussionFilter.all &&
        TalkTopicsSection.openOf(pins).isNotEmpty;
    final empty =
        data != null &&
        rows.isEmpty &&
        _filter == DiscussionFilter.all &&
        !hasTopics;
    final showFilters =
        _filter != DiscussionFilter.all ||
        rows.length >= _filtersFrom ||
        (data?.hasMore ?? false);

    final title = Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  l10n.navDiscuss,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AtType.h1.copyWith(
                    fontSize: 38,
                    height: 44 / 38,
                    color: at.ivory,
                  ),
                  textScaler: AtchaType.displayScaler(context),
                ),
              ),
            ),
            // "Konuşalım mı?": something to talk about, in your words or at
            // a time.
            AtIconButton(
              AtIcons.edit,
              key: const ValueKey('konus-add-topic'),
              semanticLabel: l10n.talkAddSemantics,
              onPressed: () => unawaited(showTalkTopicSheet(context)),
            ),
          ],
        ),
      ),
    );

    final filters = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          for (final f in DiscussionFilter.values) ...[
            AtChip(
              switch (f) {
                DiscussionFilter.all => l10n.discussFilterAll,
                DiscussionFilter.unread => l10n.konusFilterUnread,
                DiscussionFilter.questions => l10n.discussFilterQuestions,
                DiscussionFilter.quizzes => l10n.discussFilterQuizzes,
                DiscussionFilter.games => l10n.discussFilterGames,
              },
              key: ValueKey('konus-filter-${f.wire}'),
              on: _filter == f,
              hue: AtHue.rose,
              onPressed: () {
                if (_filter == f) return;
                setState(() => _filter = f);
                if (_scroll.hasClients) _scroll.jumpTo(0);
              },
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );

    final savedLink = Padding(
      padding: const EdgeInsets.only(top: 20),
      child: AtLink(
        l10n.konusSavedLink,
        key: const ValueKey('konus-saved'),
        onPressed: () => unawaited(context.push(Routes.saved)),
      ),
    );

    final List<Widget> body;
    if (data == null) {
      body = [
        if (history.hasError && !history.isLoading)
          ErrorState(
            message: mapError(history.error!).message(l10n),
            onRetry: () => ref.invalidate(discussionHistoryProvider(_filter)),
          )
        else
          const _HistorySkeleton(),
      ];
    } else if (empty) {
      body = [_KonusEmpty(savedLink: savedLink)];
    } else {
      body = [
        // The board's order: the line, then the paper, then the rows.
        Padding(
          padding: EdgeInsets.only(bottom: hasTopics ? 46 : 14),
          child: Text(
            l10n.konusLead,
            style: AtType.small.copyWith(color: at.ivory2),
          ),
        ),
        if (hasTopics) const TalkTopicsSection(),
        if (showFilters)
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 6),
            child: filters,
          ),
        if (rows.isEmpty && !hasTopics)
          Padding(
            padding: const EdgeInsets.only(top: 28),
            child: Text(
              l10n.konusFilterEmpty,
              style: AtType.small.copyWith(color: at.ivory2),
            ),
          ),
        for (final (i, r) in rows.indexed)
          KonusRow(
            key: ValueKey('konus-row-${r.id}'),
            summary: r,
            divider: i < rows.length - 1 || data.hasMore,
            onOpen: () =>
                _open(r.id, pinSource: turnIds.contains(r.id) ? 'turn' : null),
          ),
        if (data.loadingMore || data.moreError != null)
          Padding(
            padding: const EdgeInsets.only(top: 18),
            child: data.moreError != null
                ? Center(
                    child: AtLink(
                      l10n.commonRetry,
                      onPressed: () => unawaited(
                        ref
                            .read(discussionHistoryProvider(_filter).notifier)
                            .loadMore(),
                      ),
                    ),
                  )
                : const Center(child: AtchaPairLoader()),
          ),
        savedLink,
      ];
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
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
                padding: EdgeInsets.fromLTRB(24, 0, 24, bottomInset + 26),
                sliver: SliverReadable(
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [title, ...body],
                    ),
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

/// The empty Konuş: the pair under a blanket on their couch in an arch, one
/// serif line, why, and one cream button to the day's question.
class _KonusEmpty extends StatelessWidget {
  const _KonusEmpty({required this.savedLink});

  final Widget savedLink;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    return Column(
      children: [
        // The title row already keeps 6 under it; the board's gap is 70.
        const SizedBox(height: 64),
        AtStage(
          arch: true,
          wall: at.hue(AtHue.rose).felt,
          floor: const Color(0x33000000),
          width: 210,
          height: 250,
          sceneHeightFactor: 182 / 250,
          sceneBottomFactor: .07,
          scene: ExcludeSemantics(
            child: Image.asset(
              AtchaLove.blanket.asset,
              height: 182,
              gaplessPlayback: true,
            ),
          ),
        ),
        const SizedBox(height: 26),
        Semantics(
          header: true,
          child: Text(
            l10n.konusEmptyTitle,
            textAlign: TextAlign.center,
            style: AtType.h3.copyWith(color: at.ivory),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 270),
          child: Text(
            l10n.konusEmptyBody,
            textAlign: TextAlign.center,
            style: AtType.small.copyWith(color: at.ivory2),
          ),
        ),
        const SizedBox(height: 26),
        SizedBox(
          width: 220,
          child: AtButton(
            key: const ValueKey('konus-empty-action'),
            label: l10n.konusEmptyAction,
            kind: AtButtonKind.canvas,
            onPressed: () => context.go(Routes.today),
          ),
        ),
        savedLink,
      ],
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
          const SizedBox(height: 14),
          for (var i = 0; i < 4; i++)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 13),
              child: Row(
                children: [
                  SkeletonBox(
                    width: 50,
                    height: 50,
                    radius: BorderRadius.all(Radius.circular(25)),
                  ),
                  SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SkeletonBox(width: 150, height: 14),
                        SizedBox(height: 8),
                        SkeletonBox(height: 12),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
