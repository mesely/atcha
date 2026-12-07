import 'package:flutter/material.dart';

import '../../../../core/text/tr_case.dart';
import '../../../../design/design.dart';
import '../../domain/month_scene.dart';
import '../../domain/review_items.dart';
import '../../domain/review_models.dart';
import '../../domain/tr_month.dart';
import 'bab_frame.dart';
import 'month_style.dart';
import 'review_seal.dart';

/// The Kartpostal: a postcard from the two of you to the two of you, taped
/// to the page and a little off true. A scene of the pair on a wash of the
/// month's hue, the stamp in its corner, the month's name and the two words,
/// the two faces. Made only of your own words; no score, no count, no
/// streak. The topic you talked about and the small promises come under the
/// words when there are any.
///
/// The scene has its own ground so no text is ever set over the pair; the
/// stamp sits in the corner of that ground, clear of the figure.
class Postcard extends StatelessWidget {
  const Postcard({
    super.key,
    required this.card,
    this.width = 330,
    this.tilt = 0,
    this.sealPressIn = false,
    this.forShare = false,
    this.brief = false,
    this.leftImage,
    this.rightImage,
    this.status,
  });

  final MonthlyCard card;
  final double width;

  /// Degrees; a hand-placed card sits a little off true.
  final double tilt;

  /// The stamp lands on the card (once).
  final bool sealPressIn;

  /// Drawn for sharing as a picture: carries the Atcha mark.
  final bool forShare;

  /// Only the scene and the words (a card in a stack, where the next one
  /// covers its lower part).
  final bool brief;

  /// The two faces in the corner (Hilo and Selo until the couple's own).
  final ImageProvider? leftImage;
  final ImageProvider? rightImage;

  /// Where an unfinished card stands, said on the card under its month (in
  /// place of the words it does not have yet).
  final String? status;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final month = TrMonth.of1(card.month.month);
    final style = monthStyle(card.month.month);
    final tone = at.hue(style.hue);
    final love = sceneFor(card.scene, card.month);
    final washHeight = width * 0.56;
    final words = card.words;
    final topic = card.topic == null || card.topic == 'none'
        ? null
        : brief
        ? null
        : reviewItemOf(card.topic!)?.topic;
    final promises = brief ? const <CardPromise>[] : card.promises;

    final wordsText = words.isEmpty
        ? null
        : Text.rich(
            TextSpan(
              children: [
                for (var i = 0; i < words.length; i++) ...[
                  if (i > 0) const TextSpan(text: ' & '),
                  TextSpan(
                    text: words[i].text,
                    style: const TextStyle(fontStyle: FontStyle.italic),
                  ),
                ],
              ],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AtType.h3.copyWith(
              color: at.ink,
              fontSize: 22,
              height: 26 / 22,
            ),
          );

    final paper = AtPaper(
      width: width,
      stitched: false,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      tilt: tilt,
      tapes: [AtTapeSpec.centre(style.hue)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              height: washHeight,
              width: double.infinity,
              child: ColoredBox(
                color: tone.paper,
                child: Stack(
                  children: [
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: BabScene(love, height: width * 0.5),
                      ),
                    ),
                    Positioned(
                      top: 10,
                      right: 12,
                      child: ReviewSeal(
                        level: card.seal,
                        month: month.name,
                        year: '${card.month.year}',
                        pressIn: sealPressIn,
                        hue: style.hue,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trUpper(l10n.monthlyCardMonth(month.name)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AtType.eyebrow.copyWith(color: at.ink2),
                    ),
                    if (wordsText != null) ...[
                      const SizedBox(height: 4),
                      wordsText,
                    ],
                    if (status != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        status!,
                        style: AtType.lead.copyWith(
                          color: at.ink2,
                          fontSize: 17,
                          height: 22 / 17,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AtAvPair(
                onPaper: true,
                first:
                    leftImage ??
                    const AssetImage('assets/atcha/cast/avatar_hilo.webp'),
                second:
                    rightImage ??
                    const AssetImage('assets/atcha/cast/avatar_selo.webp'),
              ),
            ],
          ),
          if (topic != null) ...[
            const SizedBox(height: 12),
            Text(
              l10n.monthlyCardTopic(topic),
              style: AtType.small.copyWith(color: at.ink2),
            ),
          ],
          if (promises.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              height: 1.6,
              decoration: BoxDecoration(
                border: BabDashedBorder(at.ink.withValues(alpha: .14)),
              ),
            ),
            const SizedBox(height: 12),
            AtEyebrow(l10n.monthlyCardPromise, onPaper: true),
            for (final p in promises.take(3)) ...[
              const SizedBox(height: 6),
              Text(
                p.text,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: AtType.lead.copyWith(
                  fontSize: 16,
                  height: 22 / 16,
                  color: at.ink,
                ),
              ),
            ],
          ],
          if (forShare) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Atcha',
                style: AtType.cap.copyWith(
                  color: at.ink2,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ],
      ),
    );
    return Semantics(
      container: true,
      label: [
        l10n.monthlyCardMonth(month.name),
        if (words.isNotEmpty) words.map((w) => w.text).join(', '),
        ?topic == null ? null : l10n.monthlyCardTopic(topic),
      ].join('. '),
      child: ExcludeSemantics(child: RepaintBoundary(child: paper)),
    );
  }
}

/// A postcard as a small thumbnail (the board's "Önceki kartpostallar"): a
/// pale wash of the month's hue with its paper-cut object, and its name
/// under it, on a paper a little off true.
class PostcardTile extends StatelessWidget {
  const PostcardTile({
    super.key,
    required this.card,
    this.width = 150,
    this.tilt = 0,
  });

  final MonthlyCard card;
  final double width;

  /// Degrees.
  final double tilt;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final month = TrMonth.of1(card.month.month);
    final style = monthStyle(card.month.month);
    return AtPaper(
      width: width,
      stitched: false,
      tilt: tilt,
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 84,
            width: double.infinity,
            decoration: BoxDecoration(
              color: at.hue(style.hue).paper,
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: AtObject(style.object, style.hue, size: 56),
          ),
          const SizedBox(height: 8),
          Text(
            month.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AtType.lead.copyWith(
              fontSize: 15,
              height: 18 / 15,
              color: at.ink,
            ),
          ),
        ],
      ),
    );
  }
}
