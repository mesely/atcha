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

  test('each theme builds dark-structured (light words on a lit world)', () {
    for (final variant in AtchaThemeVariant.values) {
      final theme = buildAtchaTheme(variant);
      expect(theme.brightness, Brightness.dark);
      expect(theme.extension<AtchaColors>()!.variant, variant);
    }
    expect(
      buildAtchaTheme().extension<AtchaColors>()!.variant,
      AtchaThemeVariant.red,
    );
  });
}

void _checks(AtchaColors c) {
  const body = 4.5;
  const large = 3.0;

  final glass = over(c.glass, c.wine900);
  final paper = c.paper;

  final pairs = <(String, Color, Color, double)>[
    // Text on wine.
    ('text.primary on wine900', c.textPrimary, c.wine900, body),
    ('text.primary on wine800 (surface)', c.textPrimary, c.wine800, body),
    ('text.primary on wine700 (raised)', c.textPrimary, c.wine700, body),
    ('text.primary on glass', c.textPrimary, glass, body),
    ('text.secondary on wine900', c.textSecondary, c.wine900, body),
    ('text.secondary on wine700', c.textSecondary, c.wine700, body),
    ('text.tertiary on wine900', c.textTertiary, c.wine900, body),
    ('text.tertiary on wine800', c.textTertiary, c.wine800, body),
    ('text.tertiary on wine700', c.textTertiary, c.wine700, body),
    ('text.tertiary on glass', c.textTertiary, glass, body),
    // Accents on wine.
    ('rose on wine900', c.rose, c.wine900, body),
    ('rose on wine700', c.rose, c.wine700, body),
    ('champagne on wine900', c.champagne, c.wine900, body),
    ('sage on wine900', c.sage, c.wine900, body),
    ('terracotta (error) on wine900', c.terracotta, c.wine900, body),
    ('terracotta (error) on wine700', c.terracotta, c.wine700, body),
    // Paper.
    ('onPaper on paper', c.onPaper, paper, body),
    ('onPaper on paperShade', c.onPaper, c.paperShade, body),
    ('onPaperSecondary on paper', c.onPaperSecondary, paper, body),
    ('onPaperTertiary on paper', c.onPaperTertiary, paper, body),
    ('roseDeep (accent on paper) on paper', c.roseDeep, paper, body),
    // Buttons.
    ('primary: wine900 on ivory', c.wine900, c.paperHighlight, body),
    ('primary on paper: ivory on wine700', c.paperHighlight, c.wine700, body),
    ('premium: wine900 on champagne', c.wine900, c.champagne, body),
    // Selected states.
    ('chip selected: wine900 on ivory', c.wine900, c.paperHighlight, body),
    (
      'reaction selected: rose on rose 14 % veil',
      c.rose,
      over(c.rose.withValues(alpha: 0.14), c.wine900),
      body,
    ),
    // Icons and large text (3:1).
    ('nav inactive icon: text.tertiary on glass', c.textTertiary, glass, large),
    ('partner ring: rose on wine900', c.partner, c.wine900, large),
    ('partner ring on paper: roseDeep', c.partnerOnPaper, paper, large),
    ('switch on: rose track vs wine900', c.rose, c.wine900, large),
  ];

  // Family worlds: ink on wine and ivory titles on their tiles.
  for (final family in AtchaFamily.values) {
    final world = c.family(family);
    pairs
      ..add(('${family.name} ink on wine900', world.ink, c.wine900, body))
      ..add(('${family.name} ink on its tile', world.ink, world.deep, body))
      ..add(('ivory on ${family.name} tile', c.textPrimary, world.deep, body));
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
