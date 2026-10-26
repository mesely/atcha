import 'package:flutter/material.dart';

import '../../../../design/art/art.dart';
import '../../domain/activity_item.dart';

/// Which flag an answer on a Red/Green item raised: `'red'`, `'green'` or
/// null (not a flag pick). Items carry the options `red` and `green`; for a
/// round known to be Red/Green ([redGreen]) the first option is the red flag
/// and the second the green one, whatever their ids.
String? flagOf(ActivityItem item, AnswerValue? value, {bool redGreen = false}) {
  if (value is! ChoiceAnswer) return null;
  if (value.optionId == 'red' || value.optionId == 'green') {
    return value.optionId;
  }
  if (!redGreen) return null;
  final i = item.options.indexWhere((o) => o.id == value.optionId);
  return switch (i) {
    0 => 'red',
    1 => 'green',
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
    child: FlagArt(green: flag == 'green', height: height),
  );
}
