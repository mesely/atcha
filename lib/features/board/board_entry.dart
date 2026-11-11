import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../design/art/art.dart';
import '../../design/design.dart';
import '../session/presentation/session_controller.dart';
import '../settings/data/intimate_repository.dart';
import '../weekly_game/deep_game_card.dart';

/// Atchapoly on Keşfet, always findable: when both partners opened the
/// intimate pack the card opens the game; otherwise it says what is missing
/// (on whose side) and leads to the setting.
class BoardEntry extends ConsumerWidget {
  const BoardEntry({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final st = ref.watch(intimateStateProvider).value;
    if (st == null) return const SizedBox.shrink();
    final partner = ref.watch(sessionProvider).value?.partner?.firstName;
    final name = partner == null || partner.isEmpty
        ? l10n.partnerFallbackName
        : partner;
    if (st.mutual) {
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
    return DeepGameCard(
      key: const ValueKey('board-entry-locked'),
      title: l10n.boardTitle,
      line: st.mine
          ? l10n.boardLockedLinePartner(name)
          : l10n.boardLockedLineMine,
      hue: AtHue.nar,
      scene: AtchaLove.embrace,
      lineKey: const ValueKey('board-entry-line'),
      onPressed: () async {
        final go = await showAtchaConfirm(
          context,
          title: l10n.boardLockedTitle,
          message: st.mine
              ? l10n.boardLockedBodyPartner(name)
              : l10n.boardLockedBodyMine,
          confirmLabel: l10n.boardLockedSettings,
        );
        if (go && context.mounted) unawaited(context.push(Routes.settings));
      },
    );
  }
}
