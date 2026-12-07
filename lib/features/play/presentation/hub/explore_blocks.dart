import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../../premium/presentation/widgets/atcha_plus_pill.dart';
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
    this.locked = false,
    this.last = false,
  });

  final GameFamily game;
  final bool locked;
  final bool last;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = localized(context, game.title);
    final look = gameLook(game.id);
    return Semantics(
      button: true,
      container: true,
      label: [title, if (locked) l10n.playLockedPremium].join('. '),
      onTap: onPressed,
      child: ExcludeSemantics(
        child: AtRow(
          title: title,
          hue: look.hue,
          object: look.object,
          icon: look.icon,
          trailing: locked ? const PlusTrailing() : null,
          divider: !last,
          onPressed: onPressed,
        ),
      ),
    );
  }
}

/// The Atcha+ pill at a row's end, inset as far as a row's chevron draws
/// (its stroke ends 6 pt inside its box), so a column of rows keeps one right
/// edge.
class PlusTrailing extends StatelessWidget {
  const PlusTrailing({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(right: 6),
    child: AtchaPlusPill(dense: true),
  );
}
