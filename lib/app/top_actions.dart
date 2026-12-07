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
/// and the day's date on the left, the pair's round photos on the right (they
/// open Biz). The other tabs draw their own top row (see [AtTabHeader]) with
/// the same bell.
class TodayTopRow extends ConsumerWidget {
  const TodayTopRow({super.key, this.date});

  /// "24 Ekim · Cumartesi", as an eyebrow beside the bell.
  final String? date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final session = ref.watch(sessionProvider).value;
    final partner = session?.partner?.firstName;
    final hasPartner = partner != null && partner.isNotEmpty;
    final mine = ref.watch(myAvatarImageProvider);
    final theirs = hasPartner ? ref.watch(partnerAvatarImageProvider) : null;
    return Row(
      children: [
        const BellTopButton(),
        const SizedBox(width: 14),
        Expanded(
          child: date == null
              ? const SizedBox.shrink()
              : Semantics(
                  key: const ValueKey('today-date'),
                  label: date,
                  excludeSemantics: true,
                  child: AtEyebrow(date!),
                ),
        ),
        const SizedBox(width: 8),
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
                child: hasPartner
                    ? AtAvPair(
                        size: 40,
                        first: mine ?? _hilo,
                        // Never the same face twice: without a partner's own
                        // picture, the other one of the pair.
                        second: theirs ?? _otherCast(mine),
                      )
                    // Before the partner joins: your face and an empty
                    // place beside it, never a stand-in partner.
                    : _FaceAndPlace(mine: mine ?? _hilo),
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

/// Your round photo and a stitched empty disc where your partner's will be.
class _FaceAndPlace extends StatelessWidget {
  const _FaceAndPlace({required this.mine});

  final ImageProvider mine;

  static const _size = 40.0;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return SizedBox(
      width: _size * 2 - 10,
      height: _size,
      child: Stack(
        children: [
          Positioned(
            left: _size - 10,
            child: SizedBox.square(
              key: const ValueKey('top-actions-empty-place'),
              dimension: _size,
              child: CustomPaint(
                painter: AtStitchPainter(
                  color: at.ivory.withValues(alpha: .45),
                  radius: _size / 2 - 1,
                  inset: 1,
                  width: 1.4,
                  dash: 3.6,
                  gap: 3,
                ),
              ),
            ),
          ),
          Container(
            width: _size,
            height: _size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: at.felt,
              border: Border.all(color: at.wine1, width: 2),
              image: DecorationImage(
                image: mine,
                fit: BoxFit.cover,
                onError: (_, _) {},
              ),
            ),
          ),
        ],
      ),
    );
  }
}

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
