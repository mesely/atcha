import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../design/design.dart';
import '../../../monthly_review/domain/biz_month.dart';
import '../../../monthly_review/domain/review_entry_rules.dart';
import '../../../monthly_review/domain/review_models.dart';
import '../../../monthly_review/domain/tr_month.dart';
import '../../../monthly_review/presentation/monthly_review_providers.dart';
import '../../../monthly_review/presentation/widgets/postcard.dart';
import '../../../monthly_review/presentation/widgets/review_seal.dart';
import '../../../session/presentation/session_controller.dart';
import '../us_providers.dart';
import 'biz_sections.dart' show scaledShelfHeight;

/// Biz's "Bu ay" card: what happened between the two of you this month. The
/// postcard's seal (empty, half, full) leads; a review in reach is offered
/// with one button; and when there is nothing yet it says, in words, when
/// the ritual comes round: never a zero.
class BizMonthCard extends ConsumerWidget {
  const BizMonthCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entry = ref.watch(reviewEntryProvider);
    final cards = ref.watch(monthlyCardsProvider);
    final today = ref.watch(usTodayProvider);
    final window = ref.watch(reviewWindowProvider);
    // While either read is on its way, hold the card's place so Biz does not
    // jump; a failed read simply leaves it out.
    if ((entry.isLoading && !entry.hasValue) ||
        (cards.isLoading && !cards.hasValue)) {
      return const Skeleton(child: SkeletonBox(height: 132));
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
      BizMonthKind.idle => _IdleRow(
        month: DateTime.utc(today.year, today.month),
      ),
    };
  }
}

class _Frame extends StatelessWidget {
  const _Frame({
    super.key,
    required this.seal,
    required this.title,
    required this.body,
    this.onPressed,
    this.cta,
  });

  final Widget seal;
  final String title;
  final String body;
  final VoidCallback? onPressed;
  final Widget? cta;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PaperCard(
      onPressed: onPressed,
      semanticLabel: onPressed == null
          ? null
          : '${l10n.monthlyBizEyebrow}. $title',
      padding: const EdgeInsets.all(AtchaSpace.lg + 2),
      child: Builder(
        builder: (context) => Row(
          children: [
            seal,
            const SizedBox(width: AtchaSpace.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Eyebrow(l10n.monthlyBizEyebrow, color: context.inkSecondary),
                  const SizedBox(height: AtchaSpace.xs),
                  Text(
                    title,
                    style: context.type.questionCompact.copyWith(
                      color: context.ink,
                      fontSize: 19,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: AtchaSpace.xs),
                  Text(
                    body,
                    style: context.type.footnote.copyWith(
                      color: context.inkSecondary,
                    ),
                  ),
                  if (cta != null) ...[
                    const SizedBox(height: AtchaSpace.md),
                    cta!,
                  ],
                ],
              ),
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
    final (title, body, cta) = switch (kind) {
      ReviewEntryKind.resume => (
        l10n.monthlyEntryResumeTitle,
        l10n.monthlyEntryResumeBody,
        l10n.monthlyEntryResume,
      ),
      ReviewEntryKind.waiting => (
        l10n.monthlyEntryWaitingTitle,
        l10n.monthlyEntryWaitingBody(
          ref.watch(sessionProvider).value?.partner?.firstName ??
              l10n.partnerFallbackName,
        ),
        null,
      ),
      ReviewEntryKind.opened => (
        l10n.monthlyEntryOpenedTitle,
        l10n.monthlyEntryOpenedBody,
        l10n.monthlyEntryOpened,
      ),
      ReviewEntryKind.talk => (
        l10n.monthlyEntryTalkTitle,
        l10n.monthlyEntryTalkBody,
        l10n.monthlyEntryResume,
      ),
      ReviewEntryKind.quiet => (
        l10n.monthlyEntryQuiet(tr.to),
        l10n.monthlyEntryInviteBody,
        l10n.monthlyEntryStart,
      ),
      _ => (
        l10n.monthlyEntryInviteTitle(tr.to),
        l10n.monthlyEntryInviteBody,
        l10n.monthlyEntryStart,
      ),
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
      seal: ReviewSeal(level: SealLevel.none, month: tr.name, size: 64),
      title: title,
      body: body,
      onPressed: open,
      cta: cta == null
          ? null
          : AtchaButton.primary(
              label: cta,
              compact: true,
              expand: false,
              onPressed: open,
            ),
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
      seal: ReviewSeal(
        level: card.seal,
        month: tr.name,
        year: '${card.month.year}',
        size: 64,
      ),
      title: title,
      body: body,
      onPressed: () => context.push(Routes.monthlyCard(card.monthKey)),
    );
  }
}

class _IdleRow extends StatelessWidget {
  const _IdleRow({required this.month});

  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _Frame(
      key: const ValueKey('biz-month'),
      seal: ReviewSeal(
        level: SealLevel.none,
        month: TrMonth.of1(month.month).name,
        size: 64,
      ),
      title: l10n.monthlyBizIdleTitle,
      body: l10n.monthlyBizIdleBody,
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
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: atchaSectionGap),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: side),
          child: SectionHeader(
            hue: AtchaHue.shared,
            title: l10n.monthlyBizDeck,
            actionLabel: l10n.monthlyBizDeckAll,
            onAction: () => unawaited(context.push(Routes.mementos)),
          ),
        ),
        const SizedBox(height: AtchaSpace.md),
        SizedBox(
          height: scaledShelfHeight(context, 172),
          child: ListView.separated(
            key: const ValueKey('biz-postcards'),
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: side),
            clipBehavior: Clip.none,
            itemCount: cards.length.clamp(0, 8),
            separatorBuilder: (_, _) => const SizedBox(width: AtchaSpace.lg),
            itemBuilder: (context, i) {
              final card = cards[i];
              return AtchaPressable(
                onPressed: () =>
                    context.push(Routes.monthlyCard(card.monthKey)),
                semanticLabel: l10n.monthlyCardMonth(
                  TrMonth.of1(card.month.month).name,
                ),
                excludeChildSemantics: true,
                pressScale: context.motion.pressScaleSubtle,
                builder: (context, state) => Align(
                  alignment: Alignment.topCenter,
                  child: Postcard(
                    card: card,
                    width: 172,
                    tilt: i.isEven ? -0.02 : 0.02,
                    compact: true,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
