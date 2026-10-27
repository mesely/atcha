import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../../dates/domain/date_idea.dart';
import '../../../premium/presentation/widgets/atcha_plus_pill.dart';
import '../play_format.dart';
import 'atolye_looks.dart';

/// How long a date idea takes, as the board says it ("2 saat", "45 dk"); the
/// place when the catalogue does not say ("Evde", "Dışarıda"); nothing else.
String ideaWhen(BuildContext context, DateIdea idea) {
  final l10n = context.l10n;
  final m = idea.minutes;
  if (m != null && m > 0) {
    if (m < 60) return l10n.exploreIdeaMinutes(m);
    final hours = m / 60;
    final text = hours == hours.roundToDouble()
        ? '${hours.round()}'
        : hours.toStringAsFixed(1).replaceFirst('.', ',');
    return l10n.exploreIdeaHours(text);
  }
  if (idea.tags.contains(IdeaTag.evde)) return l10n.ideasTagEvde;
  if (idea.tags.contains(IdeaTag.disarida)) return l10n.ideasTagDisarida;
  return '';
}

/// A date idea on Keşfet (the board's `kesfet-dates` plate): a big
/// paper-cut object on a tinted plate, the idea's name in the serif, and how
/// long it takes.
class IdeaTeaserCard extends StatelessWidget {
  const IdeaTeaserCard({
    super.key,
    required this.idea,
    required this.onPressed,
    this.panelHeight = 130,
    this.locked = false,
  });

  final DateIdea idea;
  final VoidCallback onPressed;
  final double panelHeight;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final title = localized(context, idea.title);
    final when = ideaWhen(context, idea);
    final (object, hue) = ideaLook(idea.id, idea.art);
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: [
        title,
        if (when.isNotEmpty) when,
        if (locked) context.l10n.playLockedPremium,
      ].join(', '),
      excludeChildSemantics: true,
      borderRadius: BorderRadius.circular(22),
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                height: panelHeight,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: at.hue(hue).paper,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: const [
                    BoxShadow(color: Color(0x4714020A), offset: Offset(0, 2)),
                    BoxShadow(
                      color: Color(0x990A0005),
                      offset: Offset(0, 12),
                      blurRadius: 16,
                      spreadRadius: -10,
                    ),
                  ],
                ),
                child: AtObject(object, hue, size: 84),
              ),
              if (locked)
                const Positioned(
                  top: 8,
                  right: 8,
                  child: AtchaPlusPill(dense: true, onPaper: true),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 10, 2, 0),
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AtType.lead.copyWith(
                fontSize: 18,
                height: 22 / 18,
                color: at.ivory,
              ),
              textScaler: AtchaType.displayScaler(context),
            ),
          ),
          if (when.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 3, 2, 0),
              child: Text(when, style: AtType.cap.copyWith(color: at.ivory3)),
            ),
        ],
      ),
    );
  }
}

/// The last plate of the ideas shelf: how many more wait.
class MoreIdeasCard extends StatelessWidget {
  const MoreIdeasCard({
    super.key,
    required this.label,
    required this.onPressed,
    this.panelHeight = 130,
  });

  final String label;
  final VoidCallback onPressed;
  final double panelHeight;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: label,
      excludeChildSemantics: true,
      borderRadius: BorderRadius.circular(22),
      builder: (context, state) => SizedBox(
        height: panelHeight,
        child: AtFelt(
          flat: true,
          radius: 22,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AtIcon(AtIcons.forward, size: 26, color: at.ivory2),
                const SizedBox(height: 8),
                Text(label, style: AtType.small.copyWith(color: at.ivory2)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A row you scroll sideways on a phone (the first card starts on the gutter
/// and the last runs off the page); a balanced grid of at most
/// [maxGridItems] on a wide window.
class ShelfOrGrid extends StatelessWidget {
  const ShelfOrGrid({
    super.key,
    required this.children,
    required this.itemWidth,
    required this.side,
    this.minTileWidth,
    this.maxGridItems = 12,
    this.spacing = 12,
    this.runSpacing = 24,
    this.equalHeight = false,
  });

  final List<Widget> children;
  final double itemWidth;
  final double side;
  final double? minTileWidth;
  final int maxGridItems;
  final double spacing;
  final double runSpacing;

  /// Every card as tall as the tallest (journeys); otherwise each its own.
  final bool equalHeight;

  @override
  Widget build(BuildContext context) {
    if (context.breakpoint.isWide) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: side),
        child: BalancedGrid(
          columns: 6,
          minTileWidth: minTileWidth ?? itemWidth,
          spacing: spacing,
          runSpacing: runSpacing,
          evenRows: true,
          children: children.take(maxGridItems).toList(),
        ),
      );
    }
    Widget row = Row(
      crossAxisAlignment: equalHeight
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.start,
      children: [
        for (final (i, c) in children.indexed) ...[
          if (i > 0) SizedBox(width: spacing),
          SizedBox(width: itemWidth, child: c),
        ],
      ],
    );
    if (equalHeight) row = IntrinsicHeight(child: row);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      padding: EdgeInsets.symmetric(horizontal: side),
      child: row,
    );
  }
}
