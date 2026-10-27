import 'package:flutter/widgets.dart';

import 'at_tokens.dart';

/// The board's paper-cut objects (`assets/atcha/objects/<name>_<hue>.webp`):
/// flat layered shapes in one hue with a hard paper shadow. They replace the
/// Fluent emoji of 1.0.9.
abstract final class AtObjects {
  static const List<String> names = [
    'mug',
    'key',
    'camera',
    'headphones',
    'letter',
    'piggy',
    'tree',
    'mend',
    'balloons',
    'bell',
    'ring',
    'cards',
    'flags',
    'sprout',
    'sunset',
    'clapper',
    'cake',
    'moon',
    'star',
  ];
}

/// A paper-cut object in [hue]. [size] is the object's own square; its shadow
/// falls outside it (the widget does not clip).
class AtObject extends StatelessWidget {
  const AtObject(
    this.name,
    this.hue, {
    super.key,
    this.size = 64,
    this.semanticLabel,
  });

  final String name;
  final AtHue hue;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    // The art is 80 x 84 board units around a 64-unit object that starts 8
    // units in from the left and top.
    final k = size / 64;
    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null,
      excludeSemantics: semanticLabel == null,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: -8 * k,
              top: -8 * k,
              width: 80 * k,
              height: 84 * k,
              child: Image.asset(
                'assets/atcha/objects/${name}_${hue.name}.webp',
                gaplessPlayback: true,
                excludeFromSemantics: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
