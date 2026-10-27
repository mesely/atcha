import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../domain/review_models.dart';
import '../../domain/tr_month.dart';
import 'postcard.dart';

/// A row of postcard thumbnails under a section header ("Önceki
/// kartpostallar … Tümü"), each a little off true. It bleeds to the screen's
/// edge on the right so the next one shows, as the board draws it.
class PostcardShelf extends StatelessWidget {
  const PostcardShelf({
    super.key,
    required this.cards,
    required this.title,
    required this.onAll,
    required this.onCard,
    this.maxItems = 8,
    this.top = 26,
    this.side = 0,
  });

  final List<MonthlyCard> cards;
  final String title;
  final VoidCallback onAll;
  final void Function(MonthlyCard card) onCard;
  final int maxItems;
  final double top;

  /// The page's own horizontal inset, when the shelf is not inside a padded
  /// column (Biz): the header and the first card keep to it.
  final double side;

  static const List<double> _tilts = [-2, 1.6, -1];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // The month's name grows with text; the shelf makes room.
    final extra = MediaQuery.textScalerOf(context).scale(18) - 18;
    final shown = cards.take(maxItems).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: side),
          child: AtSectionHeader(
            title,
            meta: l10n.monthlyBizDeckAll,
            onMeta: onAll,
            top: top,
          ),
        ),
        SizedBox(
          height: 150 + extra,
          child: ListView.separated(
            key: const ValueKey('biz-postcards'),
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            padding: EdgeInsets.fromLTRB(side, 0, side, 10),
            itemCount: shown.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) => Align(
              alignment: Alignment.topCenter,
              child: AtchaPressable(
                onPressed: () => onCard(shown[i]),
                semanticLabel: l10n.monthlyCardMonth(
                  TrMonth.of1(shown[i].month.month).name,
                ),
                excludeChildSemantics: true,
                pressScale: context.motion.pressScaleSubtle,
                borderRadius: BorderRadius.circular(22),
                builder: (context, state) => PostcardTile(
                  card: shown[i],
                  tilt: _tilts[i % _tilts.length],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
