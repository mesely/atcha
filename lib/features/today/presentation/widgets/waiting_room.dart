import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/analytics/analytics.dart';
import '../../../../design/design.dart';

/// Today before the partner joins (docs/research/deep-research-2026-10,
/// report 6 "bekleme odası"): the user's own side of the first question in
/// the card, and under it the one other thing worth doing now, the
/// invitation. No guilt copy: nothing here says the partner is late.
class TodayInvite extends ConsumerStatefulWidget {
  const TodayInvite({super.key, required this.answered});

  /// The user has left their answer to today's question.
  final bool answered;

  @override
  ConsumerState<TodayInvite> createState() => _TodayInviteState();
}

class _TodayInviteState extends ConsumerState<TodayInvite> {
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
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: AtButton(
        key: const ValueKey('today-invite'),
        // The page's one main action before your partner joins: filled.
        kind: AtButtonKind.canvas,
        icon: AtIcons.share,
        label: context.l10n.waitingRoomShare,
        onPressed: () => unawaited(context.push(Routes.connect)),
      ),
    );
  }
}
