import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../design/design.dart';
import '../features/inbox/presentation/inbox_providers.dart';
import '../features/session/presentation/avatar_providers.dart';
import '../features/session/presentation/session_controller.dart';
import 'router.dart';

/// The top row of Bugün (the board's `topbar`): the bell with its unread dot
/// on the left, the pair's round photos on the right (they open Biz). Every
/// tab draws its own top row now; this is Bugün's.
class TodayTopRow extends ConsumerWidget {
  const TodayTopRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final session = ref.watch(sessionProvider).value;
    final unread = ref.watch(inboxUnreadProvider).value ?? 0;
    final partner = session?.partner?.firstName;
    final hasPartner = partner != null && partner.isNotEmpty;
    final mine = ref.watch(myAvatarImageProvider);
    final theirs = hasPartner ? ref.watch(partnerAvatarImageProvider) : null;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AtIconButton(
          AtIcons.bell,
          key: const ValueKey('top-actions-bell'),
          dot: unread > 0,
          semanticLabel: unread > 0
              ? l10n.inboxBellUnread(unread)
              : l10n.inboxBell,
          onPressed: () => unawaited(context.push(Routes.inbox)),
        ),
        Semantics(
          button: true,
          label: l10n.navUs,
          excludeSemantics: true,
          onTap: () => context.go(Routes.us),
          child: GestureDetector(
            key: const ValueKey('top-actions-avatars'),
            behavior: HitTestBehavior.opaque,
            onTap: () => context.go(Routes.us),
            child: SizedBox(
              height: 48,
              child: Center(
                child: AtAvPair(
                  size: 40,
                  first:
                      mine ??
                      const AssetImage('assets/atcha/cast/avatar_hilo.webp'),
                  second:
                      theirs ??
                      const AssetImage('assets/atcha/cast/avatar_selo.webp'),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The round settings button of Biz's top row.
class SettingsTopButton extends StatelessWidget {
  const SettingsTopButton({super.key});

  @override
  Widget build(BuildContext context) => AtIconButton(
    AtIcons.settings,
    key: const ValueKey('top-actions-settings'),
    semanticLabel: context.l10n.settingsTitle,
    onPressed: () => unawaited(context.push(Routes.settings)),
  );
}
