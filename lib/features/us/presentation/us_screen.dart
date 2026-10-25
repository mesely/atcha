import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../capsule/capsule_data.dart';
import '../../dates/domain/important_date.dart';
import '../../personalization/couple_context.dart';
import '../../premium/data/entitlement_repository.dart';
import '../../session/domain/session_snapshot.dart';
import '../../session/presentation/avatar_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../../together/presentation/biz_together.dart';
import '../../year/year_data.dart';
import '../weekly/weekly_data.dart';
import '../weekly/weekly_screen.dart';
import 'us_providers.dart';
import 'widgets/biz_hero.dart';
import 'widgets/biz_sections.dart';

/// Space between the calendar, the last thing on Biz's first screen, and
/// the tab bar.
const double _foldGap = AtchaSpace.x2l;

/// The widest Biz gets: a journal column, centered on wide screens.
const double bizMaxWidth = 720;

/// Biz: the relationship itself. The two of you and your day count on
/// top; then what is coming up (important days); then a few quiet ways
/// out: your memories (Anılar), notes about you, Premium and settings.
/// History lives in Konuş, photos in Anılar: nothing is repeated here.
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
    final side = _sideInset(context);
    final yourImage = ref.watch(myAvatarImageProvider);
    final partnerImage = ref.watch(partnerAvatarImageProvider);
    final today = ref.watch(usTodayProvider);
    final partnerName = session.partner?.firstName;
    final premium = ref.watch(isPremiumProvider);
    final identity = connected ? ref.watch(coupleContextProvider).value : null;

    Future<void> openDates() async {
      await context.push(Routes.importantDates);
      ref.invalidate(usUpcomingDatesProvider);
    }

    void openSettings() => context.push(Routes.settings);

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
      // Geçmiş stays its own place; Biz points to it.
      LinkEntry(
        key: const ValueKey('biz-history'),
        title: l10n.bizHistoryTitle,
        detail: l10n.bizHistoryDetail,
        leading: const SizedBox(
          width: 64,
          height: 64,
          child: Center(child: ArtObject(AtchaObject.camera, size: 44)),
        ),
        onPressed: () => context.go(Routes.timeline),
      ),
      if (connected) ...[
        if (yearReview != null && yearReview.visible)
          LinkEntry(
            key: const ValueKey('biz-year'),
            title: l10n.bizYearTitle,
            detail: l10n.bizYearDetail(yearReview.year),
            leading: SizedBox(
              width: 64,
              height: 64,
              child: AtchaArt(
                AtchaArtwork.yearInReview,
                maxHeight: 64,
                fallback: Center(
                  child: ObjectGlyph(
                    AtchaObject.sparkles,
                    size: 40,
                    color: context.colors.rose,
                  ),
                ),
              ),
            ),
            onPressed: () => context.push(Routes.year),
          ),
        LinkEntry(
          key: const ValueKey('biz-capsule'),
          title: l10n.bizCapsuleTitle,
          detail: capsule?.anyReady == true
              ? l10n.bizCapsuleReadyDetail
              : capsule?.mine?.sealed == true
              ? l10n.bizCapsuleSealedDetail(capsule!.mine!.daysLeft)
              : l10n.bizCapsuleDetail,
          leading: SizedBox(
            width: 64,
            height: 64,
            child: AtchaArt(
              capsule?.anyReady == true
                  ? AtchaArtwork.capsuleOpened
                  : AtchaArtwork.capsuleSealed,
              maxHeight: 64,
              fallback: Center(
                child: ObjectGlyph(
                  AtchaObject.hourglass,
                  size: 40,
                  color: context.colors.rose,
                ),
              ),
            ),
          ),
          onPressed: () => context.push(Routes.capsule),
        ),
      ],
      LinkEntry(
        title: l10n.bizPremiumTitle,
        detail: premium ? l10n.bizPremiumActive : l10n.bizPremiumUpsell,
        last: true,
        leading: const SizedBox(
          width: 64,
          height: 64,
          child: AtchaArt(AtchaArtwork.premiumSupport, maxHeight: 64),
        ),
        onPressed: () => context.push(Routes.premium(source: 'biz')),
      ),
    ];

    final slivers = <Widget>[
      SliverLayoutBuilder(
        builder: (context, bounds) => SliverToBoxAdapter(
          child: SafeArea(
            bottom: false,
            child: Padding(
              // The bottom keeps a clear band between the calendar and the
              // tab bar; the next section still starts below the fold.
              padding: EdgeInsets.fromLTRB(side, 16, side, _foldGap),
              // 1.0.9: Biz flows (no first-screen geometry pinning the
              // week card to the bottom, which left a tall empty band on
              // big phones); the space carries the two of you right now.
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BizTabHeader(
                        nickname: identity?.nickname,
                        yourName: session.me.firstName,
                        partnerName: partnerName,
                        yourImage: yourImage,
                        partnerImage: partnerImage,
                        onAvatarsPressed: openSettings,
                      ),
                      BizHero(
                        compact: connected,
                        namedAbove:
                            identity?.nickname?.trim().isNotEmpty != true,
                        yourName: session.me.firstName,
                        partnerName: partnerName,
                        yourImage: yourImage,
                        partnerImage: partnerImage,
                        clock: clock,
                        onAvatarsPressed: openSettings,
                      ),
                    ],
                  ),
                  if (connected) ...[
                    const SizedBox(height: AtchaSpace.lg),
                    const BizTogetherNow(),
                    const Padding(
                      padding: EdgeInsets.only(top: AtchaSpace.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          WeeklyCard(),
                          SizedBox(height: 8),
                          _CalendarButton(),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
      if (!connected) SliverToBoxAdapter(child: padded(const _SoloInvite())),
      SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: atchaSectionGap),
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
            const SizedBox(height: atchaSectionGap),
            padded(Column(children: links)),
          ],
        ),
      ),
      SliverToBoxAdapter(
        child: SizedBox(
          height:
              AtchaSpace.navBarHeight +
              AtchaSpace.x3l +
              MediaQuery.paddingOf(context).bottom,
        ),
      ),
    ];

    return AtchaRefresh(
      onRefresh: () async {
        ref.invalidate(usUpcomingDatesProvider);
        ref.invalidate(weeklyOverviewProvider);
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

class _CalendarButton extends StatelessWidget {
  const _CalendarButton();
  @override
  Widget build(BuildContext context) => GlassSurface(
    key: const ValueKey('biz-calendar'),
    child: AtchaPressable(
      onPressed: () => context.push('/us/calendar'),
      semanticLabel: context.l10n.usOurCalendar,
      builder: (context, state) => Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            const CatalogArt(CatalogVisual.calendar, width: 64, maxHeight: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                context.l10n.usOurCalendar,
                style: context.type.headline,
              ),
            ),
            const Icon(AtchaIcons.forward, size: 18),
          ],
        ),
      ),
    ),
  );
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
