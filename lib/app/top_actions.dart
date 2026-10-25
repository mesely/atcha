import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../design/design.dart';
import '../features/inbox/presentation/inbox_providers.dart';
import '../features/session/presentation/avatar_providers.dart';
import '../features/session/presentation/session_controller.dart';
import 'router.dart';

/// Height of the pinned top strip the tabs start below.
const topActionsBarHeight = 72.0;

/// Balanced tab actions: notifications on the left, avatars or Biz settings
/// on the right. The safe-area strip stays pinned while content scrolls.
class TopActions extends ConsumerWidget {
  const TopActions({super.key, required this.onBiz, required this.onBizTab});

  /// Opens the Biz tab (from the avatars).
  final VoidCallback onBiz;

  /// Whether Biz is the current tab (then Settings replaces the avatars).
  final bool onBizTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final session = ref.watch(sessionProvider).value;
    final unread = ref.watch(inboxUnreadProvider).value ?? 0;
    final partner = session?.partner?.firstName;
    return Row(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            AtchaIconButton(
              key: const ValueKey('top-actions-bell'),
              icon: unread > 0
                  ? AtchaIcons.notificationsFill
                  : AtchaIcons.notifications,
              style: AtchaIconButtonStyle.glass,
              size: 48,
              semanticLabel: unread > 0
                  ? l10n.inboxBellUnread(unread)
                  : l10n.inboxBell,
              onPressed: () => unawaited(context.push(Routes.inbox)),
            ),
            if (unread > 0)
              Positioned(
                right: 2,
                top: 2,
                child: IgnorePointer(child: _Badge(count: unread)),
              ),
          ],
        ),
        const Spacer(),
        if (onBizTab)
          AtchaIconButton(
            key: const ValueKey('top-actions-settings'),
            icon: AtchaIcons.settings,
            style: AtchaIconButtonStyle.glass,
            size: 48,
            semanticLabel: l10n.settingsTitle,
            onPressed: () => unawaited(context.push(Routes.settings)),
          )
        else
          SizedBox(
            key: const ValueKey('top-actions-avatars'),
            height: 48,
            child: Center(
              child: PairedAvatars(
                size: 32,
                yourName: session?.me.firstName ?? '',
                partnerName: partner == null || partner.isEmpty
                    ? null
                    : partner,
                yourImage: ref.watch(myAvatarImageProvider),
                partnerImage: partner == null || partner.isEmpty
                    ? null
                    : ref.watch(partnerAvatarImageProvider),
                onPressed: onBiz,
              ),
            ),
          ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final label = count > 9 ? '9+' : '$count';
    return Container(
      key: const ValueKey('top-actions-badge'),
      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: colors.rose,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: colors.backgroundPrimary, width: 1.5),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: context.type.caption.copyWith(
          color: colors.onRose,
          fontWeight: FontWeight.w700,
          height: 1.1,
        ),
        textScaler: TextScaler.noScaling,
      ),
    );
  }
}

/// The tabs' pinned top strip: content starts below it (the safe-area top
/// grows by its height) and scrolls under a short fade, so the actions stay
/// legible over anything.
class PinnedTopActions extends StatefulWidget {
  const PinnedTopActions({
    super.key,
    required this.child,
    required this.actions,
    this.title,
  });

  final Widget child;
  final Widget actions;

  /// The tab's name, centered and small between the actions. It appears
  /// once the page's own title has scrolled away (the page says it first).
  final String? title;

  /// How far the page scrolls before the bar title is fully shown.
  static const double _titleReveal = 56;

  @override
  State<PinnedTopActions> createState() => _PinnedTopActionsState();
}

class _PinnedTopActionsState extends State<PinnedTopActions> {
  final _titleOpacity = ValueNotifier<double>(0);

  @override
  void didUpdateWidget(PinnedTopActions old) {
    super.didUpdateWidget(old);
    if (old.title != widget.title) _titleOpacity.value = 0;
  }

  @override
  void dispose() {
    _titleOpacity.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    final v = ((n.metrics.pixels - 24) / PinnedTopActions._titleReveal).clamp(
      0.0,
      1.0,
    );
    if (v != _titleOpacity.value) _titleOpacity.value = v;
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.child;
    final actions = widget.actions;
    final title = widget.title;
    final mq = MediaQuery.of(context);
    final top = mq.padding.top;
    final colors = context.colors;
    return Stack(
      children: [
        MediaQuery(
          data: mq.copyWith(
            padding: mq.padding.copyWith(top: top + topActionsBarHeight),
          ),
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: child,
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: top + topActionsBarHeight + AtchaSpace.md,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colors.backgroundPrimary,
                    colors.backgroundPrimary.withValues(alpha: 0.85),
                    colors.backgroundPrimary.withValues(alpha: 0),
                  ],
                  stops: const [0, 0.7, 1],
                ),
              ),
            ),
          ),
        ),
        if (title case final t?)
          Positioned(
            top: top + (topActionsBarHeight - 48) / 2,
            height: 48,
            // Clear of the bell and profile buttons on either side.
            left: mq.padding.left + AtchaSpace.gutter + 64,
            right: mq.padding.right + AtchaSpace.gutter + 64,
            child: IgnorePointer(
              child: Center(
                child: ValueListenableBuilder<double>(
                  valueListenable: _titleOpacity,
                  builder: (context, v, child) =>
                      Opacity(opacity: v, child: child),
                  child: Semantics(
                    header: true,
                    child: Text(
                      t,
                      key: const ValueKey('top-actions-title'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      textScaler: MediaQuery.textScalerOf(context)
                          .clamp(maxScaleFactor: 1.3),
                      style: context.type.headline.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        Positioned(
          top: top + (topActionsBarHeight - 48) / 2,
          left: mq.padding.left + AtchaSpace.gutter,
          right: mq.padding.right + AtchaSpace.gutter,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AtchaSpace.readable),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.sm),
                child: Align(alignment: Alignment.centerRight, child: actions),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
