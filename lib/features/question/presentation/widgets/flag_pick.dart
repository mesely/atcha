import 'package:flutter/material.dart';

import '../../../../design/art/art.dart';
import '../../domain/activity_item.dart';

/// Which flag an answer on a flag item raised: `'red'`, `'grey'`, `'green'`
/// or null (not a flag pick). Items carry the options `red`, `grey` (1.2
/// Hangi Bayrak?) and `green`; for a round known to be a flag round
/// ([redGreen]) the options are read in order: red, (grey,) green.
String? flagOf(ActivityItem item, AnswerValue? value, {bool redGreen = false}) {
  if (value is! ChoiceAnswer) return null;
  if (const {'red', 'grey', 'green'}.contains(value.optionId)) {
    return value.optionId;
  }
  if (!redGreen) return null;
  final i = item.options.indexWhere((o) => o.id == value.optionId);
  final three = item.options.length == 3;
  return switch (i) {
    0 => 'red',
    1 => three ? 'grey' : 'green',
    2 when three => 'green',
    _ => null,
  };
}

/// A raised flag, drawn with the Red/Green art, read aloud as the option's
/// words ([label]): results show the flag instead of "Kırmızı bayrak".
class FlagPick extends StatelessWidget {
  const FlagPick({
    super.key,
    required this.flag,
    required this.label,
    this.height = 64,
  });

  final String flag;
  final String label;
  final double height;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    excludeSemantics: true,
    child: FlagArt(
      green: flag == 'green',
      grey: flag == 'grey',
      height: height,
    ),
  );
}
