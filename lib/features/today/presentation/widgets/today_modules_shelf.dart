import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../guides/domain/guide.dart';
import '../today_modules.dart';

/// "Bugün ayrıca": a typographic header and one shelf of what else waits
/// today. Every card is its own material: a game turn on its family's
/// glass, a date counting down on a calendar leaf, a memory as its photo,
/// a guide with its object, and the way to ask your own question in
/// champagne. Only what exists is shown.
class TodayModulesShelf extends StatelessWidget {
  const TodayModulesShelf({
    super.key,
    required this.modules,
    required this.partnerName,
    required this.showAsk,
  });

  final TodayModules modules;
  final String partnerName;

  /// Linked couple: asking your own question makes sense.
  final bool showAsk;

  static const double height = AtchaSpace.x5l * 2 + AtchaSpace.x2l;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final cards = <Widget>[
      if (modules.gameTurn case final turn?)
        _GameTurnCard(
          turn: turn,
          partnerName: partnerName,
          title: turn.title?.resolve(lang),
        ),
      if (modules.upcomingDate case final date?) _DateCard(module: date),
      if (modules.memory case final memory?) _MemoryCard(module: memory),
      if (modules.guide case final guide?) _GuideCard(guide: guide, lang: lang),
      if (showAsk) _AskCard(premium: modules.premium, partnerName: partnerName),
    ];
    if (cards.isEmpty) return const SizedBox.shrink();
    final inset = AtchaLayout.sideInset(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: inset),
          child: Semantics(
            header: true,
            child: Text(
              l10n.todayAlsoTitle,
              style: context.type.title3.copyWith(
                color: context.colors.textPrimary,
              ),
            ),
          ),
        ),
        const SizedBox(height: AtchaSpace.lg),
        AtchaShelf.children(
          itemWidth: atchaShelfItemWidth(context, fraction: 0.62, max: 260),
          height: height,
          padding: EdgeInsets.symmetric(horizontal: inset),
          semanticLabel: l10n.todayAlsoTitle,
          children: [
            for (final (i, c) in cards.indexed) c.atchaEntrance(index: i),
          ],
        ),
      ],
    );
  }
}

/// The shared frame: a rounded, pressable surface with an object that
/// leans out of the top corner.
class _ModuleFrame extends StatelessWidget {
  const _ModuleFrame({
    required this.semanticLabel,
    required this.onPressed,
    required this.child,
    this.decoration,
    this.art,
    this.padding = const EdgeInsets.all(AtchaSpace.lg),
  });

  final String semanticLabel;
  final VoidCallback onPressed;
  final Widget child;
  final BoxDecoration? decoration;
  final Widget? art;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration:
                  decoration ??
                  BoxDecoration(
                    borderRadius: AtchaRadius.lgAll,
                    color: colors.textPrimary.withValues(alpha: 0.06),
                    border: Border.all(color: colors.borderSubtle),
                  ),
            ),
          ),
          Padding(padding: padding, child: child),
          if (art != null)
            PositionedDirectional(
              top: -AtchaSpace.md,
              end: -AtchaSpace.xs,
              child: art!,
            ),
        ],
      ),
    );
  }
}

class _Kicker extends StatelessWidget {
  const _Kicker({required this.text, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Eyebrow(text, color: color);
}

class _GameTurnCard extends StatelessWidget {
  const _GameTurnCard({
    required this.turn,
    required this.partnerName,
    this.title,
  });

  final GameTurnModule turn;
  final String partnerName;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final s = turn.session;
    final family = AtchaFamily.fromKey(s.gameTypeId);
    final world = family == null ? null : colors.family(family);
    final name = title ?? l10n.todayModuleGame;
    final line = l10n.todayModuleGameWaiting(partnerName);
    return _ModuleFrame(
      semanticLabel: '$line. $name',
      onPressed: () => context.push(Routes.session(s.id)),
      decoration: BoxDecoration(
        borderRadius: AtchaRadius.lgAll,
        gradient: world?.tileGradient,
        color: world == null ? colors.surfacePrimary : null,
        border: Border.all(color: colors.borderSubtle),
      ),
      art: ArtObject(
        AtchaObject.forGameType(s.gameTypeId),
        size: AtchaSpace.x5l,
        tilt: 10,
        glowColor: world?.ink ?? colors.rose,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Avatar(
            initial: partnerName,
            role: AvatarRole.partner,
            size: AtchaSpace.x2l,
          ),
          const SizedBox(height: AtchaSpace.md),
          _Kicker(text: line, color: colors.rose),
          const SizedBox(height: AtchaSpace.xs),
          Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: type.headline.copyWith(color: colors.textPrimary),
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: AtchaProgressBar(
                  value: s.total == 0 ? 0 : s.myAnswered / s.total,
                  color: world?.ink,
                ),
              ),
              const SizedBox(width: AtchaSpace.sm),
              Text(
                l10n.todayModuleGameProgress(s.myAnswered, s.total),
                style: type
                    .tabular(type.caption)
                    .copyWith(color: colors.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DateCard extends StatelessWidget {
  const _DateCard({required this.module});

  final UpcomingDateModule module;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final days = module.days;
    final when = switch (days) {
      0 => l10n.todayModuleDateToday,
      1 => l10n.todayModuleDateTomorrow,
      _ => null,
    };
    return _ModuleFrame(
      semanticLabel:
          '${module.date.title}. ${when ?? l10n.todayModuleDateDays(days)}',
      onPressed: () => context.push(Routes.importantDates),
      decoration: BoxDecoration(
        borderRadius: AtchaRadius.lgAll,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(colors.wine700, colors.champagne, 0.12)!,
            colors.wine800,
          ],
        ),
        border: Border.all(color: colors.champagne.withValues(alpha: 0.18)),
      ),
      art: ArtObject(
        AtchaObject.forDateKind(module.date.kind.name),
        size: AtchaSpace.x5l,
        tilt: -8,
        glowColor: colors.champagne,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Kicker(text: l10n.todayModuleDate, color: colors.champagne),
          const Spacer(),
          if (when != null)
            Text(
              when,
              style: type.momentSmall.copyWith(color: colors.textPrimary),
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '$days',
                  style: type.heroNumeral.copyWith(
                    color: colors.textPrimary,
                    fontSize: type.numeral.fontSize! * 1.3,
                    height: 1,
                  ),
                ),
                const SizedBox(width: AtchaSpace.sm),
                Text(
                  l10n.todayModuleDateUnit,
                  style: type.callout.copyWith(color: colors.textSecondary),
                ),
              ],
            ),
          const SizedBox(height: AtchaSpace.sm),
          Text(
            module.date.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: type.headline.copyWith(color: colors.textPrimary),
          ),
        ],
      ),
    );
  }
}

class _MemoryCard extends StatelessWidget {
  const _MemoryCard({required this.module});

  final MemoryModule module;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final entry = module.entry;
    final url = module.coverUrl;
    return _ModuleFrame(
      semanticLabel: '${l10n.todayModuleMemory}. ${entry.title}',
      onPressed: () => context.push(Routes.memory(entry.id)),
      padding: EdgeInsets.zero,
      decoration: BoxDecoration(
        borderRadius: AtchaRadius.lgAll,
        color: colors.wine800,
        boxShadow: colors.paperShadow,
      ),
      art: url == null
          ? const ArtObject(
              AtchaObject.framedPicture,
              size: AtchaSpace.x5l,
              tilt: 8,
            )
          : null,
      child: ClipRRect(
        borderRadius: AtchaRadius.lgAll,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (url != null)
              Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colors.wine950.withValues(alpha: 0),
                    colors.wine950.withValues(alpha: 0.82),
                  ],
                  stops: const [0.35, 1],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AtchaSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _Kicker(text: l10n.todayModuleMemory),
                  const SizedBox(height: AtchaSpace.xs),
                  Text(
                    entry.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: type.headline.copyWith(color: colors.textPrimary),
                  ),
                  if (entry.locationLabel case final place?)
                    Text(
                      place,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type.caption.copyWith(color: colors.textSecondary),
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

class _GuideCard extends StatelessWidget {
  const _GuideCard({required this.guide, required this.lang});

  final GuideSummary guide;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final world = colors.family(AtchaFamily.guides);
    final title = guide.title.resolve(lang);
    return _ModuleFrame(
      semanticLabel: '${l10n.todayModuleGuide}. $title',
      onPressed: () => context.push(Routes.guide(guide.id)),
      decoration: BoxDecoration(
        borderRadius: AtchaRadius.lgAll,
        gradient: world.tileGradient,
        border: Border.all(color: colors.borderSubtle),
      ),
      art: ArtObject(
        AtchaObject.forGuideCategory(guide.category.name),
        size: AtchaSpace.x5l,
        tilt: -4,
        glowColor: world.ink,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Kicker(text: l10n.todayModuleGuide),
          const Spacer(),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: type.headline.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: AtchaSpace.xs),
          Text(
            guide.subtitle.resolve(lang),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: type.footnote.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: AtchaSpace.sm),
          Row(
            children: [
              Icon(
                AtchaIcons.timer,
                size: AtchaIcons.sizeSmall,
                color: colors.textTertiary,
              ),
              const SizedBox(width: AtchaSpace.xs),
              Text(
                l10n.todayModuleGuideMinutes(guide.minutes),
                style: type.caption.copyWith(color: colors.textTertiary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AskCard extends StatelessWidget {
  const _AskCard({required this.premium, required this.partnerName});

  final bool premium;
  final String partnerName;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    return _ModuleFrame(
      semanticLabel: l10n.askTitle,
      onPressed: () => context.push(Routes.ask),
      decoration: BoxDecoration(
        borderRadius: AtchaRadius.lgAll,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.champagne.withValues(alpha: 0.18), colors.wine800],
        ),
        border: Border.all(color: colors.champagne.withValues(alpha: 0.3)),
      ),
      art: const ArtObject(
        AtchaObject.loveLetter,
        size: AtchaSpace.x5l,
        tilt: 8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                premium ? AtchaIcons.sparkle : AtchaIcons.crown,
                size: AtchaIcons.sizeSmall,
                color: colors.champagne,
              ),
              const SizedBox(width: AtchaSpace.xs),
              _Kicker(
                text: premium
                    ? l10n.todayModuleAsk
                    : l10n.todayModuleAskPremium,
                color: colors.champagne,
              ),
            ],
          ),
          const Spacer(),
          Text(
            l10n.askTitle,
            style: type.headline.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: AtchaSpace.xs),
          Text(
            l10n.todayModuleAskBody(partnerName),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: type.footnote.copyWith(color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}
