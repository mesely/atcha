import 'package:flutter/widgets.dart';

/// A fine film grain for large wine areas (the design direction asks for
/// 2–4%). Light and dark specks in equal measure, so it adds texture without
/// shifting the color. Place it over a background, for example
/// `Positioned.fill(child: AtchaGrain())` in a `Stack`.
class AtchaGrain extends StatelessWidget {
  const AtchaGrain({super.key, this.opacity = 0.15});

  /// 0.15 gives about 3% visible grain.
  final double opacity;

  static const assetPath = 'assets/art/textures/grain.png';

  @override
  Widget build(BuildContext context) {
    // One texel per physical pixel keeps the grain fine on every screen.
    final scale = MediaQuery.maybeDevicePixelRatioOf(context) ?? 2;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: const AssetImage(assetPath),
              repeat: ImageRepeat.repeat,
              alignment: Alignment.topLeft,
              opacity: opacity,
              scale: scale,
              filterQuality: FilterQuality.none,
            ),
          ),
        ),
      ),
    );
  }
}
