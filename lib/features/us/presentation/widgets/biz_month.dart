import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../design/design.dart';
import '../../../monthly_review/domain/biz_month.dart';
import '../../../monthly_review/domain/review_entry_rules.dart';
import '../../../monthly_review/domain/review_models.dart';
import '../../../monthly_review/domain/review_window.dart';
import '../../../monthly_review/domain/tr_month.dart';
import '../../../monthly_review/presentation/monthly_review_providers.dart';
import '../../../monthly_review/presentation/widgets/postcard_shelf.dart';
import '../../../session/presentation/avatar_providers.dart';
import '../../../session/presentation/session_controller.dart';
import '../us_providers.dart';

/// Biz's "Bu ay" card (the board's `biz`): a taped, stitched paper saying
/// what happened between the two of you this month: "Ekim kartpostalınız
/// hazır", the two faces and a line. A review in reach is offered by the
/// same paper (one tap).
///
/// Only at the month's end: the card exists inside the review window (the
/// month's last days and the quiet two after it, see [ReviewWindow]) and
/// only when it has something to say. The rest of the month there is no
/// card at all, and the week leads Biz.
class BizMonthCard extends ConsumerWidget {
  const BizMonthCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final window = ref.watch(reviewWindowProvider);
    if (window.isNone) return const SizedBox.shrink();
    final entry = ref.watch(reviewEntryProvider);
    final cards = ref.watch(monthlyCardsProvider);
    final today = ref.watch(usTodayProvider);
    // While either read is on its way, hold the card's place so Biz does not
    // jump; a failed read simply leaves it out.
    if ((entry.isLoading && !entry.hasValue) ||
        (cards.isLoading && !cards.hasValue)) {
      return const Padding(
        padding: EdgeInsets.only(top: _gap),
        child: Skeleton(child: SkeletonBox(height: 112)),
      );
    }
    final month = bizMonth(
      entry: entry.value?.kind ?? ReviewEntryKind.none,
      cards: cards.value ?? const [],
      today: today,
    );
    final reviewMonth =
        entry.value?.state?.month ??
        window.month ??
        DateTime.utc(today.year, today.month);
    return switch (month.kind) {
      BizMonthKind.review => _ReviewRow(
        kind: month.entry,
        month: reviewMonth,
        monthKey: entry.value?.window.monthKey ?? window.monthKey,
      ),
      BizMonthKind.card => _CardRow(card: month.card!),
      // Inside the window with nothing to say (the month hidden, or done
      // with no postcard to show): no card.
      BizMonthKind.idle => const SizedBox.shrink(),
    };
  }
}

/// The space between the hero and the card, the tape's room included.
const double _gap = 8;

class _Frame extends ConsumerWidget {
  const _Frame({
    super.key,
    required this.title,
    required this.body,
    this.onPressed,
  });

  /// The title with its accent word between `<i>` marks.
  final String title;
  final String body;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final at = context.at;
    return Padding(
      // The gap under the hero, and room for the tape above the paper.
      padding: const EdgeInsets.only(top: _gap + 12),
      child: AtPaper(
        onPressed: onPressed,
        semanticLabel: onPressed == null
            ? null
            : '${l10n.monthlyBizEyebrow}. ${atPlain(title)}',
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        tapes: const [AtTapeSpec(AtHue.nar, left: 24)],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AtEyebrow(l10n.monthlyBizEyebrow, onPaper: true),
            const SizedBox(height: 6),
            Text.rich(
              atRich(
                title,
                AtType.h3.copyWith(
                  color: at.ink,
                  fontSize: 22,
                  height: 27 / 22,
                ),
              ),
              textScaler: AtchaType.displayScaler(context),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                AtAvPair(
                  size: 24,
                  onPaper: true,
                  first:
                      ref.watch(myAvatarImageProvider) ??
                      const AssetImage('assets/atcha/cast/avatar_hilo.webp'),
                  second:
                      ref.watch(partnerAvatarImageProvider) ??
                      const AssetImage('assets/atcha/cast/avatar_selo.webp'),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(body, style: AtType.cap.copyWith(color: at.ink2)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewRow extends ConsumerWidget {
  const _ReviewRow({
    required this.kind,
    required this.month,
    required this.monthKey,
  });

  final ReviewEntryKind kind;
  final DateTime month;
  final String monthKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tr = TrMonth.of1(month.month);
    final (title, body) = switch (kind) {
      ReviewEntryKind.resume => (
        l10n.monthlyEntryResumeTitle,
        l10n.monthlyEntryResumeBody,
      ),
      ReviewEntryKind.waiting => (
        l10n.monthlyEntryWaitingTitle,
        l10n.monthlyEntryWaitingBody(
          ref.watch(sessionProvider).value?.partner?.firstName ??
              l10n.partnerFallbackName,
        ),
      ),
      ReviewEntryKind.opened => (
        l10n.monthlyEntryOpenedTitle,
        l10n.monthlyEntryOpenedBody,
      ),
      ReviewEntryKind.talk => (
        l10n.monthlyEntryTalkTitle,
        l10n.monthlyEntryTalkBody,
      ),
      ReviewEntryKind.quiet => (
        l10n.monthlyEntryQuiet(tr.to),
        l10n.monthlyEntryMinutes,
      ),
      _ => (l10n.monthlyIntroTitle(tr.name), l10n.monthlyEntryMinutes),
    };
    Future<void> open() async {
      await context.push(Routes.monthlyReviewOf(monthKey));
      ref
        ..invalidate(reviewStateProvider(monthKey))
        ..invalidate(reviewEntryProvider)
        ..invalidate(monthlyCardsProvider);
    }

    return _Frame(
      key: const ValueKey('biz-month'),
      title: title,
      body: body,
      onPressed: open,
    );
  }
}

class _CardRow extends StatelessWidget {
  const _CardRow({required this.card});

  final MonthlyCard card;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tr = TrMonth.of1(card.month.month);
    final (title, body) = switch (card.seal) {
      SealLevel.full => (
        l10n.monthlyBizSealedTitle(tr.name),
        card.words.isEmpty
            ? l10n.monthlyBizSealedBody
            : card.words.map((w) => w.text).join(' & '),
      ),
      SealLevel.half => (
        l10n.monthlyBizHalfTitle(tr.name),
        l10n.monthlyBizHalfBody,
      ),
      SealLevel.none => (
        l10n.monthlyBizOpenTitle(tr.name),
        l10n.monthlyBizOpenBody,
      ),
    };
    return _Frame(
      key: const ValueKey('biz-month'),
      title: title,
      body: body,
      onPressed: () => context.push(Routes.monthlyCard(card.monthKey)),
    );
  }
}

/// Kartpostallarımız: the postcards of the months you looked back on, newest
/// first, as a shelf. Nothing when there are none (a month without one
/// leaves no empty slot).
class BizPostcards extends ConsumerWidget {
  const BizPostcards({super.key, required this.side});

  /// The screen's horizontal inset on this device.
  final double side;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cards = ref.watch(monthlyCardsProvider).value;
    if (cards == null || cards.isEmpty) return const SizedBox.shrink();
    return PostcardShelf(
      cards: cards,
      title: context.l10n.monthlyBizDeck,
      side: side,
      onAll: () => unawaited(context.push(Routes.postcards)),
      onCard: (c) => unawaited(context.push(Routes.monthlyCard(c.monthKey))),
    );
  }
}
