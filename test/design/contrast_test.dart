import 'dart:math' as math;

import 'package:atcha/design/design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// WCAG 2.x contrast ratio.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// [fg] composited over [bg] (for translucent tokens).
Color over(Color fg, Color bg) => Color.alphaBlend(fg, bg);

/// The contrast table in docs/design-system.md, enforced: body text ≥ 4.5:1,
/// large text and icons ≥ 3:1.
void main() {
  for (final variant in AtchaThemeVariant.values) {
    group(
      '${variant.name} theme',
      () => _checks(AtchaColors.forVariant(variant)),
    );
  }

  // Paper never glares: tinted toward the theme, CIE L* between 90 and 94.
  test('paper surfaces stay soft (L* 90–94) in both themes', () {
    double lStar(Color c) {
      final y = c.computeLuminance();
      final f = y > 0.008856
          ? math.pow(y, 1 / 3).toDouble()
          : 7.787 * y + 16 / 116;
      return 116 * f - 16;
    }

    for (final variant in AtchaThemeVariant.values) {
      final c = AtchaColors.forVariant(variant);
      expect(
        lStar(c.paper),
        inInclusiveRange(90, 94),
        reason: '${variant.name} paper',
      );
      expect(
        lStar(c.paperHighlight),
        lessThanOrEqualTo(96),
        reason: '${variant.name} highlight',
      );
    }
  });

  test('red is a deep world (dark chrome), yellow a light one', () {
    expect(buildAtchaTheme().brightness, Brightness.dark);
    expect(
      buildAtchaTheme(AtchaThemeVariant.yellow).brightness,
      Brightness.light,
    );
    for (final variant in AtchaThemeVariant.values) {
      expect(
        buildAtchaTheme(variant).extension<AtchaColors>()!.variant,
        variant,
      );
    }
  });
}

void _checks(AtchaColors c) {
  const body = 4.5;
  const large = 3.0;

  final world = c.backgroundPrimary;
  final glass = over(c.glass, world);
  final paper = c.paper;
  final t = c.tones;

  final pairs = <(String, Color, Color, double)>[
    // Words on the world (its lit top and settled bottom too).
    ('text.primary on world', c.textPrimary, world, body),
    ('text.primary on world top', c.textPrimary, t.worldTop, body),
    ('text.primary on world bottom', c.textPrimary, t.worldBottom, body),
    ('text.primary on surface', c.textPrimary, c.surfacePrimary, body),
    ('text.primary on raised', c.textPrimary, c.surfaceElevated, body),
    ('text.primary on glass', c.textPrimary, glass, body),
    ('text.secondary on world', c.textSecondary, world, body),
    ('text.secondary on raised', c.textSecondary, c.surfaceElevated, body),
    ('text.tertiary on world', c.textTertiary, world, body),
    ('text.tertiary on world bottom', c.textTertiary, t.worldBottom, body),
    ('text.tertiary on surface', c.textTertiary, c.surfacePrimary, body),
    ('text.tertiary on raised', c.textTertiary, c.surfaceElevated, body),
    ('text.tertiary on glass', c.textTertiary, glass, body),
    // Accents on the world.
    ('rose on world', c.rose, world, body),
    ('rose on raised', c.rose, c.surfaceElevated, body),
    ('champagne on world', c.champagne, world, body),
    ('sage on world', c.sage, world, body),
    ('terracotta (error) on world', c.terracotta, world, body),
    ('terracotta (error) on raised', c.terracotta, c.surfaceElevated, body),
    // Paper.
    ('onPaper on paper', c.onPaper, paper, body),
    (
      'selected answer words on paper',
      c.onPaperSelection,
      c.paperSelection,
      body,
    ),
    (
      'selected answer supporting text',
      c.paperSelectionSecondary,
      c.paperSelection,
      body,
    ),
    (
      'waiting medallion words',
      c.onStageAction,
      c.stageActionGradient.colors.first,
      body,
    ),
    (
      'waiting medallion words at bottom',
      c.onStageAction,
      c.stageActionGradient.colors.last,
      body,
    ),
    ('onPaper on paperShade', c.onPaper, c.paperShade, body),
    ('onPaperSecondary on paper', c.onPaperSecondary, paper, body),
    ('onPaperTertiary on paper', c.onPaperTertiary, paper, body),
    ('roseDeep (accent on paper) on paper', c.roseDeep, paper, body),
    ('Today question words', c.onPaper, c.todayQuestion, body),
    ('Today question action', c.todayQuestionAccent, c.todayQuestion, body),
    ('Today quiz title', c.textPrimary, c.todayQuiz, body),
    ('Today quiz meta', c.textSecondary, c.todayQuiz, body),
    ('Today game title', c.textPrimary, c.todayGame, body),
    ('Today game meta', c.textSecondary, c.todayGame, body),
    // Buttons: the main action (both ends of its gradient), ink on paper,
    // premium.
    ('action words on action top', c.onAction, t.actionTop, body),
    ('action words on action bottom', c.onAction, t.actionBottom, body),
    ('ivory on ink top', c.paperHighlight, t.inkTop, body),
    ('ivory on ink bottom', c.paperHighlight, t.inkBottom, body),
    ('premium words on premium gold', c.onChampagne, c.champagneFill, body),
    // Selected states.
    ('selected words on selected fill', c.onSelected, c.selectedFill, body),
    ('your initial on your circle', c.onYou, c.you, body),
    ('words on a rose fill', c.onRose, c.rose, body),
    ('onPaper on a warm card', c.onPaper, c.roseFill, body),
    (
      'reaction selected: rose on rose veil',
      c.rose,
      over(c.rose.withValues(alpha: 0.14), world),
      body,
    ),
    // Over photos (scrim at 55 %).
    ('words over a photo scrim', c.onPhoto, c.photoScrim(0.55), body),
    // Icons and large text (3:1).
    ('nav inactive icon: text.tertiary on glass', c.textTertiary, glass, large),
    ('partner ring on world', c.partner, world, large),
    ('partner ring on paper', c.partnerOnPaper, paper, large),
    (
      'your circle outline or fill on world',
      c.isLight ? c.textTertiary : c.you,
      world,
      large,
    ),
    ('switch on: rose track vs world', c.rose, world, large),
  ];

  // Family worlds: ink on the world and on its tile, words on the tile,
  // and words on the ink used as a fill.
  for (final family in AtchaFamily.values) {
    final w = c.family(family);
    pairs
      ..add(('${family.name} ink on world', w.ink, world, body))
      ..add(('${family.name} ink on its tile', w.ink, w.deep, body))
      ..add(('words on ${family.name} tile', c.textPrimary, w.deep, body))
      ..add(('words on ${family.name} ink', c.onFamilyInk, w.ink, body));
  }

  for (final (name, fg, bg, min) in pairs) {
    test('$name ≥ $min:1', () {
      expect(
        contrast(fg, bg),
        greaterThanOrEqualTo(min),
        reason: '$name is ${contrast(fg, bg).toStringAsFixed(2)}:1',
      );
    });
  }
}
