import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Bitmap textures painted by the design system (decoded once, shared).
///
/// The grain is painted synchronously by `AtchaBackdrop` from a decoded
/// [ui.Image]; until the image is ready the backdrop paints without it and
/// repaints when [grain] changes. Tests preload it (`loadAtchaFonts` in
/// `test/helpers/fonts.dart`) so goldens include it.
abstract final class AtchaTextures {
  static const String grainAsset = 'assets/textures/grain.png';

  /// Logical size of one grain tile (the PNG is 256 px: two texels per
  /// logical pixel, about 1.5 device pixels per texel on a 3× phone).
  static const double grainTile = 128;

  static final ValueNotifier<ui.Image?> grain = ValueNotifier(null);

  static Future<void>? _loading;

  /// Starts decoding the textures (idempotent). The backdrop calls this on
  /// first build; call it earlier (app start, test setup) to avoid the
  /// first frame painting without grain.
  static Future<void> ensureLoaded([AssetBundle? bundle]) =>
      _loading ??= _load(bundle ?? rootBundle);

  static Future<void> _load(AssetBundle bundle) async {
    try {
      final data = await bundle.load(grainAsset);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      grain.value = frame.image;
    } on Object {
      // A missing texture only loses the grain; never break a screen.
      grain.value = null;
    }
  }
}
