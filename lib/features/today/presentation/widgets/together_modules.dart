import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/time/clock.dart';
import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../custom_question/presentation/ask_screen.dart';
import '../../../dates/data/important_dates_repository.dart';
import '../../../dates/domain/important_date.dart';
import '../../../guides/presentation/guide_providers.dart';
import '../../../play/presentation/hub/play_visuals.dart';
import '../../../play/presentation/play_format.dart';
import '../../../play/presentation/play_providers.dart';
import '../../../premium/data/entitlement_repository.dart';
import '../../../session/presentation/session_controller.dart';

/// The next important date within a month, for Today's countdown.
final _upcomingDateProvider = FutureProvider.autoDispose<(ImportantDate, int)?>(
  (ref) async {
    final dates = await ref.watch(importantDatesRepositoryProvider).fetch();
    final now = ref.read(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    (ImportantDate, int)? best;
    for (final d in dates) {
      final next = d.nextOccurrence(today);
      if (next == null) continue;
      final days = daysBetween(today, next);
      if (days > 30) continue;
      if (best == null || days < best.$2) best = (d, days);
    }
    return best;
  },
);

/// "Biraz daha biz": what else the two of you can do today, after the daily
/// ritual. An editorial spread rather than a grid of equal tiles:
///
///   * something already in motion that waits for you (a game turn, a
///     question your partner asked) on its family's tint, with their circle;
///   * the countdown to a day that matters, a big numeral with its object
///     bleeding off the corner (the spread's one accent);
///   * a guide as an image-led card, the object on a sheet of paper;
///   * asking your own question and the saved answers as light typographic
///     entries, no card chrome.
class TogetherModules extends ConsumerWidget {
  const TogetherModules({super.key, required this.connected});

  final bool connected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final locale = Localizations.localeOf(context).languageCode;

    final partnerName = ref.watch(
      sessionProvider.select((s) => s.value?.partner?.firstName),
    );
    final questions = connected ? ref.watch(askedQuestionsProvider) : null;
    final pendingAsk = questions?.value?.where((q) => !q.revealed).firstOrNull;
    final round = connected
        ? ref
              .watch(playSessionsProvider)
              .value
              ?.where((s) => s.yourTurn)
              .firstOrNull
        : null;
    final catalog = ref.watch(playCatalogProvider).value;
    final upcoming = ref.watch(_upcomingDateProvider).value;
    final guides = ref.watch(guideCatalogProvider).value;
    final guide =
        guides?.guides.where((g) => g.activeSessionId != null).firstOrNull ??
        guides?.guides.where((g) => !g.locked).firstOrNull;
    final premium = ref.watch(isPremiumProvider);

    Future<void> open(String path) async {
      await context.push(path);
      if (context.mounted) {
        ref
          ..invalidate(askedQuestionsProvider)
          ..invalidate(playSessionsProvider);
      }
    }

    final game = round == null ? null : catalog?.game(round.gameTypeId);
    final partner = partnerName == null || partnerName.isEmpty
        ? l10n.partnerFallbackName
        : partnerName;

    final countdown = upcoming == null
        ? null
        : _Countdown(
            title: upcoming.$1.title,
            days: upcoming.$2,
            object: AtchaObject.forDateKind(upcoming.$1.kind),
            onPressed: () => open(Routes.importantDates),
          );
    final guideCard = guide == null
        ? null
        : _GuideCard(
            title: localized(context, guide.title),
            meta: guide.activeSessionId != null
                ? l10n.todayModuleGuideContinue
                : l10n.todayModuleGuideMinutes(guide.minutes),
            object: guideObject(guide.art, guide.category),
            onPressed: () => open(Routes.guide(guide.id)),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.todayTogetherTitle,
            style: type.title3.copyWith(color: colors.textPrimary),
          ),
        ),
        const SizedBox(height: AtchaSpace.lg),
        if (round != null && game != null) ...[
          _TurnCard(
            eyebrow: l10n.todayModuleYourTurn(round.myAnswered, round.total),
            title: localized(context, game.title),
            detail: round.partnerAnswered > round.myAnswered
                ? l10n.todayModuleGameWaiting(partner)
                : l10n.todayModuleGame,
            object: AtchaObject.forGameType(round.gameTypeId),
            world: familyWorld(context, round.gameTypeId),
            partnerName: partner,
            progress: round.total == 0 ? 0 : round.myAnswered / round.total,
            partnerProgress: round.total == 0
                ? 0
                : round.partnerAnswered / round.total,
            onPressed: () => open(Routes.session(round.id)),
          ).atchaEntrance(),
          const SizedBox(height: AtchaSpace.md),
        ],
        if (pendingAsk != null) ...[
          _TurnCard(
            eyebrow: pendingAsk.yourTurn ? l10n.askYourTurn : l10n.askWaiting,
            title: pendingAsk.item.prompt.resolve(locale),
            detail: pendingAsk.askedByMe
                ? null
                : l10n.askAskedByPartner(partner),
            object: AtchaObject.thoughtBalloon,
            world: colors.family(AtchaFamily.whatWouldYouDo),
            partnerName: partner,
            onPressed: () => open(Routes.answer(pendingAsk.item.id)),
          ).atchaEntrance(index: 1),
          const SizedBox(height: AtchaSpace.md),
        ],
        if (countdown != null || guideCard != null)
          LayoutBuilder(
            builder: (context, constraints) {
              final pair = countdown != null && guideCard != null;
              if (!pair) return (countdown ?? guideCard)!;
              // Side by side, the countdown a little wider: two different
              // objects, two different materials, one row.
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 11, child: countdown),
                    const SizedBox(width: AtchaSpace.md),
                    Expanded(flex: 10, child: guideCard),
                  ],
                ),
              );
            },
          ).atchaEntrance(index: 2),
        const SizedBox(height: AtchaSpace.lg),
        if (connected)
          _Entry(
            title: l10n.askTitle,
            detail: l10n.todayModuleAskBody(partner),
            object: AtchaObject.speechBalloon,
            badge: premium ? null : l10n.todayModulePremium,
            onPressed: () => open(Routes.ask),
          ),
        _Entry(
          title: l10n.savedTitle,
          detail: l10n.todaySavedDetail,
          object: AtchaObject.bookmark,
          onPressed: () => open(Routes.saved),
          last: true,
        ),
      ],
    );
  }
}

/// Something in motion that waits for you: the family's tint, both of your
/// progress arcs around its object, your partner's circle and name.
class _TurnCard extends StatelessWidget {
  const _TurnCard({
    required this.eyebrow,
    required this.title,
    required this.object,
    required this.world,
    required this.partnerName,
    required this.onPressed,
    this.detail,
    this.progress,
    this.partnerProgress,
  });

  final String eyebrow;
  final String title;
  final String? detail;
  final AtchaObject object;
  final AtchaFamilyWorld world;
  final String partnerName;
  final double? progress;
  final double? partnerProgress;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    const side = AtchaSpace.x5l;
    final art = ArtObject(object, size: side - AtchaSpace.md, glow: false);
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: [eyebrow, title, ?detail].join('. '),
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => Container(
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.lgAll,
          gradient: world.tileGradient,
          border: Border.all(color: world.ink.withValues(alpha: 0.22)),
          boxShadow: [
            BoxShadow(
              color: world.ink.withValues(alpha: 0.10),
              blurRadius: AtchaSpace.x2l,
              offset: const Offset(0, AtchaSpace.sm),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: AtchaRadius.lgAll,
          child: Stack(
            children: [
              // The family's light, from behind the object.
              Positioned(
                left: -AtchaSpace.x3l,
                top: -AtchaSpace.x3l,
                child: Container(
                  width: AtchaSpace.x5l * 2.4,
                  height: AtchaSpace.x5l * 2.4,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [world.glow, world.glow.withValues(alpha: 0)],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AtchaSpace.lg,
                  AtchaSpace.lg,
                  AtchaSpace.lg,
                  AtchaSpace.lg,
                ),
                child: Row(
                  children: [
                    SizedBox.square(
                      dimension: side,
                      child: progress == null
                          ? art
                          : ProgressOrbit(
                              size: side,
                              progress: progress!,
                              partnerProgress: partnerProgress,
                              color: colors.you,
                              center: art,
                            ),
                    ),
                    const SizedBox(width: AtchaSpace.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            eyebrow,
                            style: type.caption.copyWith(color: world.ink),
                          ),
                          const SizedBox(height: AtchaSpace.xs),
                          Text(
                            title,
                            style: type.headline.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                          if (detail != null) ...[
                            const SizedBox(height: AtchaSpace.sm),
                            Row(
                              children: [
                                Avatar(
                                  initial: partnerName,
                                  role: AvatarRole.partner,
                                  size: AtchaSpace.xl,
                                ),
                                const SizedBox(width: AtchaSpace.sm),
                                Expanded(
                                  child: Text(
                                    detail!,
                                    style: type.footnote.copyWith(
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: AtchaSpace.sm),
                    Icon(
                      AtchaIcons.forward,
                      color: world.ink,
                      size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A day that matters, counted down: the numeral is the focal point, the
/// object (a cake, a ribbon heart) bleeds off the top corner. Rose-warm:
/// the spread's single accent.
class _Countdown extends StatelessWidget {
  const _Countdown({
    required this.title,
    required this.days,
    required this.object,
    required this.onPressed,
  });

  final String title;
  final int days;
  final AtchaObject object;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final world = colors.family(AtchaFamily.whoMore);
    final when = switch (days) {
      0 => l10n.todayModuleDateToday,
      1 => l10n.todayModuleDateTomorrow,
      final d => l10n.todayModuleDateDays(d),
    };
    final numeral = days > 1;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: '${l10n.todayModuleDate}. $title. $when',
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => Container(
        constraints: const BoxConstraints(minHeight: AtchaSpace.x5l * 2.4),
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.lgAll,
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [
              Color.lerp(world.deep, colors.rose, 0.16)!,
              Color.lerp(world.deep, colors.wine900, 0.45)!,
            ],
          ),
          border: Border.all(color: colors.rose.withValues(alpha: 0.28)),
          boxShadow: colors.glowShadow(colors.rose, strength: 0.5),
        ),
        child: ClipRRect(
          borderRadius: AtchaRadius.lgAll,
          child: Stack(
            children: [
              Positioned(
                right: -AtchaSpace.x2l,
                top: -AtchaSpace.xl,
                child: ArtObject(
                  object,
                  size: AtchaSpace.x5l * 1.6,
                  tilt: 12,
                  objectScale: 0.72,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AtchaSpace.lg,
                  AtchaSpace.lg,
                  AtchaSpace.lg,
                  AtchaSpace.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // The object owns the top corner; the count sits below it.
                    const SizedBox(height: AtchaSpace.x3l + AtchaSpace.md),
                    if (numeral)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '$days',
                            style: type.numeral.copyWith(
                              color: colors.textPrimary,
                            ),
                            textScaler: AtchaType.displayScaler(context),
                          ),
                          const SizedBox(width: AtchaSpace.xs),
                          Flexible(
                            child: Text(
                              l10n.todayModuleDateUnitLeft,
                              style: type.subhead.copyWith(
                                color: colors.roseLight,
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      Text(
                        when,
                        style: type.title1.copyWith(color: colors.textPrimary),
                        textScaler: AtchaType.displayScaler(context),
                      ),
                    const SizedBox(height: AtchaSpace.sm),
                    Text(
                      title,
                      style: type.headline.copyWith(color: colors.textPrimary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A guide, image-led: its object on a sheet of paper (the image), the
/// title and its length under it on glass.
class _GuideCard extends StatelessWidget {
  const _GuideCard({
    required this.title,
    required this.meta,
    required this.object,
    required this.onPressed,
  });

  final String title;
  final String meta;
  final AtchaObject object;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: '$title. $meta',
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => Container(
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.lgAll,
          color: colors.glass,
          border: Border.all(color: colors.glassBorder),
        ),
        padding: const EdgeInsets.all(AtchaSpace.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The "photo": ivory paper with the object resting on it.
            Container(
              height: AtchaSpace.x5l + AtchaSpace.lg,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(
                  AtchaRadius.lg - AtchaSpace.sm,
                ),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [colors.paperHighlight, colors.paperShade],
                ),
              ),
              child: Center(
                child: ArtObject(
                  object,
                  glowColor: colors.champagne,
                  shadowColor: colors.onPaperSecondary,
                  tilt: -8,
                  objectScale: 0.7,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AtchaSpace.sm,
                AtchaSpace.md,
                AtchaSpace.sm,
                AtchaSpace.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: type.headline.copyWith(color: colors.textPrimary),
                  ),
                  const SizedBox(height: AtchaSpace.xxs),
                  Text(
                    meta,
                    style: type.footnote.copyWith(color: colors.textTertiary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A light typographic entry: a small object, a title, a full sentence,
/// a hairline between entries. No card.
class _Entry extends StatelessWidget {
  const _Entry({
    required this.title,
    required this.detail,
    required this.object,
    required this.onPressed,
    this.badge,
    this.last = false,
  });

  final String title;
  final String detail;
  final AtchaObject object;
  final String? badge;
  final VoidCallback onPressed;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: [title, ?badge, detail].join('. '),
      excludeChildSemantics: true,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: colors.borderSubtle),
            bottom: last
                ? BorderSide(color: colors.borderSubtle)
                : BorderSide.none,
          ),
        ),
        padding: const EdgeInsets.symmetric(vertical: AtchaSpace.md),
        child: Row(
          children: [
            ArtObject(object, size: AtchaSpace.x3l + AtchaSpace.xs, tilt: -8),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: AtchaSpace.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        title,
                        style: type.headline.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      if (badge != null)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              AtchaIcons.crown,
                              size: AtchaIcons.scaled(
                                context,
                                AtchaIcons.sizeSmall,
                              ),
                              color: colors.champagne,
                            ),
                            const SizedBox(width: AtchaSpace.xxs),
                            Text(
                              badge!,
                              style: type.caption.copyWith(
                                color: colors.champagne,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: AtchaSpace.xxs),
                  Text(
                    detail,
                    style: type.subhead.copyWith(color: colors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AtchaSpace.sm),
            Icon(
              AtchaIcons.chevron,
              color: colors.textTertiary,
              size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
            ),
          ],
        ),
      ),
    );
  }
}
