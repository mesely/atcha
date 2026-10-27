@Tags(['golden'])
library;

import 'dart:math' as math;

import 'package:atcha/design/design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/board_shot.dart';
import '../helpers/golden.dart';
import '../helpers/pump.dart';

/// The Atölye layer: tokens, the accent-word parser and the board's "Bugün —
/// davet" card built only from the primitives (paper, stitching, tape, the
/// peeking pair, a sticker, a button, rows) in both looks.
void main() {
  installTolerantGoldenComparator();

  group('accent words', () {
    test('<i> spans become italic spans, the rest stays', () {
      final span = atRich(
        'İyi akşamlar, <i>Defne</i>',
        const TextStyle(fontSize: 20),
      );
      final children = span.children!.cast<TextSpan>();
      expect(children.map((c) => c.text), ['İyi akşamlar, ', 'Defne']);
      expect(children.first.style, isNull);
      expect(children.last.style!.fontStyle, FontStyle.italic);
      expect(span.toPlainText(), 'İyi akşamlar, Defne');
    });

    test('several accents, an unclosed marker and plain text', () {
      expect(
        atRich('<i>a</i> ve <i>b</i>', const TextStyle()).toPlainText(),
        'a ve b',
      );
      expect(atRich('düz', const TextStyle()).toPlainText(), 'düz');
      expect(
        atRich('açık <i>kalan', const TextStyle()).toPlainText(),
        isNotNull,
      );
      expect(atPlain('Bizim <i>hangisi</i> olurdu?'), 'Bizim hangisi olurdu?');
    });

    test('the eyebrow is upper-cased the Turkish way', () {
      expect(atEyebrow('günün sorusu'), 'GÜNÜN SORUSU');
      expect(atEyebrow('iyi ışık'), 'İYİ IŞIK');
    });
  });

  group('tokens', () {
    test('the board palette', () {
      expect(AtColors.dark.paper, const Color(0xFFF6E7DA));
      expect(AtColors.dark.wine0, const Color(0xFF2A0915));
      expect(AtColors.dark.hue(AtHue.cini).ink, const Color(0xFF62BEC8));
      expect(AtColors.sunny.sun, isTrue);
      expect(AtColors.dark.sun, isFalse);
    });

    test('in daylight the deep ink reads on its felt', () {
      for (final hue in AtHue.values) {
        final tone = AtColors.sunny.hue(hue);
        final ratio = _contrast(tone.deep, tone.felt);
        expect(ratio, greaterThan(3), reason: '${hue.name}: $ratio');
      }
    });
  });

  for (final variant in AtchaThemeVariant.values) {
    testWidgets('the invite card, ${variant.name}', (tester) async {
      await pumpScreen(
        tester,
        Builder(
          builder: (context) {
            final at = context.at;
            return Material(
              type: MaterialType.transparency,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 56, 24, 0),
                child: ListView(
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AtIconButton(AtIcons.bell, onPressed: null, dot: true),
                        AtAvPair(size: 40),
                      ],
                    ),
                    const SizedBox(height: 22),
                    const AtEyebrow('24 Ekim · Cumartesi'),
                    const SizedBox(height: 6),
                    Text.rich(
                      atRich(
                        'İyi akşamlar, <i>Defne</i>',
                        AtType.h2.copyWith(color: at.ivory),
                      ),
                    ),
                    const SizedBox(height: 84),
                    AtPaper(
                      radius: 24,
                      padding: const EdgeInsets.fromLTRB(26, 28, 26, 22),
                      tapes: const [
                        AtTapeSpec(
                          AtHue.saffron,
                          left: -16,
                          top: -6,
                          tilt: -40,
                          width: 64,
                          height: 22,
                        ),
                      ],
                      under: const [AtPeek(top: -66, left: 150)],
                      over: const [
                        Positioned(
                          right: -12,
                          top: -28,
                          child: AtSticker(
                            tilt: 9,
                            child: AtObject(
                              'headphones',
                              AtHue.saffron,
                              size: 66,
                            ),
                          ),
                        ),
                      ],
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AtEyebrow('Günün sorusu', onPaper: true),
                          const SizedBox(height: 12),
                          Text.rich(
                            atRich(
                              'Bizim bir şarkımız olsa <i>hangisi</i> olurdu?',
                              AtType.h3.copyWith(
                                color: at.ink,
                                fontSize: 29,
                                height: 35 / 29,
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Row(
                            children: [
                              const AtAvPair(size: 26, onPaper: true),
                              const SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  'Cevaplarınız ikiniz de bitirince açılır',
                                  style: AtType.cap.copyWith(color: at.ink2),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          AtButton(label: 'Cevapla', onPressed: () {}),
                          const SizedBox(height: 4),
                          Center(
                            child: AtLink(
                              'Bu soruyu geç',
                              onPressed: () {},
                              onPaper: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    const AtEyebrow('Sonra, isterseniz'),
                    AtRow(
                      title: 'Mini quiz',
                      meta: '2 dk · ikinizin cevapları',
                      hue: AtHue.coral,
                      object: 'cards',
                      onPressed: () {},
                    ),
                    AtRow(
                      title: 'Bu mu, o mu?',
                      meta: '5 soru · birkaç dakika',
                      hue: AtHue.lav,
                      icon: AtIcons.puzzle,
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        variant: variant,
        forGolden: true,
      );
      await settleImages(tester);
      await tester.pump(const Duration(milliseconds: 300));
      await settleImages(tester);
      await boardShot(tester, 'atolye-invite-${variant.name}');
      expect(tester.takeException(), isNull);
      await expectScreenGolden(
        'atolye_invite_${variant.name}',
        AtchaDevice.standard,
      );
    });
  }
}

double _contrast(Color a, Color b) {
  double lum(Color c) {
    double ch(double v) => v <= 0.03928
        ? v / 12.92
        : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
    return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
  }

  final la = lum(a);
  final lb = lum(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}
