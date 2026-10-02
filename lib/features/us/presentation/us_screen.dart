import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/design.dart';
import '../../dates/domain/important_date.dart';
import '../../dates/presentation/important_dates_screen.dart';
import '../../session/domain/session_snapshot.dart';
import '../../session/presentation/session_controller.dart';
import '../domain/us_catalog.dart';
import 'us_providers.dart';
import 'widgets/timeline_row_views.dart';
import 'widgets/timeline_states.dart';
import 'widgets/us_header.dart';

/// Biz: the couple's private space. A calm header (the day count and the
/// next date on the horizon) over one timeline that gathers everything they
/// made together, month by month, with milestones set into it.
class UsScreen extends ConsumerWidget {
  const UsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).value;
    return Scaffold(
      backgroundColor: context.colors.backgroundPrimary,
      body: switch (session) {
        null => const SizedBox.shrink(),
        final s when s.isConnected => _CoupleSpace(session: s),
        final s => _SoloSpace(session: s),
      },
    );
  }
}

/// Horizontal inset: the screen gutter, or more on wide screens so text
/// keeps a readable measure.
double _sideInset(BuildContext context) => math.max(
  AtchaSpace.gutter,
  (MediaQuery.sizeOf(context).width - AtchaSpace.readable) / 2,
);

Widget _padded(BuildContext context, Widget child) => SliverPadding(
  padding: EdgeInsets.symmetric(horizontal: _sideInset(context)),
  sliver: SliverToBoxAdapter(child: child),
);

const _soloAlignment = AlignmentDirectional(-1, -0.35);

/// How far ahead an important date replaces the milestone horizon.
const _upcomingWindowDays = 30;

/// The soonest important date within [_upcomingWindowDays], in words.
String? _upcoming(
  BuildContext context,
  List<ImportantDate>? dates,
  DateTime today,
) {
  if (dates == null || dates.isEmpty) return null;
  final next = sortByNext(dates, today).first;
  final day = next.nextOccurrence(today);
  if (day == null) return null;
  final days = daysBetween(today, day);
  if (days > _upcomingWindowDays) return null;
  final l10n = context.l10n;
  return l10n.usHorizonImportant(
    next.title,
    distanceText(l10n, Distance.of(days)),
  );
}

void _openSettings(BuildContext context) => context.push(Routes.settings);

class _CoupleSpace extends ConsumerWidget {
  const _CoupleSpace({required this.session});

  final SessionSnapshot session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final clock = ref.watch(usCoupleClockProvider);
    final view = ref.watch(usTimelineViewProvider);
    final catalog = ref.watch(usCatalogProvider).value ?? UsCatalog.empty;
    final online = ref.watch(isOnlineProvider);
    final controller = ref.read(usTimelineProvider.notifier);
    final data = view.value;
    final offline = !online || (data?.stale ?? false);
    final side = _sideInset(context);

    void openAnswers(String itemId) => context.push(Routes.answer(itemId));
    final upcoming = _upcoming(
      context,
      ref.watch(importantDatesProvider).value,
      ref.watch(usTodayProvider),
    );

    final timeline = <Widget>[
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
                onOpenAnswers: openAnswers,
                onOpenMemory: (id) => context.push(Routes.memory(id)),
                onOpenGame: (id) => context.push(Routes.session(id)),
                onOpenIdeas: () => context.push(Routes.dateIdeas),
              );
            },
          ),
        ),
        if (data.isEmpty && !data.hasMore)
          _padded(
            context,
            // The milestone above is this state's serif line; what follows
            // is one sentence and one way in.
            Padding(
              padding: const EdgeInsets.only(top: AtchaSpace.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.usNewCoupleMessage,
                    style: context.type.body.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AtchaSpace.xl),
                  AtchaButton.secondary(
                    label: l10n.usNewCoupleAction,
                    onPressed: () => context.go(Routes.today),
                    expand: false,
                    compact: true,
                  ),
                ],
              ),
            ),
          ),
        if (data.loadMoreError case final failure?)
          _padded(
            context,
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
          _padded(
            context,
            TimelineLoadMore(
              onLoadMore: controller.loadMore,
              loadedCount: data.rows.length,
            ),
          ),
      ] else if (view.hasError && !view.isLoading)
        _padded(
          context,
          Padding(
            padding: const EdgeInsets.only(top: AtchaSpace.x3l),
            child: ErrorState(
              title: l10n.usLoadErrorTitle,
              message: mapError(view.error!).message(l10n),
              onRetry: controller.retry,
            ),
          ),
        )
      else
        _padded(context, const TimelineSkeleton()),
    ];

    return AtchaRefresh(
      onRefresh: controller.refresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverSafeArea(
            bottom: false,
            sliver: SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: side),
              sliver: SliverToBoxAdapter(
                child: UsHeader(
                  yourName: session.me.firstName,
                  partnerName: session.partner?.firstName,
                  clock: clock,
                  upcoming: upcoming,
                  onMarkPressed: () => _openSettings(context),
                  onAddMemory: () => context.push(Routes.newMemory),
                  onDatesPressed: () => context.push(Routes.importantDates),
                ),
              ),
            ),
          ),
          if (offline)
            _padded(
              context,
              Padding(
                padding: const EdgeInsets.only(top: AtchaSpace.x2l),
                child: StatusLine(
                  kind: StatusKind.offline,
                  label: l10n.usOfflineNote,
                ),
              ),
            ),
          ...timeline,
          const SliverToBoxAdapter(child: SizedBox(height: AtchaSpace.x4l)),
        ],
      ),
    );
  }
}

/// Before a partner joins: the space is introduced, not filled.
class _SoloSpace extends ConsumerWidget {
  const _SoloSpace({required this.session});

  final SessionSnapshot session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final clock = ref.watch(usCoupleClockProvider);
    final side = _sideInset(context);
    return CustomScrollView(
      slivers: [
        SliverSafeArea(
          bottom: false,
          sliver: SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: side),
            sliver: SliverToBoxAdapter(
              child: UsHeader(
                yourName: session.me.firstName,
                clock: clock,
                onMarkPressed: () => _openSettings(context),
                onAddMemory: () => context.push(Routes.newMemory),
                onDatesPressed: () => context.push(Routes.importantDates),
              ),
            ),
          ),
        ),
        // The invitation sits a little above the optical centre of what's
        // left, with the space around it doing the talking.
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              side,
              AtchaSpace.x4l,
              side,
              AtchaSpace.x4l,
            ),
            child: Align(
              alignment: _soloAlignment,
              child: EmptyState(
                title: l10n.usSoloTitle,
                message: l10n.usSoloMessage,
                actionLabel: l10n.usSoloAction,
                onAction: () => context.push(Routes.connect),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
