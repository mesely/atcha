import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/analytics/analytics.dart';
import '../../../../design/design.dart';

/// Today before the partner joins (docs/research/deep-research-2026-10,
/// report 6 "bekleme odası"): the user's own side of the first question,
/// then three small things to do instead of an empty page. No guilt copy:
/// nothing here says the partner is late.
class WaitingRoomCard extends ConsumerStatefulWidget {
  const WaitingRoomCard({super.key, required this.answered, this.partnerName});

  /// The user has left their answer to today's question.
  final bool answered;

  /// The invited partner's name when known.
  final String? partnerName;

  @override
  ConsumerState<WaitingRoomCard> createState() => _WaitingRoomCardState();
}

class _WaitingRoomCardState extends ConsumerState<WaitingRoomCard> {
  @override
  void initState() {
    super.initState();
    unawaited(
      ref
          .read(analyticsProvider)
          .track(
            AnalyticsEvent.waitingRoomViewed,
            props: {
              AnalyticsProp.status: widget.answered ? 'answered' : 'open',
            },
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final name = widget.partnerName;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(24)),
        color: context.veil(0.06),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.answered) ...[
            Row(
              children: [
                Icon(AtchaIcons.mail, size: 18, color: colors.textSecondary),
                const SizedBox(width: AtchaSpace.sm),
                Expanded(
                  child: Text(
                    l10n.waitingRoomTitle,
                    style: type.headline.copyWith(color: colors.textPrimary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AtchaSpace.xs),
            Text(
              name == null || name.isEmpty
                  ? l10n.waitingRoomBodyAnonymous
                  : l10n.waitingRoomBody(name),
              style: type.subhead.copyWith(color: colors.textSecondary),
            ),
          ] else
            Text(
              l10n.waitingRoomAnswerFirst,
              style: type.subhead.copyWith(color: colors.textSecondary),
            ),
          const SizedBox(height: AtchaSpace.sm),
          _Action(
            icon: AtchaIcons.share,
            label: l10n.waitingRoomShare,
            onPressed: () => context.push(Routes.connect),
          ),
          _Action(
            icon: AtchaIcons.dateIdeas,
            label: l10n.waitingRoomIdea,
            onPressed: () => context.push(Routes.dateIdeas),
          ),
          _Action(
            icon: AtchaIcons.anniversary,
            label: l10n.waitingRoomDate,
            onPressed: () => context.push(Routes.importantDates),
          ),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: label,
      excludeChildSemantics: true,
      builder: (context, state) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AtchaSpace.minTarget),
        child: Row(
          children: [
            Icon(icon, size: 20, color: colors.rose),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: Text(
                label,
                style: context.type.subhead.copyWith(color: colors.textPrimary),
              ),
            ),
            Icon(AtchaIcons.forward, size: 16, color: colors.textTertiary),
          ],
        ),
      ),
    );
  }
}
