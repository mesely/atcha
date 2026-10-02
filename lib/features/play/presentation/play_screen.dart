import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/design.dart';
import '../../session/domain/session_snapshot.dart';
import '../../session/presentation/session_controller.dart';
import '../domain/game_session.dart';
import '../domain/play_catalog.dart';
import 'play_format.dart';
import 'play_providers.dart';

/// Oyna: one recommended game (the prediction family, ATCHA's signature),
/// rounds that are waiting, the other families, and date ideas. Locked
/// packs read as locked; the paywall opens only from them.
class PlayScreen extends ConsumerWidget {
  const PlayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).value;
    final catalog = ref.watch(playCatalogProvider);
    final sessions = ref.watch(playSessionsProvider).value ?? const [];
    final l10n = context.l10n;
    final side = math.max(
      AtchaSpace.gutter,
      (MediaQuery.sizeOf(context).width - AtchaSpace.readable) / 2,
    );

    Future<void> refresh() async {
      ref
        ..invalidate(playCatalogProvider)
        ..invalidate(playSessionsProvider);
      await ref
          .read(playCatalogProvider.future)
          .catchError((Object _) => PlayCatalog.empty);
    }

    final connected = session?.isConnected ?? false;
    final data = catalog.value;
    final List<Widget> body;
    if (data == null) {
      body = [
        if (catalog.hasError && !catalog.isLoading)
          Padding(
            padding: const EdgeInsets.only(top: AtchaSpace.x2l),
            child: ErrorState(
              title: l10n.playLoadErrorTitle,
              message: mapError(catalog.error!).message(l10n),
              onRetry: refresh,
            ),
          )
        else
          const _PlaySkeleton(),
      ];
    } else {
      body = [
        if (!connected) ...[
          const SizedBox(height: AtchaSpace.x2l),
          EmptyState(
            title: l10n.playSoloTitle,
            message: l10n.playSoloMessage,
            actionLabel: l10n.playSoloAction,
            onAction: () => context.push(Routes.connect),
          ),
        ] else ...[
          if (data.featured case final featured?) ...[
            const SizedBox(height: AtchaSpace.x2l),
            _FeaturedGame(game: featured),
          ],
          if (_activeRounds(sessions) case final rounds
              when rounds.isNotEmpty) ...[
            const SizedBox(height: AtchaSpace.x3l),
            SectionHeader(title: l10n.playInProgress),
            const SizedBox(height: AtchaSpace.sm),
            for (final (i, s) in rounds.indexed)
              _RoundRow(
                summary: s,
                catalog: data,
                partnerName: _partnerName(context, session),
                divider: i < rounds.length - 1,
              ),
          ],
          if (data.others.isNotEmpty) ...[
            const SizedBox(height: AtchaSpace.x3l),
            SectionHeader(title: l10n.playOtherGames),
            const SizedBox(height: AtchaSpace.sm),
            for (final (i, g) in data.others.indexed)
              _GameRow(game: g, divider: i < data.others.length - 1),
          ],
        ],
        const SizedBox(height: AtchaSpace.x3l),
        SectionHeader(title: l10n.playTogetherTitle),
        const SizedBox(height: AtchaSpace.sm),
        AtchaListTile(
          title: l10n.playDateIdeasRow,
          subtitle: l10n.playDateIdeasCount(data.dateIdeasAvailable),
          onPressed: () => context.push(Routes.dateIdeas),
          divider: false,
        ),
        if (connected && !data.isPremium) ...[
          const SizedBox(height: AtchaSpace.x2l),
          Text(
            l10n.playFreeNote(data.freeGamesPerDay),
            style: context.type.caption.copyWith(
              color: context.colors.textTertiary,
            ),
          ),
        ],
      ];
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: AtchaRefresh(
          onRefresh: refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              side,
              AtchaSpace.lg,
              side,
              AtchaSpace.x3l,
            ),
            children: [
              _Header(session: session),
              const SizedBox(height: AtchaSpace.x2l),
              Semantics(
                header: true,
                child: Text(
                  l10n.playTitle,
                  style: context.type.headline.copyWith(
                    color: context.colors.textPrimary,
                  ),
                  textScaler: AtchaType.displayScaler(context),
                ),
              ),
              const SizedBox(height: AtchaSpace.md),
              Text(
                l10n.playLead,
                style: context.type.body.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
              ...body,
            ],
          ),
        ),
      ),
    );
  }

  /// In-progress rounds, yours to play first; at most three.
  static List<SessionSummary> _activeRounds(List<SessionSummary> all) {
    final open =
        [
          for (final s in all)
            if (!s.completed && s.total > 0) s,
        ]..sort((a, b) {
          if (a.yourTurn != b.yourTurn) return a.yourTurn ? -1 : 1;
          return b.createdAt.compareTo(a.createdAt);
        });
    return open.take(3).toList();
  }

  static String _partnerName(BuildContext context, SessionSnapshot? s) {
    final name = s?.partner?.firstName ?? '';
    return name.isEmpty ? context.l10n.partnerFallbackName : name;
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.session});

  final SessionSnapshot? session;

  @override
  Widget build(BuildContext context) {
    final partner = session?.partner?.firstName;
    return Row(
      children: [
        Expanded(child: Eyebrow(context.l10n.navPlay)),
        // The mark carries its own 8 dp hit slop; pull it to the gutter.
        Transform.translate(
          offset: const Offset(AtchaSpace.sm, 0),
          child: CoupleMark(
            yourName: session?.me.firstName ?? '',
            partnerName: partner == null || partner.isEmpty ? null : partner,
            onPressed: () => context.push(Routes.settings),
          ),
        ),
      ],
    );
  }
}

/// The one recommended game: the screen's single inverse surface.
class _FeaturedGame extends StatelessWidget {
  const _FeaturedGame({required this.game});

  final GameFamily game;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final title = localized(context, game.title);
    return HeroCard(
      onPressed: () => context.push(Routes.game(game.id)),
      semanticLabel: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Eyebrow.parts([
            l10n.playFeaturedEyebrow,
            l10n.playRoundSize(game.roundSize),
          ]),
          const SizedBox(height: AtchaSpace.lg),
          Text(
            title,
            style: type.display.copyWith(color: colors.textOnInverse),
            textScaler: AtchaType.displayScaler(context),
          ),
          const SizedBox(height: AtchaSpace.md),
          Text(
            localized(context, game.subtitle),
            style: type.body.copyWith(color: colors.textOnInverseSecondary),
          ),
          const SizedBox(height: AtchaSpace.xl),
          AtchaButton.primary(
            label: l10n.playStart,
            onPressed: () => context.push(Routes.game(game.id)),
          ),
        ],
      ),
    );
  }
}

class _GameRow extends StatelessWidget {
  const _GameRow({required this.game, required this.divider});

  final GameFamily game;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AtchaListTile(
      title: localized(context, game.title),
      subtitle: localized(context, game.subtitle),
      value: game.playable
          ? l10n.playRoundSize(game.roundSize)
          : l10n.playLockedPremium,
      onPressed: () => context.push(Routes.game(game.id)),
      divider: divider,
    );
  }
}

class _RoundRow extends StatelessWidget {
  const _RoundRow({
    required this.summary,
    required this.catalog,
    required this.partnerName,
    required this.divider,
  });

  final SessionSummary summary;
  final PlayCatalog catalog;
  final String partnerName;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final game = catalog.game(summary.gameTypeId);
    final status = summary.yourTurn
        ? l10n.playYourTurn(summary.myAnswered, summary.total)
        : summary.partnerAnswered >= summary.total
        ? l10n.playResultsReady
        : l10n.playPartnerTurn(
            summary.partnerAnswered,
            summary.total,
            partnerName,
          );
    return AtchaListTile(
      title: game == null ? l10n.timelineGame : localized(context, game.title),
      subtitle: status,
      onPressed: () => context.push(Routes.session(summary.id)),
      divider: divider,
    );
  }
}

class _PlaySkeleton extends StatelessWidget {
  const _PlaySkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AtchaSpace.x2l),
      child: Skeleton(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SkeletonBox(height: 260, radius: AtchaRadius.lgAll),
            const SizedBox(height: AtchaSpace.x3l),
            const SkeletonBox(width: 140, height: 18),
            const SizedBox(height: AtchaSpace.lg),
            for (var i = 0; i < 3; i++) ...[
              SkeletonBox.lines(2),
              const SizedBox(height: AtchaSpace.xl),
            ],
          ],
        ),
      ),
    );
  }
}
