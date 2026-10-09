import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/app_tab.dart';
import '../../../app/router.dart';
import '../../../core/analytics/analytics.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../session/presentation/session_controller.dart';
import '../domain/discussion.dart';
import 'discussion_labels.dart';
import 'discussion_providers.dart';
import 'discussion_screen.dart';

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

    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  l10n.discussTitle,
                  style: type.title1.copyWith(color: colors.textPrimary),
                  textScaler: AtchaType.displayScaler(context),
                ),
              ),
            ),
            AtchaIconButton(
              icon: AtchaIcons.bookmark,
              style: AtchaIconButtonStyle.glass,
              size: 40,
              semanticLabel: l10n.discussSaved,
              onPressed: () => context.push(Routes.saved),
            ),
          ],
        ),
        const SizedBox(height: AtchaSpace.xs),
        Text(
          l10n.discussSubtitle,
          style: type.subhead.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AtchaSpace.lg),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: context.veil(0.06),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Row(
              children: [
                for (final f in DiscussionFilter.values) ...[
                  _HistoryFilter(
                    label: switch (f) {
                      DiscussionFilter.all => l10n.discussFilterAll,
                      DiscussionFilter.questions => l10n.discussFilterQuestions,
                      DiscussionFilter.quizzes => l10n.discussFilterQuizzes,
                      DiscussionFilter.games => l10n.discussFilterGames,
                    },
                    selected: f == _filter,
                    onPressed: () {
                      if (_filter == f) return;
                      setState(() => _filter = f);
                      if (_scroll.hasClients) _scroll.jumpTo(0);
                    },
                  ),
                  if (f != DiscussionFilter.values.last)
                    const SizedBox(width: 2),
                ],
              ],
            ),
          ),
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

/// One activity in the history as a quiet card: its type and when it last
/// moved, what it was, and the freshest thing in it — the newest message,
/// else how you both answered (or that your partner hasn't yet) — plus
/// reactions, how much you talked and an unread dot.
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
    final locale = Localizations.localeOf(context).toLanguageTag();
    final session = ref.watch(sessionProvider).value;
    final myName = (session?.me.firstName.isNotEmpty ?? false)
        ? session!.me.firstName
        : l10n.you;
    final partnerName = (session?.partner?.firstName.isNotEmpty ?? false)
        ? session!.partner!.firstName
        : l10n.partnerFallbackName;
    final (:title, :subtitle) = discussionTitle(context, s);
    String? line;
    final item = s.item;
    final last = s.lastMessage;
    if (!s.partnerDone) {
      line = l10n.discussPartnerPending(partnerName);
    } else if (last != null) {
      final body = last.body.replaceAll(RegExp(r'\s+'), ' ');
      line = last.mine
          ? l10n.discussLastMine(body)
          : l10n.discussLastPartner(partnerName, body);
    } else if (item != null && item.mine != null && item.partner != null) {
      final mine = discussionAnswerText(
        context,
        item.item,
        item.mine!,
        mine: true,
        myName: myName,
        partnerName: partnerName,
      );
      final theirs = discussionAnswerText(
        context,
        item.item,
        item.partner!,
        mine: false,
        myName: myName,
        partnerName: partnerName,
      );
      line = '${l10n.you}: $mine  ·  $partnerName: $theirs';
    } else if (s.same != null) {
      line = l10n.discussSameCount(s.same!.same, s.same!.total);
    }
    final when = _when(l10n, locale, last?.at ?? s.at, s.day);
    return AtchaPressable(
      onPressed: onOpen,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      semanticLabel: [
        discussionCategoryLabel(context, s),
        title,
        ?line,
        if (s.unread) l10n.discussUnreadSemantics,
        if (s.messageCount > 0) l10n.discussMessageCount(s.messageCount),
      ].join(', '),
      excludeChildSemantics: true,
      builder: (context, state) => Container(
        padding: const EdgeInsets.fromLTRB(
          AtchaSpace.lg,
          AtchaSpace.md + 2,
          AtchaSpace.lg,
          AtchaSpace.md + 2,
        ),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  discussionIcon(s),
                  size: AtchaIcons.scaled(context, 14),
                  color: colors.textTertiary,
                ),
                const SizedBox(width: AtchaSpace.xs + 2),
                Expanded(
                  child: Text(
                    [discussionCategoryLabel(context, s), ?when].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: type.footnote.copyWith(color: colors.textTertiary),
                  ),
                ),
                if (s.unread)
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: colors.rose,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AtchaSpace.xs + 2),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: type.headline.copyWith(color: colors.textPrimary),
            ),
            if (subtitle != null && subtitle.isNotEmpty && !s.single) ...[
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: type.footnote.copyWith(color: colors.textSecondary),
              ),
            ],
            if (line != null) ...[
              const SizedBox(height: AtchaSpace.xs + 2),
              Text(
                line,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: type.subhead.copyWith(
                  color: s.unread ? colors.textPrimary : colors.textSecondary,
                ),
              ),
            ],
            if (s.reactions.isNotEmpty || s.messageCount > 0) ...[
              const SizedBox(height: AtchaSpace.sm),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      [for (final r in s.reactions.take(6)) r.emoji].join(' '),
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                      style: const TextStyle(fontSize: 13, height: 1.2),
                      textScaler: TextScaler.noScaling,
                    ),
                  ),
                  if (s.messageCount > 0) ...[
                    Icon(
                      AtchaIcons.talk,
                      size: AtchaIcons.scaled(context, 14),
                      color: colors.textTertiary,
                    ),
                    const SizedBox(width: AtchaSpace.xs),
                    Text(
                      '${s.messageCount}',
                      style: type
                          .tabular(type.footnote)
                          .copyWith(color: colors.textSecondary),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// "14:20" today, "Dün", then "12 Eki".
  static String? _when(
    AppLocalizations l10n,
    String locale,
    DateTime? at,
    DateTime? day,
  ) {
    final moment = at?.toLocal();
    if (moment == null) {
      return day == null ? null : DateFormat.MMMd(locale).format(day);
    }
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final that = DateTime(moment.year, moment.month, moment.day);
    final diff = today.difference(that).inDays;
    if (diff == 0) return DateFormat.Hm(locale).format(moment);
    if (diff == 1) return l10n.discussYesterday;
    return DateFormat.MMMd(locale).format(moment);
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
            const SkeletonBox(height: 104, radius: AtchaRadius.lgAll),
            const SizedBox(height: AtchaSpace.md),
          ],
        ],
      ),
    );
  }
}

class _HistoryFilter extends StatelessWidget {
  const _HistoryFilter({
    required this.label,
    required this.selected,
    required this.onPressed,
  });
  final String label;
  final bool selected;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => AtchaPressable(
    onPressed: onPressed,
    selected: selected,
    inMutuallyExclusiveGroup: true,
    semanticLabel: label,
    excludeChildSemantics: true,
    minSize: const Size(0, 44),
    borderRadius: BorderRadius.circular(24),
    builder: (context, state) => AnimatedContainer(
      duration: context.motion.fast,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: selected ? context.colors.todayQuestion : Colors.transparent,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        label,
        style: context.type.subhead.copyWith(
          fontWeight: FontWeight.w600,
          color: selected
              ? context.colors.onPaper
              : context.colors.textSecondary,
        ),
      ),
    ),
  );
}
