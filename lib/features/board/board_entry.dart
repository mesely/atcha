import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../design/art/art.dart';
import '../../design/design.dart';
import '../settings/data/intimate_repository.dart';
import '../weekly_game/deep_game_card.dart';
import 'board_data.dart';

/// Ateş Yolu on Keşfet: only for a couple who both opened intimate content
/// (and, with its own test line, for an account the server lists as tester).
class BoardEntry extends ConsumerWidget {
  const BoardEntry({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final mutual = ref.watch(intimateStateProvider).value?.mutual ?? false;
    final tester = ref.watch(boardTesterProvider).value ?? false;
    if (!mutual && !tester) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (mutual)
          DeepGameCard(
            key: const ValueKey('board-entry'),
            title: l10n.boardTitle,
            line: l10n.boardEntryLine,
            hue: AtHue.nar,
            scene: AtchaLove.embrace,
            lineKey: const ValueKey('board-entry-line'),
            onPressed: () => context.push(Routes.board),
          ),
        if (tester)
          Padding(
            padding: EdgeInsets.only(top: mutual ? 6 : 0),
            child: Center(
              child: AtLink(
                l10n.boardTestEntry,
                key: const ValueKey('board-test-entry'),
                onPressed: () => context.push(Routes.boardTest),
              ),
            ),
          ),
      ],
    );
  }
}
