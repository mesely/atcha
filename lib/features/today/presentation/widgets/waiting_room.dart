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
///
/// Drawn as the board's rows: a tile, a title, a chevron. When the user has
/// not answered yet, one quiet line leads in; once they have, the headline
/// above says what is happening and the rows follow it.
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
    final at = context.at;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 28),
        if (!widget.answered) ...[
          Text(
            l10n.waitingRoomAnswerFirst,
            style: AtType.small.copyWith(color: at.ivory2),
          ),
          const SizedBox(height: 6),
        ],
        _Action(
          icon: AtIcons.share,
          hue: AtHue.coral,
          label: l10n.waitingRoomShare,
          onPressed: () => context.push(Routes.connect),
        ),
        _Action(
          object: 'mug',
          hue: AtHue.kraft,
          label: l10n.waitingRoomIdea,
          onPressed: () => context.push(Routes.dateIdeas),
        ),
        _Action(
          icon: AtIcons.calendar,
          hue: AtHue.lav,
          label: l10n.waitingRoomDate,
          onPressed: () => context.push(Routes.importantDates),
        ),
      ],
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    this.icon,
    this.object,
    required this.hue,
    required this.label,
    required this.onPressed,
  });

  final String? icon;
  final String? object;
  final AtHue hue;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: label,
      excludeChildSemantics: true,
      scaleOnPress: false,
      builder: (context, state) =>
          AtRow(title: label, hue: hue, icon: icon, object: object),
    );
  }
}
