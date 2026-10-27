import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../design/art/love.dart';
import '../../../design/design.dart';
import '../../session/presentation/avatar_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../domain/review_entry_rules.dart';
import '../domain/tr_month.dart';
import 'monthly_review_providers.dart';
import 'widgets/bab_frame.dart';
import 'widgets/postcard_shelf.dart';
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
/// days of the month: the taped paper of the board's `bab_hero`, and under it
/// the postcards of earlier months. Draws nothing outside the window, nothing
/// once the month is done, and only a quiet row in the two days after.
///
/// Calm by rule: an invitation, never a countdown ("son 2 gün" and friends
/// are not said), and "Bu ay değil" hides it for the month without telling
/// anyone.
class MonthlyReviewEntryCard extends ConsumerWidget {
  const MonthlyReviewEntryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entry = ref.watch(reviewEntryProvider).value;
    if (entry == null || !entry.visible) return const SizedBox.shrink();
    final month = entry.state?.month ?? entry.window.month!;
    final cards = ref.watch(monthlyCardsProvider).value ?? const [];
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          switch (entry.kind) {
            ReviewEntryKind.quiet => _QuietRow(
              month: month,
              onPressed: () => _open(context, ref, entry),
            ),
            ReviewEntryKind.waiting => _WaitingRow(
              partner:
                  ref.watch(sessionProvider).value?.partner?.firstName ?? '',
              onPressed: () => _open(context, ref, entry),
            ),
            _ => _EntryHero(
              kind: entry.kind,
              month: month,
              left: ref.watch(myAvatarImageProvider),
              right: ref.watch(partnerAvatarImageProvider),
              onPressed: () => _open(context, ref, entry),
              onHide: () => unawaited(
                ref
                    .read(reviewHiddenProvider.notifier)
                    .hide(entry.window.monthKey),
              ),
            ),
          },
          if (cards.isNotEmpty)
            PostcardShelf(
              cards: cards,
              title: context.l10n.monthlyPrevCards,
              onAll: () => unawaited(context.push(Routes.postcards)),
              onCard: (c) =>
                  unawaited(context.push(Routes.monthlyCard(c.monthKey))),
            ),
        ],
      ),
    );
  }
}

class _EntryHero extends StatelessWidget {
  const _EntryHero({
    required this.kind,
    required this.month,
    required this.onPressed,
    required this.onHide,
    this.left,
    this.right,
  });

  final ReviewEntryKind kind;
  final DateTime month;
  final VoidCallback onPressed;
  final VoidCallback onHide;
  final ImageProvider? left;
  final ImageProvider? right;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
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
        l10n.monthlyIntroTitle(tr.name),
        l10n.monthlyEntryInviteBody,
        l10n.monthlyEntryStart,
        AtchaLove.gaze,
      ),
    };
    final invite = kind == ReviewEntryKind.invite;
    // The pair stands over the paper's top-right corner; the words keep to
    // the left of it, and at large text it steps out.
    final large = MediaQuery.textScalerOf(context).scale(14) > 20;
    const sceneHeight = 150.0;
    return Padding(
      // Room above the paper for the figure's head.
      padding: EdgeInsets.only(top: large ? 24 : 80),
      child: LayoutBuilder(
        builder: (context, box) {
          final sceneWidth = sceneHeight * love.aspect;
          final textMax = large
              ? double.infinity
              : (box.maxWidth - 44 - sceneWidth).clamp(140.0, 230.0);
          return AtPaper(
            key: const ValueKey('monthly-entry'),
            padding: EdgeInsets.zero,
            tapes: const [AtTapeSpec(AtHue.nar, left: 24)],
            over: [
              if (!large)
                Positioned(
                  right: 14,
                  top: -92,
                  child: BabScene(love, height: sceneHeight),
                ),
            ],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 26, 22, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AtEyebrow(l10n.monthlyEntryEyebrow, onPaper: true),
                      const SizedBox(height: 8),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: large ? double.infinity : textMax - 10,
                        ),
                        child: Semantics(
                          header: true,
                          child: Text.rich(
                            atRich(
                              title,
                              AtType.h3.copyWith(
                                color: at.ink,
                                fontSize: 28,
                                height: 33 / 28,
                              ),
                            ),
                            textScaler: AtchaType.displayScaler(context),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: textMax),
                        child: Text(
                          body,
                          style: AtType.small.copyWith(color: at.ink2),
                        ),
                      ),
                      if (invite) ...[
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            AtAvPair(
                              size: 26,
                              onPaper: true,
                              first:
                                  left ??
                                  const AssetImage(
                                    'assets/atcha/cast/avatar_hilo.webp',
                                  ),
                              second:
                                  right ??
                                  const AssetImage(
                                    'assets/atcha/cast/avatar_selo.webp',
                                  ),
                            ),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                l10n.monthlyEntryMinutes,
                                style: AtType.cap.copyWith(color: at.ink2),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 16),
                      AtButton(
                        key: const ValueKey('monthly-entry-cta'),
                        label: cta,
                        onPressed: () {
                          unawaited(AtchaHaptics.light());
                          onPressed();
                        },
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
                  // Side by side when they fit; one under the other when
                  // the text is large.
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AtIcon(AtIcons.info, size: 16, color: at.ink2),
                          const SizedBox(width: 6),
                          AtLink(
                            l10n.monthlyIntroWhy,
                            key: const ValueKey('monthly-entry-why'),
                            onPaper: true,
                            onPressed: () => unawaited(showReviewWhy(context)),
                          ),
                        ],
                      ),
                      AtLink(
                        l10n.monthlyEntryNotNow,
                        key: const ValueKey('monthly-entry-hide'),
                        onPaper: true,
                        onPressed: onHide,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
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
    final at = context.at;
    return AtFelt(
      key: const ValueKey('monthly-entry-waiting'),
      flat: true,
      radius: 18,
      onPressed: onPressed,
      semanticLabel: atPlain(l10n.monthlyEntryWaitingTitle),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          const AtTile(hue: AtHue.nar, object: 'letter', size: 46),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  atRich(
                    l10n.monthlyEntryWaitingTitle,
                    AtType.lead.copyWith(
                      fontSize: 18,
                      height: 22 / 18,
                      color: at.ivory,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.monthlyEntryWaitingBody(
                    partner.isEmpty ? l10n.partnerFallbackName : partner,
                  ),
                  style: AtType.cap.copyWith(color: at.ivory2),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          AtIcon(AtIcons.hourglass, size: 22, color: at.ivory3),
        ],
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
    final text = context.l10n.monthlyEntryQuiet(TrMonth.of1(month.month).to);
    return AtRow(
      key: const ValueKey('monthly-entry-quiet'),
      title: text,
      hue: AtHue.nar,
      icon: AtIcons.stamp,
      onPressed: onPressed,
    );
  }
}

/// The thin "Bu Ay Biz hazır" row on Today (the board's `row('Bu Ay Biz
/// hazır', '6 dk · ayrı ayrı', 'nar', stamp)`). Draws nothing outside the
/// window, nothing while your answers wait in the envelope, and nothing once
/// your part is done: it is there only when there is something for you to do.
class MonthlyReviewTodayLine extends ConsumerWidget {
  const MonthlyReviewTodayLine({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entry = ref.watch(reviewEntryProvider).value;
    if (entry == null || !showsOnToday(entry.kind, entry.window)) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final (title, meta) = switch (entry.kind) {
      ReviewEntryKind.resume => (
        l10n.monthlyTodayTitle,
        l10n.monthlyTodayMetaContinue,
      ),
      ReviewEntryKind.opened => (
        l10n.monthlyTodayTitle,
        l10n.monthlyTodayMetaOpened,
      ),
      ReviewEntryKind.talk => (
        l10n.monthlyTodayTitle,
        l10n.monthlyTodayMetaTalk,
      ),
      _ => (l10n.monthlyTodayTitleReady, l10n.monthlyTodayMetaReady),
    };
    return AtRow(
      key: const ValueKey('monthly-today-line'),
      title: title,
      meta: meta,
      hue: AtHue.nar,
      icon: AtIcons.stamp,
      onPressed: () => _open(context, ref, entry),
    );
  }
}
