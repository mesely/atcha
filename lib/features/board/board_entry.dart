import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../design/art/art.dart';
import '../../design/design.dart';
import '../weekly_game/deep_game_card.dart';

/// Atchapoly on Keşfet: one tap into the game, for every couple. The game is
/// played on the phone that opens it, or on both phones when the partner
/// joins.
class BoardEntry extends StatelessWidget {
  const BoardEntry({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DeepGameCard(
      key: const ValueKey('board-entry'),
      title: l10n.boardTitle,
      line: l10n.boardEntryLine,
      hue: AtHue.nar,
      scene: AtchaLove.embrace,
      lineKey: const ValueKey('board-entry-line'),
      onPressed: () => unawaited(context.push(Routes.board)),
    );
  }
}
