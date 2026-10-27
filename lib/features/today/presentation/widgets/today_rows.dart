import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../../play/presentation/hub/atolye_looks.dart';
import 'today_loop.dart';
import 'today_rail.dart';

/// How a day's step looks as a row of the board (`row()`): a tile with a
/// paper-cut object or a thread icon, a title, one quiet line.
@immutable
class TodayRowLook {
  const TodayRowLook(this.hue, {this.object, this.icon})
    : assert(object != null || icon != null);

  final AtHue hue;
  final String? object;
  final String? icon;

  /// The day's question: the sun; sealed, it is the rose envelope.
  static TodayRowLook of(TodayEntry e) {
    switch (e.slot) {
      case TodaySlot.question:
        return e.waitingForPartner
            ? const TodayRowLook(AtHue.rose, object: 'letter')
            : const TodayRowLook(AtHue.saffron, icon: AtIcons.today);
      case TodaySlot.quiz:
      case TodaySlot.game:
        final look = gameLook(e.gameTypeId ?? '');
        return TodayRowLook(look.hue, object: look.object, icon: look.icon);
    }
  }
}

/// The day's steps that are not the open card, as board rows joined by the
/// accumulating rail: the line runs through the rows at their trailing edge,
/// where the board puts a tick or a chevron, and fills as the two of you
/// finish things.
class TodayRows extends StatelessWidget {
  const TodayRows({
    super.key,
    required this.entries,
    required this.states,
    this.endPadding = 0,
  });

  /// The rows, in the day's order.
  final List<TodayEntry> entries;

  /// The rail state of each entry, in the same order.
  final List<RailState> states;

  /// Space kept clear at the trailing edge (the standing pair on the shelf).
  final double endPadding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(end: endPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, e) in entries.indexed)
            TodayRow(
              entry: e,
              rail: states[i],
              previous: i == 0 ? null : states[i - 1],
              last: i == entries.length - 1,
            ),
        ],
      ),
    );
  }
}

/// One row of the day.
class TodayRow extends StatelessWidget {
  const TodayRow({
    super.key,
    required this.entry,
    required this.rail,
    this.previous,
    this.last = false,
  });

  final TodayEntry entry;
  final RailState rail;
  final RailState? previous;
  final bool last;

  /// The row's words: the topic first, then where the two of you are.
  static String metaOf(BuildContext context, TodayEntry e) {
    final l10n = context.l10n;
    return [
      ?e.subtitle,
      e.locked ? l10n.todayLockedStatus : e.status,
      if (e.unread > 0) l10n.todayUnreadMessages(e.unread),
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final e = entry;
    final look = TodayRowLook.of(e);
    final meta = metaOf(context, e);
    final title = e.slot == TodaySlot.question
        ? context.l10n.faceQuestion
        : e.title;
    return IntrinsicHeight(
      key: ValueKey('today-row-${e.slot.name}'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: AtchaPressable(
              onPressed: e.onOpen,
              semanticLabel: e.locked
                  ? context.l10n.todayLockedSemantics('$title. $meta')
                  : '$title. $meta',
              excludeChildSemantics: true,
              scaleOnPress: false,
              builder: (context, state) => AtRow(
                title: title,
                meta: meta,
                hue: look.hue,
                object: look.object,
                icon: look.icon,
                trailing: e.locked
                    ? AtIcon(AtIcons.key, size: 18, color: context.at.ivory3)
                    : const SizedBox.shrink(),
              ),
            ),
          ),
          const SizedBox(width: 6),
          TodayRailCell(state: rail, previous: previous, isLast: last),
        ],
      ),
    );
  }
}
