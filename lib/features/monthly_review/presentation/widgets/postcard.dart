import 'package:flutter/material.dart';

import '../../../../core/text/tr_case.dart';
import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../domain/month_scene.dart';
import '../../domain/review_items.dart';
import '../../domain/review_models.dart';
import '../../domain/tr_month.dart';
import 'review_seal.dart';

/// Each month's postcard sits on a pale ground of its own hue, so a deck of
/// them has variety without ever looking graded.
AtchaHue monthHue(int month) => const [
  AtchaHue.deep, // Ocak
  AtchaHue.talk, // Şubat
  AtchaHue.journey, // Mart
  AtchaHue.play, // Nisan
  AtchaHue.daily, // Mayıs
  AtchaHue.play, // Haziran
  AtchaHue.shared, // Temmuz
  AtchaHue.daily, // Ağustos
  AtchaHue.memories, // Eylül
  AtchaHue.shared, // Ekim
  AtchaHue.deep, // Kasım
  AtchaHue.talk, // Aralık
][(month - 1) % 12];

/// The Kartpostal: a postcard from the two of you to the two of you. A scene
/// of the pair for the month, the two words, the topic you talked about, the
/// small promises, and the seal. Made only of your own words; no score, no
/// count, no streak.
///
/// The scene has its own ground so no text is ever set over the pair; the
/// seal sits in the corner of that ground, clear of the figure.
class Postcard extends StatelessWidget {
  const Postcard({
    super.key,
    required this.card,
    this.width = 330,
    this.tilt = 0,
    this.sealPressIn = false,
    this.forShare = false,
    this.compact = false,
  });

  final MonthlyCard card;
  final double width;

  /// Radians; a hand-placed card sits a little off true.
  final double tilt;

  /// The seal lands on the card (once).
  final bool sealPressIn;

  /// Drawn for sharing as a picture: carries the Atcha mark.
  final bool forShare;

  /// A thumbnail: scene, month and words only.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final month = TrMonth.of1(card.month.month);
    final tone = colors.hue(monthHue(card.month.month));
    final love = sceneFor(card.scene, card.month);
    final sceneHeight = width * (compact ? 0.5 : 0.52);
    final words = card.words;
    final topic = card.topic == null || card.topic == 'none'
        ? null
        : reviewItemOf(card.topic!)?.topic;
    final promises = compact ? const <CardPromise>[] : card.promises;
    final ink = colors.onPaper;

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
            style: type.sectionTitle.copyWith(
              color: ink,
              fontSize: compact ? 18 : 22,
              height: compact ? 1.2 : 1.25,
            ),
          );

    final face = Container(
      width: width,
      padding: EdgeInsets.all(compact ? 10 : 14),
      decoration: BoxDecoration(
        color: colors.paper,
        borderRadius: BorderRadius.circular(compact ? 14 : 18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 14,
            offset: Offset(0, 8),
            spreadRadius: -8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(compact ? 10 : 14),
            child: SizedBox(
              height: sceneHeight,
              width: double.infinity,
              child: ColoredBox(
                color: tone.paper,
                child: Stack(
                  children: [
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: EdgeInsets.only(top: compact ? 8 : 14),
                        child: LoveFigure(
                          love,
                          height: sceneHeight * (love.rests ? 0.78 : 0.9),
                          settle: false,
                        ),
                      ),
                    ),
                    Positioned(
                      top: compact ? 6 : 10,
                      right: compact ? 6 : 10,
                      child: ReviewSeal(
                        level: card.seal,
                        month: month.name,
                        year: '${card.month.year}',
                        size: compact ? 44 : 58,
                        pressIn: sealPressIn,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: compact ? 8 : 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localUpper(context, l10n.monthlyCardMonth(month.name)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type.overline.copyWith(
                        color: colors.onPaperSecondary,
                      ),
                    ),
                    if (wordsText != null) ...[
                      const SizedBox(height: AtchaSpace.xs),
                      wordsText,
                    ],
                  ],
                ),
              ),
              if (!compact) ...[
                const SizedBox(width: AtchaSpace.sm),
                const _PairMark(),
              ],
            ],
          ),
          if (topic != null && !compact) ...[
            const SizedBox(height: AtchaSpace.md),
            Text(
              l10n.monthlyCardTopic(topic),
              style: type.footnote.copyWith(color: colors.onPaperSecondary),
            ),
          ],
          if (promises.isNotEmpty) ...[
            const SizedBox(height: AtchaSpace.md),
            _DashedRule(color: ink.withValues(alpha: 0.18)),
            const SizedBox(height: AtchaSpace.md),
            Text(
              localUpper(context, l10n.monthlyCardPromise),
              style: type.overline.copyWith(color: colors.onPaperSecondary),
            ),
            for (final p in promises.take(3)) ...[
              const SizedBox(height: AtchaSpace.xs),
              Text(
                p.text,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: type.callout.copyWith(color: ink),
              ),
            ],
          ],
          if (forShare) ...[
            const SizedBox(height: AtchaSpace.md),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Atcha',
                style: type.caption.copyWith(
                  color: colors.onPaperSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ],
      ),
    );
    final rendered = tilt == 0
        ? face
        : Transform.rotate(angle: tilt, child: face);
    return Semantics(
      container: true,
      label: [
        l10n.monthlyCardMonth(month.name),
        if (words.isNotEmpty) words.map((w) => w.text).join(', '),
        ?topic == null ? null : l10n.monthlyCardTopic(topic),
      ].join('. '),
      child: ExcludeSemantics(child: RepaintBoundary(child: rendered)),
    );
  }
}

/// The pair's two faces, small, in the corner of the card.
class _PairMark extends StatelessWidget {
  const _PairMark();

  @override
  Widget build(BuildContext context) => const SizedBox(
    width: 52,
    height: 30,
    child: Stack(
      children: [
        Positioned(left: 0, child: PairChip(AtchaCharacter.hilo, size: 30)),
        Positioned(left: 22, child: PairChip(AtchaCharacter.selo, size: 30)),
      ],
    ),
  );
}

class _DashedRule extends StatelessWidget {
  const _DashedRule({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 1,
    width: double.infinity,
    child: CustomPaint(painter: _DashPainter(color)),
  );
}

class _DashPainter extends CustomPainter {
  _DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.2;
    for (var x = 0.0; x < size.width; x += 8) {
      canvas.drawLine(Offset(x, 0), Offset(x + 4, 0), p);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}
