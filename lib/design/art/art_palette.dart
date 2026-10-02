import 'package:flutter/painting.dart';

/// The wine palette as the art layer uses it.
///
/// The art widgets take colors as plain parameters that default to these
/// values, so they can later be rewired to the design-system tokens without
/// touching the call sites. The SVG scenes in `assets/art/scenes/` bake in
/// the same hexes (see `assets/art/src/motif.py`).
abstract final class ArtPalette {
  static const wine950 = Color(0xFF170609);
  static const wine900 = Color(0xFF22090F);
  static const wine850 = Color(0xFF2B0D15);
  static const wine800 = Color(0xFF361220);
  static const wine700 = Color(0xFF4A1A2B);
  static const wine600 = Color(0xFF64253A);
  static const wine500 = Color(0xFF84324C);
  static const rose300 = Color(0xFFE7A9B0);
  static const rose200 = Color(0xFFF2C9CB);
  static const blush100 = Color(0xFFF8E3E0);
  static const ivory50 = Color(0xFFFBF5EE);
  static const ivory100 = Color(0xFFF4EADF);
  static const ivory200 = Color(0xFFE9DACA);
  static const champagne = Color(0xFFE9C38F);
  static const sage = Color(0xFF9DBF9E);
  static const terracotta = Color(0xFFE08A6D);

  /// Paper highlight used at the lit edge of ivory shapes.
  static const paperHighlight = Color(0xFFFFFDF9);
}
