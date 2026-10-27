import 'package:flutter/material.dart';

import '../../../../design/design.dart';

/// A settings row that is a switch: the board's row (a round icon tile in
/// the section's hue, a title, an optional quiet line) with an [AtSwitch] in
/// place of the chevron. The whole row toggles, and says so to a screen
/// reader (`toggled`).
class ToggleRow extends StatelessWidget {
  const ToggleRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.icon,
    this.hue = AtHue.saffron,
    this.sub,
    this.divider = true,
  });

  final String title;
  final bool value;

  /// Null disables the row.
  final ValueChanged<bool>? onChanged;

  /// An [AtIcons] name for the tile.
  final String? icon;
  final AtHue hue;

  /// A quiet explanation under the title.
  final String? sub;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    return AtchaPressable(
      onPressed: change == null ? null : () => change(!value),
      toggled: value,
      selectionHaptic: true,
      semanticLabel: sub == null ? title : '$title. $sub',
      excludeChildSemantics: true,
      scaleOnPress: false,
      builder: (context, state) => AtRow(
        title: title,
        sub: sub,
        hue: hue,
        icon: icon,
        divider: divider,
        settings: true,
        trailing: ExcludeSemantics(
          child: IgnorePointer(
            child: Opacity(
              opacity: change == null ? .5 : 1,
              child: AtSwitch(value: value, hue: hue, onChanged: (_) {}),
            ),
          ),
        ),
      ),
    );
  }
}
