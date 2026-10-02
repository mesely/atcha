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

/// The next important date within a month, for Today's countdown tile.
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
/// ritual. Ordered by relevance (a round waiting for you, a date coming up),
/// then the steady invitations (a guide, your own question, saved answers).
/// Visually secondary to the hero: quiet tiles with one object each.
class TogetherModules extends ConsumerWidget {
  const TogetherModules({super.key, required this.connected});

  final bool connected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final locale = Localizations.localeOf(context).languageCode;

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
    final tiles = <Widget>[
      if (upcoming != null)
        FeatureTile(
          title: upcoming.$1.title,
          subtitle: switch (upcoming.$2) {
            0 => l10n.todayModuleDateToday,
            1 => l10n.todayModuleDateTomorrow,
            final d => l10n.todayModuleDateDays(d),
          },
          art: ArtObject(AtchaObject.forDateKind(upcoming.$1.kind), size: 64),
          world: colors.family(AtchaFamily.whoMore),
          onPressed: () => open(Routes.importantDates),
        ),
      if (guide != null)
        FeatureTile(
          title: localized(context, guide.title),
          subtitle: guide.activeSessionId != null
              ? l10n.todayModuleGuideContinue
              : l10n.todayModuleGuideMinutes(guide.minutes),
          art: ArtObject(guideObject(guide.art, guide.category), size: 64),
          world: guidesWorld(context),
          onPressed: () => open(Routes.guide(guide.id)),
        ),
      if (connected)
        FeatureTile(
          title: l10n.askTitle,
          subtitle: l10n.todayAskDetail,
          art: const ArtObject(AtchaObject.speechBalloon, size: 64),
          world: colors.family(AtchaFamily.whatWouldYouDo),
          badge: premium ? null : l10n.todayModulePremium,
          onPressed: () => open(Routes.ask),
        ),
      FeatureTile(
        title: l10n.savedTitle,
        subtitle: l10n.todaySavedDetail,
        art: const ArtObject(AtchaObject.bookmark, size: 64),
        onPressed: () => open(Routes.saved),
      ),
    ];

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
          _WideTile(
            eyebrow: l10n.todayModuleYourTurn(round.myAnswered, round.total),
            title: localized(context, game.title),
            object: AtchaObject.forGameType(round.gameTypeId),
            world: familyWorld(context, round.gameTypeId),
            onPressed: () => open(Routes.session(round.id)),
          ),
          const SizedBox(height: AtchaSpace.md),
        ],
        if (pendingAsk != null) ...[
          _WideTile(
            eyebrow: pendingAsk.yourTurn ? l10n.askYourTurn : l10n.askWaiting,
            title: pendingAsk.item.prompt.resolve(locale),
            object: AtchaObject.thoughtBalloon,
            world: colors.family(AtchaFamily.whatWouldYouDo),
            onPressed: () => open(Routes.answer(pendingAsk.item.id)),
          ),
          const SizedBox(height: AtchaSpace.md),
        ],
        AtchaGrid(minTileWidth: 150, maxColumns: 3, children: tiles),
      ],
    );
  }
}

/// A full-width continuation: something already in motion that waits for you.
class _WideTile extends StatelessWidget {
  const _WideTile({
    required this.eyebrow,
    required this.title,
    required this.object,
    required this.world,
    required this.onPressed,
  });

  final String eyebrow;
  final String title;
  final AtchaObject object;
  final AtchaFamilyWorld world;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: '$eyebrow. $title',
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      builder: (context, state) => AnimatedScale(
        scale: state.pressed ? 0.98 : 1,
        duration: context.motion.fast,
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            AtchaSpace.lg,
            AtchaSpace.lg,
            AtchaSpace.md,
            AtchaSpace.lg,
          ),
          decoration: BoxDecoration(
            borderRadius: AtchaRadius.lgAll,
            gradient: world.tileGradient,
            border: Border.all(color: colors.glassBorder),
          ),
          child: Row(
            children: [
              ArtObject(object, size: 56),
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
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: type.headline.copyWith(color: colors.textPrimary),
                    ),
                  ],
                ),
              ),
              Icon(
                AtchaIcons.chevron,
                color: colors.textTertiary,
                size: AtchaIcons.sizeSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
