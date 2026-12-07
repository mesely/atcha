import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/top_actions.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../board/board_entry.dart';
import '../../capsule/capsule_data.dart';
import '../../dates/domain/important_date.dart';
import '../../monthly_review/presentation/monthly_review_providers.dart';
import '../../personalization/couple_context.dart';
import '../../play/presentation/hub/theme_providers.dart';
import '../../premium/data/entitlement_repository.dart';
import '../../session/domain/session_snapshot.dart';
import '../../session/presentation/session_controller.dart';
import '../../year/year_data.dart';
import '../weekly/weekly_data.dart';
import 'us_providers.dart';
import 'widgets/biz_badges.dart';
import 'widgets/biz_hero.dart';
import 'widgets/biz_month.dart';
import 'widgets/biz_sections.dart';
import 'widgets/biz_week.dart';

/// The widest Biz gets: a journal column, centered on wide screens.
const double bizMaxWidth = 720;

/// Biz (the board's frame): the bell, "Biz" and Ayarlar on a bar that stays on
/// screen, the two of you in the serif with the day count and the pair
/// dancing in their arch; at the month's end this month's paper; the week;
/// what is coming up; then, in the same language, the postcards, the topic
/// badges and a few quiet ways on (the year, mementos, the capsule, the
/// calendar, Atchapoly, Atcha+). Geçmiş is a tab of its own, not a link here.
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
double _sideInset(BuildContext context) =>
    math.max(24, (MediaQuery.sizeOf(context).width - bizMaxWidth) / 2);

class _BizSpace extends ConsumerWidget {
  const _BizSpace({required this.session});

  final SessionSnapshot session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final connected = session.isConnected;
    final clock = ref.watch(usCoupleClockProvider);
    final side = _sideInset(context);
    final today = ref.watch(usTodayProvider);
    final partnerName = session.partner?.firstName;
    final premium = ref.watch(isPremiumProvider);
    final identity = connected ? ref.watch(coupleContextProvider).value : null;
    // The month's paper only at the month's end; otherwise the week leads.
    final monthEnd = connected && !ref.watch(reviewWindowProvider).isNone;

    Future<void> openDates() async {
      await context.push(Routes.importantDates);
      ref.invalidate(usUpcomingDatesProvider);
    }

    Widget padded(Widget child) => Padding(
      padding: EdgeInsets.symmetric(horizontal: side),
      child: child,
    );

    final dates = ref.watch(usUpcomingDatesProvider);
    final capsule = connected ? ref.watch(capsuleStateProvider).value : null;
    final yearReview = connected
        ? ref.watch(yearInReviewProvider(false)).value
        : null;
    final links = <Widget>[
      if (connected) ...[
        if (yearReview != null && yearReview.visible)
          AtRow(
            key: const ValueKey('biz-year'),
            title: l10n.bizYearTitle,
            meta: l10n.bizYearDetail(yearReview.year),
            hue: AtHue.nar,
            icon: AtIcons.ribbon,
            onPressed: () => context.push(Routes.year),
          ),
        AtRow(
          key: const ValueKey('biz-mementos'),
          title: l10n.monthlyBizMementosTitle,
          meta: l10n.monthlyBizMementosDetail,
          hue: AtHue.rose,
          icon: AtIcons.stamp,
          onPressed: () => context.push(Routes.mementos),
        ),
        AtRow(
          key: const ValueKey('biz-capsule'),
          title: l10n.bizCapsuleTitle,
          meta: capsule?.anyReady == true
              ? l10n.bizCapsuleReadyDetail
              : capsule?.mine?.sealed == true
              ? l10n.bizCapsuleSealedDetail(capsule!.mine!.daysLeft)
              : l10n.bizCapsuleDetail,
          hue: AtHue.lav,
          icon: AtIcons.capsule,
          onPressed: () => context.push(Routes.capsule),
        ),
        AtRow(
          key: const ValueKey('biz-calendar'),
          title: l10n.usOurCalendar,
          meta: l10n.usCalendarDetail,
          hue: AtHue.sage,
          icon: AtIcons.calendar,
          onPressed: () => context.push('/us/calendar'),
        ),
      ],
      const BoardEntry(),
      AtRow(
        key: const ValueKey('biz-premium'),
        title: l10n.bizPremiumTitle,
        meta: premium ? l10n.bizPremiumActive : l10n.bizPremiumUpsell,
        icon: AtIcons.star,
        onPressed: () => context.push(Routes.premium(source: 'biz')),
      ),
    ];

    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final slivers = <Widget>[
      // The bar stays on screen as the page scrolls, as on the other tabs:
      // "Biz" big under it and then small in its middle; Bildirimler on the
      // left and Ayarlar on the right, both as pills (the same weight).
      AtTabHeader(
        title: l10n.navUs,
        side: side,
        // The labeled pills sit low in the eye: the big title takes a breath
        // below them instead of touching them.
        titleGap: 16,
        leading: const BellTopButton(scope: 'us', labeled: true),
        trailing: const SettingsTopButton(),
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(side, 0, side, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BizHero(
                yourName: session.me.firstName,
                partnerName: partnerName,
                nickname: identity?.nickname,
                clock: clock,
              ),
              // At the month's end, what happened between the two of you
              // this month (the card carries its own gap and tape room).
              if (monthEnd) const BizMonthCard(),
              // The week right under the two of you (or under the month):
              // close to the pair's arch, as the next part of the same story.
              if (connected) BizWeek(top: monthEnd ? bizSectionGap : 26),
            ],
          ),
        ),
      ),
      if (!connected)
        SliverToBoxAdapter(
          child: padded(
            const Padding(
              padding: EdgeInsets.only(top: 22),
              child: _SoloInvite(),
            ),
          ),
        ),
      SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            padded(
              BizSectionHeader(
                l10n.usUpcomingTitle,
                // "Önemli günler" once there are some; before that the empty
                // card below is the one way in (the words said once).
                meta: dates.value?.isNotEmpty ?? false
                    ? l10n.usDatesLink
                    : null,
                onMeta: openDates,
              ),
            ),
            padded(
              UpcomingDatesShelf(
                dates: dates.value,
                today: today,
                onOpenDates: openDates,
              ),
            ),
            if (connected) ...[
              // Kartpostallarımız: nothing at all until there is a first one.
              BizPostcards(side: side),
              // Rozetlerimiz: one per topic you began; nothing until then.
              BizBadges(side: side),
            ],
            // The quiet ways on, under their own heading so they never read
            // as more of what is coming up.
            padded(
              Column(
                key: const ValueKey('biz-for-us'),
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [BizSectionHeader(l10n.bizForUsTitle), ...links],
              ),
            ),
          ],
        ),
      ),
      SliverToBoxAdapter(child: SizedBox(height: bottom + 26)),
    ];

    return AtchaRefresh(
      edgeOffset: top + AtTabHeader.bar,
      onRefresh: () async {
        ref
          ..invalidate(usUpcomingDatesProvider)
          ..invalidate(weeklyOverviewProvider)
          ..invalidate(monthlyCardsProvider)
          ..invalidate(reviewEntryProvider)
          ..invalidate(topicBondsProvider);
        await ref
            .read(usUpcomingDatesProvider.future)
            .catchError((Object _) => const <ImportantDate>[]);
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: slivers,
      ),
    );
  }
}

/// Before a partner joins: the space is introduced on a taped paper, with one
/// way in. Dates and memories below can already be started.
class _SoloInvite extends StatelessWidget {
  const _SoloInvite();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    return AtPaper(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
      tapes: const [AtTapeSpec(AtHue.nar, left: 24, tilt: -3)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: LoveScene(LoveSpot.us, height: 170)),
          const SizedBox(height: 14),
          Text(
            l10n.usSoloTitle,
            textAlign: TextAlign.center,
            style: AtType.h3.copyWith(color: at.ink),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.usSoloMessage,
            textAlign: TextAlign.center,
            style: AtType.small.copyWith(color: at.ink2),
          ),
          const SizedBox(height: 20),
          AtButton(
            label: l10n.usSoloAction,
            icon: AtIcons.send,
            onPressed: () => context.push(Routes.connect),
          ),
        ],
      ),
    );
  }
}
