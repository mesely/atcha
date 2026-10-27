import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/supabase/failure.dart';
import '../../../design/art/love.dart';
import '../../../design/design.dart';
import '../../session/presentation/avatar_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../../year/year_screen.dart' show yearSharerProvider;
import '../domain/review_models.dart';
import '../domain/review_reveal.dart';
import '../domain/tr_month.dart';
import 'monthly_review_providers.dart';
import 'widgets/bab_frame.dart';
import 'widgets/postcard.dart';
import 'widgets/stage_env.dart';

/// The month's postcard and, under it, the month in a few lines: what you
/// wrote, where you stood in different places, the best moment, what you
/// want to keep going and what you want to come back to. Descriptive only:
/// no score, no verdict.
///
/// The board's `kartpostal`: a close button, a share button, the title, the
/// taped postcard a little off true, one line, "Saklayın" and "Paylaşın".
/// Used at the end of the review (the seal lands on the card) and on its
/// own, from Biz.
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

  /// Inside the review (a close button; the page was reached by finishing).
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
    final at = context.at;
    final state = widget.state;
    final card = cardOf(state);
    final month = TrMonth.of1(state.month.month);
    final summary = ReviewSummary.of(state, card);
    final width = MediaQuery.sizeOf(context).width;
    final cardWidth = (width - 48).clamp(240.0, 330.0);
    final seal = card?.seal ?? SealLevel.none;
    final sealText = switch (seal) {
      SealLevel.none => l10n.monthlySealNone,
      SealLevel.half => l10n.monthlySealHalf,
      SealLevel.full => l10n.monthlySealFull,
    };
    final myName = widget.env.myName.trim().isEmpty
        ? l10n.monthlyYou
        : widget.env.myName;
    final theirName = widget.env.partnerOr(l10n.partnerFallbackName);
    String who(bool mine) => mine ? myName : theirName;

    Widget section(String label, Widget content) => Padding(
      padding: const EdgeInsets.only(top: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 1.6,
            decoration: BoxDecoration(
              border: BabDashedBorder(at.ivory.withValues(alpha: .12)),
            ),
          ),
          const SizedBox(height: 18),
          AtEyebrow(label),
          const SizedBox(height: 8),
          content,
        ],
      ),
    );
    final serif = AtType.lead.copyWith(
      color: at.ivory,
      fontSize: 19,
      height: 26 / 19,
    );
    Widget lines(List<(bool, String)> rows) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, r) in rows.indexed) ...[
          if (i > 0) const SizedBox(height: 10),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${who(r.$1)}  ',
                  style: AtType.cap.copyWith(color: at.ivory2),
                ),
                TextSpan(text: r.$2, style: serif),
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
            style: AtType.h3.copyWith(color: at.ivory),
          ),
        ),
      if (summary.apart.isNotEmpty)
        section(
          l10n.monthlySumApart,
          Text(summary.apart.map((i) => i.topic).join('  ·  '), style: serif),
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
          Text(summary.topic!.topic, style: serif),
        ),
    ];

    return BabFrame(
      close: widget.showPath,
      onExit: widget.showPath ? widget.env.onExit : null,
      notice: _notice,
      onRefresh: widget.onRefresh,
      trailing: card == null
          ? null
          : AtIconButton(
              AtIcons.share,
              key: const ValueKey('monthly-card-share-top'),
              semanticLabel: l10n.monthlyCardShare,
              onPressed: _sharing ? null : () => unawaited(_share(card)),
            ),
      bottom: card == null
          ? null
          : Row(
              children: [
                Expanded(
                  child: AtButton(
                    key: const ValueKey('monthly-card-keep'),
                    label: l10n.monthlyCardKeep,
                    kind: AtButtonKind.ghost,
                    onPressed: widget.onKeep ?? () => context.pop(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AtButton(
                    key: const ValueKey('monthly-card-share'),
                    label: l10n.monthlyCardShare,
                    kind: AtButtonKind.canvas,
                    onPressed: _sharing ? null : () => unawaited(_share(card)),
                  ),
                ),
              ],
            ),
      children: [
        Center(child: AtEyebrow(l10n.monthlyCardEyebrow)),
        const SizedBox(height: 6),
        Semantics(
          header: true,
          child: Text.rich(
            atRich(
              l10n.monthlyCardTitle(month.name),
              AtType.h2.copyWith(color: at.ivory),
            ),
            textAlign: TextAlign.center,
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        const SizedBox(height: 24),
        if (card == null)
          const Center(child: BabScene(AtchaLove.blanket, height: 120))
        else
          Center(
            child: RepaintBoundary(
              key: _boundary,
              // Room for the tape and the shadow in the shared picture.
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Postcard(
                  card: card,
                  width: cardWidth,
                  tilt: -2,
                  sealPressIn: widget.fresh,
                  forShare: _sharing,
                  leftImage: widget.env.myPhoto,
                  rightImage: widget.env.partnerPhoto,
                ),
              ),
            ),
          ),
        const SizedBox(height: 10),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 290),
            child: Column(
              children: [
                Text(
                  l10n.monthlyCardPrivate,
                  textAlign: TextAlign.center,
                  style: AtType.small.copyWith(color: at.ivory2),
                ),
                const SizedBox(height: 10),
                Text(
                  sealText,
                  key: const ValueKey('monthly-seal-caption'),
                  textAlign: TextAlign.center,
                  style: AtType.small.copyWith(
                    color: at.ivory,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.monthlyCardShareNote,
                  textAlign: TextAlign.center,
                  style: AtType.cap.copyWith(color: at.ivory3),
                ),
              ],
            ),
          ),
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
    final l10n = context.l10n;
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
    return BabFrame(
      title: l10n.monthlyTitle,
      children: [
        if (async.hasError)
          BabNote(
            title: l10n.monthlyErrorTitle,
            message: mapError(async.error!).message(l10n),
            actionLabel: l10n.commonRetry,
            onAction: () => ref.invalidate(reviewStateProvider(monthKey)),
          )
        else if (state != null)
          BabNote(title: l10n.monthlyTitle, message: l10n.monthlyClosedNote)
        else
          const Padding(
            padding: EdgeInsets.only(top: 24),
            child: Skeleton(child: SkeletonBox(height: 320)),
          ),
      ],
    );
  }
}
