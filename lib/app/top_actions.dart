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
/// on the left, the pair's round photos on the right (they open Biz). The
/// other tabs draw their own top row (see [AtTabHeader]) with the same bell.
class TodayTopRow extends ConsumerWidget {
  const TodayTopRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final session = ref.watch(sessionProvider).value;
    final partner = session?.partner?.firstName;
    final hasPartner = partner != null && partner.isNotEmpty;
    final mine = ref.watch(myAvatarImageProvider);
    final theirs = hasPartner ? ref.watch(partnerAvatarImageProvider) : null;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const BellTopButton(),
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
                  first: mine ?? _hilo,
                  // Never the same face twice: without a partner's own
                  // picture, the other one of the pair.
                  second: theirs ?? _otherCast(mine),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

const _hilo = AssetImage('assets/atcha/cast/avatar_hilo.webp');
const _selo = AssetImage('assets/atcha/cast/avatar_selo.webp');

ImageProvider _otherCast(ImageProvider? mine) => mine == _selo ? _hilo : _selo;

/// The bell with its unread dot: Bugün, Keşfet, Geçmiş and Biz each put it on
/// the left of their top row; it opens the inbox.
class BellTopButton extends ConsumerWidget {
  /// [scope] names the tab it sits on (every tab stays alive in the shell, so
  /// each bell needs a key of its own); Bugün's is the plain one.
  const BellTopButton({super.key, this.scope, this.labeled = false});

  final String? scope;

  /// The bell with its word ("Bildirimler"), as a pill: Biz, where Ayarlar
  /// is a pill too and the two sides should weigh the same.
  final bool labeled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final unread = ref.watch(inboxUnreadProvider).value ?? 0;
    final key = ValueKey(
      scope == null ? 'top-actions-bell' : 'top-actions-bell-$scope',
    );
    if (labeled) {
      return AtPillButton(
        key: key,
        icon: AtIcons.bell,
        label: l10n.inboxBell,
        dot: unread > 0,
        semanticLabel: unread > 0
            ? l10n.inboxBellUnread(unread)
            : l10n.inboxBell,
        onPressed: () => unawaited(context.push(Routes.inbox)),
      );
    }
    return AtIconButton(
      AtIcons.bell,
      key: key,
      dot: unread > 0,
      semanticLabel: unread > 0 ? l10n.inboxBellUnread(unread) : l10n.inboxBell,
      onPressed: () => unawaited(context.push(Routes.inbox)),
    );
  }
}

/// Biz's settings button: the cog and the word, so it reads as "Ayarlar".
class SettingsTopButton extends StatelessWidget {
  const SettingsTopButton({super.key});

  @override
  Widget build(BuildContext context) => AtPillButton(
    key: const ValueKey('top-actions-settings'),
    icon: AtIcons.settings,
    label: context.l10n.settingsTitle,
    onPressed: () => unawaited(context.push(Routes.settings)),
  );
}
