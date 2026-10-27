import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../session/presentation/avatar_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../../year/year_screen.dart' show yearSharerProvider;
import '../domain/review_models.dart';
import '../domain/review_reveal.dart';
import '../domain/review_stage.dart';
import '../domain/tr_month.dart';
import 'monthly_review_providers.dart';
import 'widgets/postcard.dart';
import 'widgets/review_path.dart';
import 'widgets/stage_env.dart';

/// The month in a few lines and the postcard: what you wrote, where you
/// stood in different places, the best moment, what you want to keep going
/// and what you want to come back to. Descriptive only: no score, no verdict.
///
/// Used at the end of the review (with the path and the seal pressing into
/// the card) and on its own, from Biz.
class CardView extends ConsumerStatefulWidget {
  const CardView({
    super.key,
    required this.state,
    required this.env,
    this.fresh = false,
    this.showPath = false,
    this.onKeep,
    this.onRefresh,
  });

  final ReviewState state;
  final StageEnv env;

  /// Just finished: the seal lands on the card.
  final bool fresh;

  /// Show the review's path at the top (inside the review).
  final bool showPath;

  /// "Saklayın": the card is already kept; this just leaves.
  final VoidCallback? onKeep;
  final Future<void> Function()? onRefresh;

  @override
  ConsumerState<CardView> createState() => _CardViewState();
}

class _CardViewState extends ConsumerState<CardView> {
  final _boundary = GlobalKey();
  bool _sharing = false;
  String? _notice;

  Future<void> _share(MonthlyCard card) async {
    if (_sharing) return;
    final l10n = context.l10n;
    setState(() {
      _sharing = true;
      _notice = null;
    });
    try {
      // One frame with the Atcha mark on the card, then the picture.
      await WidgetsBinding.instance.endOfFrame;
      final boundary =
          _boundary.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (data == null) return;
      await ref
          .read(yearSharerProvider)
          .sharePng(
            'atcha-kartpostal-${card.monthKey}.png',
            data.buffer.asUint8List(),
            l10n.monthlyCardShareText(TrMonth.of1(card.month.month).name),
          );
    } on Object catch (e) {
      if (mounted) setState(() => _notice = mapError(e).message(l10n));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final state = widget.state;
    final card = cardOf(state);
    final month = TrMonth.of1(state.month.month);
    final summary = ReviewSummary.of(state, card);
    final width = MediaQuery.sizeOf(context).width;
    final cardWidth = (width - 2 * AtchaSpace.gutter).clamp(240.0, 340.0);
    final seal = card?.seal ?? SealLevel.none;
    final sealText = switch (seal) {
      SealLevel.none => l10n.monthlySealNone,
      SealLevel.half => l10n.monthlySealHalf,
      SealLevel.full => l10n.monthlySealFull,
    };
    final myName = l10n.monthlyYou;
    final theirName = widget.env.partnerOr(l10n.partnerFallbackName);
    String who(bool mine) => mine ? myName : theirName;

    Widget section(String label, Widget content) => Padding(
      padding: const EdgeInsets.only(top: AtchaSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CanvasRule(),
          const SizedBox(height: AtchaSpace.lg),
          Text(
            label,
            style: type.subhead.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AtchaSpace.sm),
          content,
        ],
      ),
    );
    TextStyle serif() => type.questionCompact.copyWith(
      color: colors.textPrimary,
      fontSize: 19,
      height: 1.35,
    );
    Widget lines(List<(bool, String)> rows) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, r) in rows.indexed) ...[
          if (i > 0) const SizedBox(height: AtchaSpace.sm),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${who(r.$1)}  ',
                  style: type.footnote.copyWith(color: colors.textSecondary),
                ),
                TextSpan(text: r.$2, style: serif()),
              ],
            ),
          ),
        ],
      ],
    );

    final moment = summary.bestMoment;
    final sections = <Widget>[
      if (summary.words.isNotEmpty)
        section(
          l10n.monthlySumWords,
          Text.rich(
            TextSpan(
              children: [
                for (var i = 0; i < summary.words.length; i++) ...[
                  if (i > 0) const TextSpan(text: ' & '),
                  TextSpan(
                    text: summary.words[i].text,
                    style: const TextStyle(fontStyle: FontStyle.italic),
                  ),
                ],
              ],
            ),
            style: type.moment.copyWith(color: colors.textPrimary),
          ),
        ),
      if (summary.apart.isNotEmpty)
        section(
          l10n.monthlySumApart,
          Text(summary.apart.map((i) => i.topic).join('  ·  '), style: serif()),
        ),
      if (moment != null)
        section(
          l10n.monthlySumMoment,
          lines([
            (true, moment.mine.body ?? ''),
            (false, moment.theirs.body ?? ''),
          ]),
        ),
      if (summary.promises.isNotEmpty)
        section(
          l10n.monthlySumContinue,
          lines([for (final p in summary.promises) (p.mine, p.text)]),
        ),
      if (summary.topic != null)
        section(
          l10n.monthlySumReturn,
          Text(summary.topic!.topic, style: serif()),
        ),
    ];

    return AtchaPage(
      exit: widget.showPath ? AtchaPageExit.close : AtchaPageExit.back,
      onExit: widget.showPath ? widget.env.onExit : null,
      notice: _notice,
      onRefresh: widget.onRefresh,
      bottom: card == null
          ? null
          : Row(
              children: [
                Expanded(
                  child: AtchaButton.secondary(
                    key: const ValueKey('monthly-card-keep'),
                    label: l10n.monthlyCardKeep,
                    onPressed: widget.onKeep ?? () => context.pop(),
                  ),
                ),
                const SizedBox(width: AtchaSpace.md),
                Expanded(
                  child: AtchaButton.primary(
                    key: const ValueKey('monthly-card-share'),
                    label: l10n.monthlyCardShare,
                    icon: AtchaIcons.share,
                    loading: _sharing,
                    onPressed: _sharing ? null : () => _share(card),
                  ),
                ),
              ],
            ),
      children: [
        if (widget.showPath) ...[
          const ReviewPath(stage: ReviewStage.summary),
          const SizedBox(height: AtchaSpace.lg),
        ],
        Center(
          child: Eyebrow(l10n.monthlyCardEyebrow, color: colors.textSecondary),
        ),
        const SizedBox(height: AtchaSpace.sm),
        Semantics(
          header: true,
          child: Text(
            l10n.monthlyCardTitle(month.name),
            textAlign: TextAlign.center,
            style: type.pageTitle.copyWith(color: colors.textPrimary),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        const SizedBox(height: AtchaSpace.x2l),
        if (card == null)
          const Center(child: LoveFigure(AtchaLove.blanket, height: 120))
        else
          Center(
            child: RepaintBoundary(
              key: _boundary,
              child: Postcard(
                card: card,
                width: cardWidth,
                tilt: -0.02,
                sealPressIn: widget.fresh,
                forShare: _sharing,
              ),
            ),
          ),
        const SizedBox(height: AtchaSpace.xl),
        Text(
          sealText,
          key: const ValueKey('monthly-seal-caption'),
          textAlign: TextAlign.center,
          style: type.subhead.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AtchaSpace.sm),
        Text(
          l10n.monthlyCardPrivate,
          textAlign: TextAlign.center,
          style: type.footnote.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AtchaSpace.xs),
        Text(
          l10n.monthlyCardShareNote,
          textAlign: TextAlign.center,
          style: type.footnote.copyWith(color: colors.textTertiary),
        ),
        ...sections,
      ],
    );
  }
}

/// A postcard on its own, from Biz: the month's review state, read-only.
class MonthlyCardScreen extends ConsumerWidget {
  const MonthlyCardScreen({super.key, required this.monthKey});

  final String monthKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).value;
    final async = ref.watch(reviewStateProvider(monthKey));
    final env = StageEnv(
      myName: session?.me.firstName ?? '',
      partnerName: session?.partner?.firstName,
      myImage: ref.watch(myAvatarImageProvider),
      partnerImage: ref.watch(partnerAvatarImageProvider),
      onExit: () => context.pop(),
    );
    final state = async.value;
    if (state != null && state.card != null) {
      return CardView(
        state: state,
        env: env,
        onRefresh: () async {
          ref.invalidate(reviewStateProvider(monthKey));
          await ref
              .read(reviewStateProvider(monthKey).future)
              .catchError((Object _) => state);
        },
      );
    }
    return AtchaPage(
      title: context.l10n.monthlyTitle,
      children: [
        if (async.hasError)
          ErrorState(
            title: context.l10n.monthlyErrorTitle,
            message: mapError(async.error!).message(context.l10n),
            onRetry: () => ref.invalidate(reviewStateProvider(monthKey)),
          )
        else if (state != null)
          EmptyState(
            title: context.l10n.monthlyTitle,
            message: context.l10n.monthlyClosedNote,
            art: const LoveFigure(AtchaLove.blanket, height: 120),
            centered: true,
          )
        else
          const Skeleton(child: SkeletonBox(height: 320)),
      ],
    );
  }
}
