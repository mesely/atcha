import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../domain/play_catalog.dart';
import '../play_format.dart';
import 'atolye_looks.dart';

/// One quick activity as a row on the canvas (the board's `row()`): its
/// paper-cut object or icon on a felt tile, its name, a dashed rule. No
/// counts, minutes or kind of round under the name: the name says enough, and
/// the whole row is the target.
class FamilyRow extends StatelessWidget {
  const FamilyRow({
    super.key,
    required this.game,
    required this.onPressed,
    this.last = false,
  });

  final GameFamily game;
  final bool last;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final title = localized(context, game.title);
    final look = gameLook(game.id);
    return Semantics(
      button: true,
      container: true,
      label: title,
      onTap: onPressed,
      child: ExcludeSemantics(
        child: AtRow(
          title: title,
          hue: look.hue,
          object: look.object,
          icon: look.icon,
          divider: !last,
          onPressed: onPressed,
        ),
      ),
    );
  }
}
