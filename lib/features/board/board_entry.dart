import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../design/design.dart';
import 'board_data.dart';
import 'board_screen.dart';

/// Atchapoly in Biz: a quiet row among Biz's other ways on (the game's cards
/// on its tile), one tap into the game. Biz shows it only when the server lets
/// this couple play ([boardAllowedProvider]). The game is played on the phone
/// that opens it, or on both phones when the partner joins.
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

/// The route's own door: a link straight to the board opens it only for the
/// couple the server lets in; anyone else lands on Biz.
class BoardDoor extends ConsumerWidget {
  const BoardDoor({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allowed = ref.watch(boardAllowedProvider);
    if (allowed.value ?? false) return const BoardScreen();
    if (!allowed.isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(Routes.us);
      });
    }
    return const Scaffold(body: Center(child: AtchaSpinner()));
  }
}
