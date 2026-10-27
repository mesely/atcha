import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../../premium/presentation/widgets/atcha_plus_pill.dart';
import '../../domain/explore_time.dart';
import '../../domain/play_catalog.dart';
import '../play_format.dart';
import 'atolye_looks.dart';

/// "Eşleşme · 5 soru · 3 dk": what kind of round it is, how many questions,
/// how long (the board's second line of a game row).
String gameMetaLine(BuildContext context, GameFamily game) {
  final l10n = context.l10n;
  return [
    playModeLabel(l10n, game.mode),
    l10n.playRoundSize(game.roundSize),
    l10n.guideMinutes(roundMinutes(game.mode, game.roundSize)),
  ].join(' · ');
}

/// The minutes a family's round takes (for the time chips).
int gameFamilyMinutes(GameFamily game) =>
    roundMinutes(game.mode, game.roundSize);

/// One quick activity as a row on the canvas (the board's `row()`): its
/// paper-cut object or icon on a felt tile, its name, a line, a dashed rule.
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
    final meta = gameMetaLine(context, game);
    final look = gameLook(game.id);
    return Semantics(
      button: true,
      container: true,
      label: [title, meta, if (locked) l10n.playLockedPremium].join('. '),
      onTap: onPressed,
      child: ExcludeSemantics(
        child: AtRow(
          title: title,
          meta: meta,
          hue: look.hue,
          object: look.object,
          icon: look.icon,
          trailing: locked ? const AtchaPlusPill(dense: true) : null,
          divider: !last,
          onPressed: onPressed,
        ),
      ),
    );
  }
}
