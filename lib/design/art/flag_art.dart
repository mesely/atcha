import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../atolye/at_flag.dart';

/// One flag of the Red/Green game: a solid, planted flag (the red one or the
/// green one). The round picks with it and the results show the pick as it,
/// instead of the words "Kırmızı bayrak" / "Yeşil bayrak".
class FlagArt extends StatelessWidget {
  const FlagArt({
    super.key,
    required this.green,
    required this.height,
    this.grey = false,
    this.tilt = 0,
  });

  final bool green;
  final bool grey;
  final double height;
  final double tilt;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: tilt * math.pi / 180,
    child: AtFlag(green: green, grey: grey, height: height),
  );
}
