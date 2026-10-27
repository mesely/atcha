import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../session/presentation/session_controller.dart';
import '../domain/review_entry_rules.dart';
import '../domain/tr_month.dart';
import 'monthly_review_providers.dart';
import 'widgets/why_sheet.dart';

/// Opens the review for [entry]'s month, then refreshes what the entry shows.
Future<void> _open(
  BuildContext context,
  WidgetRef ref,
  ReviewEntry entry,
) async {
  final key = entry.window.monthKey;
  await context.push(Routes.monthlyReviewOf(key));
  ref
    ..invalidate(reviewStateProvider(key))
    ..invalidate(reviewEntryProvider);
}

/// The monthly review's entry for the top of Keşfet during the last five
/// days of the month. Draws nothing outside the window, nothing once the
/// month is done, and only a quiet row in the two days after.
///
/// Calm by rule: an invitation, never a countdown ("son 2 gün" and friends
/// are not said), and "Bu ay olmasın" hides it for the month without telling
/// anyone.
class MonthlyReviewEntryCard extends ConsumerWidget {
  const MonthlyReviewEntryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entry = ref.watch(reviewEntryProvider).value;
    if (entry == null || !entry.visible) return const SizedBox.shrink();
    final month = entry.state?.month ?? entry.window.month!;
    return Padding(
      padding: const EdgeInsets.only(bottom: AtchaSpace.xl),
      child: switch (entry.kind) {
        ReviewEntryKind.quiet => _QuietRow(
          month: month,
          onPressed: () => _open(context, ref, entry),
        ),
        ReviewEntryKind.waiting => _WaitingRow(
          partner: ref.watch(sessionProvider).value?.partner?.firstName ?? '',
          onPressed: () => _open(context, ref, entry),
        ),
        _ => _EntryHero(
          kind: entry.kind,
          month: month,
          onPressed: () => _open(context, ref, entry),
          onHide: () => unawaited(
            ref.read(reviewHiddenProvider.notifier).hide(entry.window.monthKey),
          ),
        ),
      },
    );
  }
}

class _EntryHero extends StatelessWidget {
  const _EntryHero({
    required this.kind,
    required this.month,
    required this.onPressed,
    required this.onHide,
  });

  final ReviewEntryKind kind;
  final DateTime month;
  final VoidCallback onPressed;
  final VoidCallback onHide;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = context.type;
    final tr = TrMonth.of1(month.month);
    final (title, body, cta, love) = switch (kind) {
      ReviewEntryKind.resume => (
        l10n.monthlyEntryResumeTitle,
        l10n.monthlyEntryResumeBody,
        l10n.monthlyEntryResume,
        AtchaLove.think,
      ),
      ReviewEntryKind.opened => (
        l10n.monthlyEntryOpenedTitle,
        l10n.monthlyEntryOpenedBody,
        l10n.monthlyEntryOpened,
        AtchaLove.cheers,
      ),
      ReviewEntryKind.talk => (
        l10n.monthlyEntryTalkTitle,
        l10n.monthlyEntryTalkBody,
        l10n.monthlyEntryResume,
        AtchaLove.earwhisper,
      ),
      _ => (
        l10n.monthlyEntryInviteTitle(tr.to),
        l10n.monthlyEntryInviteBody,
        l10n.monthlyEntryStart,
        AtchaLove.gaze,
      ),
    };
    return PaperCard(
      key: const ValueKey('monthly-entry'),
      padding: const EdgeInsets.fromLTRB(
        AtchaSpace.xl,
        AtchaSpace.xl,
        AtchaSpace.lg,
        AtchaSpace.md,
      ),
      onPressed: onPressed,
      semanticLabel: '${l10n.monthlyEntryEyebrow}. $title',
      child: Builder(
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _TextAndArt(
              art: LoveFigure(love, height: 150, settle: false),
              text: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Eyebrow(
                    l10n.monthlyEntryEyebrow,
                    color: context.inkSecondary,
                  ),
                  const SizedBox(height: AtchaSpace.sm),
                  Text(
                    title,
                    style: type.questionCompact.copyWith(color: context.ink),
                    textScaler: AtchaType.displayScaler(context),
                  ),
                  const SizedBox(height: AtchaSpace.sm),
                  Text(
                    body,
                    style: type.subhead.copyWith(color: context.inkSecondary),
                  ),
                ],
              ),
              cta: AtchaButton.primary(
                key: const ValueKey('monthly-entry-cta'),
                label: cta,
                compact: true,
                haptic: AtchaHaptic.light,
                onPressed: onPressed,
              ),
            ),
            const SizedBox(height: AtchaSpace.xs),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                AtchaButton.tertiary(
                  key: const ValueKey('monthly-entry-why'),
                  label: l10n.monthlyIntroWhy,
                  icon: AtchaIcons.info,
                  compact: true,
                  onPressed: () => unawaited(showReviewWhy(context)),
                ),
                AtchaButton.tertiary(
                  key: const ValueKey('monthly-entry-hide'),
                  label: l10n.monthlyEntryNotNow,
                  compact: true,
                  onPressed: onHide,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Your answers are in the envelope: one quiet row, no action asked.
class _WaitingRow extends StatelessWidget {
  const _WaitingRow({required this.partner, required this.onPressed});

  final String partner;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    return AtchaPressable(
      key: const ValueKey('monthly-entry-waiting'),
      onPressed: onPressed,
      semanticLabel: l10n.monthlyEntryWaitingTitle,
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => GlassSurface(
        padding: const EdgeInsets.symmetric(
          horizontal: AtchaSpace.lg,
          vertical: AtchaSpace.md,
        ),
        child: Row(
          children: [
            const TopicMedal('anilar', size: 44),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.monthlyEntryWaitingTitle,
                    style: type.bodyStrong.copyWith(color: colors.textPrimary),
                  ),
                  const SizedBox(height: AtchaSpace.xxs),
                  Text(
                    l10n.monthlyEntryWaitingBody(
                      partner.isEmpty ? l10n.partnerFallbackName : partner,
                    ),
                    style: type.footnote.copyWith(color: colors.textSecondary),
                  ),
                ],
              ),
            ),
            Icon(AtchaIcons.lock, size: 18, color: colors.textTertiary),
          ],
        ),
      ),
    );
  }
}

/// The two days after the month: a quiet row, never promoted.
class _QuietRow extends StatelessWidget {
  const _QuietRow({required this.month, required this.onPressed});

  final DateTime month;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return AtchaPressable(
      key: const ValueKey('monthly-entry-quiet'),
      onPressed: onPressed,
      semanticLabel: context.l10n.monthlyEntryQuiet(
        TrMonth.of1(month.month).to,
      ),
      excludeChildSemantics: true,
      builder: (context, state) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AtchaSpace.sm),
        child: Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.monthlyEntryQuiet(TrMonth.of1(month.month).to),
                style: type.subhead.copyWith(color: colors.textSecondary),
              ),
            ),
            Icon(AtchaIcons.forward, size: 16, color: colors.textTertiary),
          ],
        ),
      ),
    );
  }
}

/// The thin "Bu Ay Biz hazır" line under Today's closure. Draws nothing
/// outside the window, nothing while your answers wait in the envelope, and
/// nothing once your part is done: it is there only when there is something
/// for you to do.
class MonthlyReviewTodayLine extends ConsumerWidget {
  const MonthlyReviewTodayLine({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entry = ref.watch(reviewEntryProvider).value;
    if (entry == null || !showsOnToday(entry.kind, entry.window)) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final text = switch (entry.kind) {
      ReviewEntryKind.resume => l10n.monthlyTodayContinue,
      ReviewEntryKind.opened => l10n.monthlyTodayOpened,
      ReviewEntryKind.talk => l10n.monthlyTodayTalk,
      _ => l10n.monthlyTodayReady,
    };
    return AtchaPressable(
      key: const ValueKey('monthly-today-line'),
      onPressed: () => _open(context, ref, entry),
      semanticLabel: text,
      excludeChildSemantics: true,
      minSize: const Size(double.infinity, 56),
      builder: (context, state) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AtchaSpace.sm),
        child: Row(
          children: [
            const TopicMedal('anilar', size: 40),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: Text(
                text,
                style: type.subhead.copyWith(color: colors.textPrimary),
              ),
            ),
            Icon(AtchaIcons.forward, size: 16, color: colors.textTertiary),
          ],
        ),
      ),
    );
  }
}

/// Words on one side, the couple on the other, in the text-safe / art split
/// of an illustrated panel: the art never enters the text's column and gives
/// way (stacked small, above) when the width is too narrow for both. Built
/// here because the card sits in a scrolling page, where the shared panel's
/// stretched row has no height to stretch to.
class _TextAndArt extends StatelessWidget {
  const _TextAndArt({required this.art, required this.text, required this.cta});

  final Widget art;
  final Widget text;
  final Widget cta;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      // At large text the words come first: no art beside or above them.
      final large = MediaQuery.textScalerOf(context).scale(14) > 20;
      final artWidth = large
          ? 0.0
          : IllustratedPanel.artWidthFor(
              box.maxWidth,
              artFraction: 0.3,
              minTextWidth: 170,
            );
      final column = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          text,
          const SizedBox(height: AtchaSpace.md),
          cta,
        ],
      );
      if (artWidth == 0) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!large) ...[
              SizedBox(height: 96, child: Center(child: art)),
              const SizedBox(height: AtchaSpace.md),
            ],
            column,
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(child: column),
          const SizedBox(width: AtchaSpace.md),
          SizedBox(
            width: artWidth,
            child: Align(alignment: Alignment.bottomRight, child: art),
          ),
        ],
      );
    },
  );
}
