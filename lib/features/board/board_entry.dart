import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../design/design.dart';

/// Atchapoly in Biz: a quiet row among Biz's other ways on (the game's cards
/// on its tile), one tap into the game, for every couple. The game is played
/// on the phone that opens it, or on both phones when the partner joins.
class BoardEntry extends StatelessWidget {
  const BoardEntry({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AtRow(
      key: const ValueKey('board-entry'),
      title: l10n.boardTitle,
      meta: l10n.boardEntryLine,
      hue: AtHue.coral,
      object: 'cards',
      onPressed: () => unawaited(context.push(Routes.board)),
    );
  }
}
