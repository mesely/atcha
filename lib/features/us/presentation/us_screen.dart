import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../dates/domain/important_date.dart';
import '../../premium/data/entitlement_repository.dart';
import '../../session/domain/session_snapshot.dart';
import '../../session/presentation/avatar_providers.dart';
import '../../session/presentation/session_controller.dart';
import 'us_providers.dart';
import 'widgets/biz_hero.dart';
import 'widgets/biz_sections.dart';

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
    final links = <Widget>[
      LinkEntry(
        title: l10n.bizMemoriesTitle,
        detail: l10n.bizMemoriesDetail,
        leading: const SizedBox(
          width: 64,
          height: 64,
          child: AtchaArt(AtchaArtwork.memoriesHero, maxHeight: 64),
        ),
        onPressed: () => context.go(Routes.timeline),
      ),
      if (connected)
        LinkEntry(
          title: l10n.usInsightsTitle,
          detail: l10n.bizInsightsDetail,
          leading: const Icon(AtchaIcons.insights),
          onPressed: () => context.push(Routes.insights),
        ),
      LinkEntry(
        title: l10n.bizPremiumTitle,
        detail: premium ? l10n.bizPremiumActive : l10n.bizPremiumUpsell,
        leading: const SizedBox(
          width: 64,
          height: 64,
          child: AtchaArt(AtchaArtwork.premiumSupport, maxHeight: 64),
        ),
        onPressed: () => context.push(Routes.premium(source: 'biz')),
      ),
      LinkEntry(
        title: l10n.settingsTitle,
        detail: l10n.bizSettingsDetail,
        leading: const Icon(AtchaIcons.settings),
        onPressed: openSettings,
        last: true,
      ),
    ];

    final slivers = <Widget>[
      SliverSafeArea(
        bottom: false,
        sliver: SliverPadding(
          padding: EdgeInsets.fromLTRB(side, AtchaSpace.lg, side, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BizTabHeader(
                  yourName: session.me.firstName,
                  partnerName: partnerName,
                  yourImage: yourImage,
                  partnerImage: partnerImage,
                  onAvatarsPressed: openSettings,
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
