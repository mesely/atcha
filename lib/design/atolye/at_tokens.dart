import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import '../theme.dart';

/// The eight hues of the Atölye board. Each section of the app wears one:
/// Bugün saffron, Keşfet çini, Konuş rose, Geçmiş kraft, Biz nar; coral,
/// lav and sage colour tiles, tape and chips inside them.
enum AtHue { saffron, coral, lav, kraft, sage, rose, cini, nar }

/// One hue in its three roles.
@immutable
class AtHueTone {
  const AtHueTone({
    required this.ink,
    required this.paper,
    required this.felt,
    Color? deep,
  }) : deep = deep ?? ink;

  /// The hue as a line or fill on the canvas (icons, tape, an "on" chip).
  final Color ink;

  /// A light tint, for a tile or a wash laid on paper.
  final Color paper;

  /// The deep tint behind an icon tile on the canvas.
  final Color felt;

  /// The hue as *text or a thin line* on its own felt or on the canvas: the
  /// ink in the wine look, a darkened ink in daylight (the board's bright
  /// inks are decoration there; reading needs more).
  final Color deep;
}

/// The board's colour tokens (`docs/release-1.1/design-v2/src/atolye.css`),
/// in the wine ("red") look and the daylight ("sun") look.
@immutable
class AtColors {
  const AtColors._({
    required this.sun,
    required this.wine0,
    required this.wine1,
    required this.wine2,
    required this.felt,
    required this.felt2,
    required this.ivory,
    required this.ivory2,
    required this.ivory3,
    required this.rule,
    required this.paper,
    required this.paper2,
    required this.ink,
    required this.ink2,
    required this.ink3,
    required this._hues,
  });

  final bool sun;

  /// The canvas, light to deep: [wine2] at the top of a page, [wine0] at the
  /// bottom; [wine1] is the nav shelf.
  final Color wine0;
  final Color wine1;
  final Color wine2;

  /// The felt a card or tile rests on, and a lighter felt.
  final Color felt;
  final Color felt2;

  /// Text on the canvas: full, 72 %, 50 %.
  final Color ivory;
  final Color ivory2;
  final Color ivory3;

  /// A dashed rule on the canvas.
  final Color rule;

  /// The paper card and its darker fold; ink on paper in three strengths.
  final Color paper;
  final Color paper2;
  final Color ink;
  final Color ink2;
  final Color ink3;

  final Map<AtHue, AtHueTone> _hues;

  AtHueTone hue(AtHue h) => _hues[h]!;

  /// The hue for text or a thin line on the canvas (see [AtHueTone.deep]).
  Color line(AtHue h) => hue(h).deep;

  static const AtColors dark = AtColors._(
    sun: false,
    wine0: Color(0xFF2A0915),
    wine1: Color(0xFF3B0F24),
    wine2: Color(0xFF4A1530),
    felt: Color(0xFF5B1D3A),
    felt2: Color(0xFF6D2A48),
    ivory: Color(0xFFFFEFE4),
    ivory2: Color(0xB8FFEFE4),
    ivory3: Color(0x80FFEFE4),
    rule: Color(0x24FFEFE4),
    paper: Color(0xFFF6E7DA),
    paper2: Color(0xFFEEDCCB),
    ink: Color(0xFF3A0F22),
    ink2: Color(0xFF7A5560),
    ink3: Color(0xFFA68790),
    hues: {
      AtHue.saffron: AtHueTone(
        ink: Color(0xFFF4B94B),
        paper: Color(0xFFF8E8C6),
        felt: Color(0xFF6A4A2E),
      ),
      AtHue.coral: AtHueTone(
        ink: Color(0xFFFF8F73),
        paper: Color(0xFFFBDCD0),
        felt: Color(0xFF6A3535),
      ),
      AtHue.lav: AtHueTone(
        ink: Color(0xFFBBA6E8),
        paper: Color(0xFFE8E0F7),
        felt: Color(0xFF4D3466),
      ),
      AtHue.kraft: AtHueTone(
        ink: Color(0xFFDDB88C),
        paper: Color(0xFFF2E5D2),
        felt: Color(0xFF5E4536),
      ),
      AtHue.sage: AtHueTone(
        ink: Color(0xFFA0CDA6),
        paper: Color(0xFFDFEEDD),
        felt: Color(0xFF34503F),
      ),
      AtHue.rose: AtHueTone(
        ink: Color(0xFFF4A3BF),
        paper: Color(0xFFFADCE7),
        felt: Color(0xFF6E2D48),
      ),
      AtHue.cini: AtHueTone(
        ink: Color(0xFF62BEC8),
        paper: Color(0xFFD6EEF0),
        felt: Color(0xFF25505A),
      ),
      AtHue.nar: AtHueTone(
        ink: Color(0xFFF27A91),
        paper: Color(0xFFF8D5DB),
        felt: Color(0xFF6E2639),
      ),
    },
  );

  /// The daylight look: the same system on a yellow ground. Inks are the
  /// board's (tape, blobs, icons); [AtHueTone.deep] is the darkened ink for
  /// reading; felts are the board's `-f` tints.
  static final AtColors sunny = AtColors._(
    sun: true,
    wine0: const Color(0xFFFBE4A8),
    wine1: const Color(0xFFFFF3D4),
    wine2: const Color(0xFFFFEBB8),
    felt: const Color(0xFFF3D8B4),
    felt2: const Color(0xFFEBC99B),
    ivory: const Color(0xFF3A0F22),
    ivory2: const Color(0xBD3A0F22),
    ivory3: const Color(0x853A0F22),
    rule: const Color(0x243A0F22),
    paper: const Color(0xFFFFFBF1),
    paper2: const Color(0xFFF8EDD8),
    ink: const Color(0xFF3A0F22),
    ink2: const Color(0xFF7A5560),
    ink3: const Color(0xFFA68790),
    hues: {
      for (final e in dark._hues.entries)
        e.key: AtHueTone(
          ink: e.value.ink,
          deep: _deepen(e.value.ink),
          paper: e.value.paper,
          felt: _sunFelt[e.key]!,
        ),
    },
  );

  static const Map<AtHue, Color> _sunFelt = {
    AtHue.saffron: Color(0xFFF5D9A0),
    AtHue.coral: Color(0xFFF8CDBE),
    AtHue.lav: Color(0xFFD8CDF0),
    AtHue.kraft: Color(0xFFE8D2B3),
    AtHue.sage: Color(0xFFCDE4CF),
    AtHue.rose: Color(0xFFF6CBDA),
    AtHue.cini: Color(0xFFBFE3E6),
    AtHue.nar: Color(0xFFF6C5CD),
  };

  static Color _deepen(Color c) {
    final hsl = HSLColor.fromColor(c);
    return hsl
        .withLightness(lerpDouble(hsl.lightness, 0.27, 0.85)!)
        .withSaturation((hsl.saturation * 0.95).clamp(0, 1))
        .toColor();
  }

  /// The tokens of the current theme.
  static AtColors of(BuildContext context) =>
      context.colors.isLight ? sunny : dark;

  /// The canvas gradient of a page (top to bottom), for painting outside the
  /// shared backdrop.
  List<Color> get canvas => [wine2, wine0];
}

/// `context.at`: the Atölye tokens of the current theme.
extension AtContext on BuildContext {
  AtColors get at => AtColors.of(this);
}
