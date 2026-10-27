import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../design/art/love.dart';
import '../../../design/design.dart';
import '../../session/presentation/avatar_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../../us/presentation/us_providers.dart';
import '../domain/small_gesture.dart';
import 'small_gesture_providers.dart';
import 'widgets/bab_frame.dart';

/// Küçük jest (the board's `jest`): a calm page, "Bugün küçük bir şey?", and
/// one paper with what the partner themselves wrote after the monthly talk:
/// a small wish of theirs, or a small thing they meant to do for you. Never
/// inferred from their answers, never a task: "İsterseniz", and three ways
/// out: done ("Yaptım"), "Başka bir fikir", "Bugün olmasın". Nothing is sent
/// to anyone; what you mark stays on this phone.
class SmallGestureScreen extends ConsumerStatefulWidget {
  const SmallGestureScreen({super.key});

  @override
  ConsumerState<SmallGestureScreen> createState() => _SmallGestureScreenState();
}

class _SmallGestureScreenState extends ConsumerState<SmallGestureScreen> {
  bool _doneNow = false;

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.today);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final view = ref.watch(smallGestureProvider);
    final idea = view.current;
    final today = ref.read(usTodayProvider);
    final session = ref.watch(sessionProvider).value;
    final partner = (session?.partner?.firstName.trim().isNotEmpty ?? false)
        ? session!.partner!.firstName
        : l10n.partnerFallbackName;
    final large = !babRoomForArt(context, minHeight: 700);
    return BabFrame(
      onExit: _leave,
      trailing: AtAvPair(
        size: 40,
        first:
            ref.watch(myAvatarImageProvider) ??
            const AssetImage('assets/atcha/cast/avatar_hilo.webp'),
        second:
            ref.watch(partnerAvatarImageProvider) ??
            const AssetImage('assets/atcha/cast/avatar_selo.webp'),
      ),
      children: [
        AtEyebrow(l10n.jestEyebrow),
        const SizedBox(height: 6),
        Semantics(
          header: true,
          child: Text.rich(
            atRich(l10n.jestTitle, AtType.h2.copyWith(color: at.ivory)),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(top: large ? 28 : 120),
          child: _doneNow
              ? _CalmPaper(
                  key: const ValueKey('jest-done'),
                  title: l10n.jestDoneTitle,
                  body: l10n.jestDoneBody,
                  onClose: _leave,
                  love: large ? null : AtchaLove.hairstroke,
                )
              : idea == null
              ? _CalmPaper(
                  key: const ValueKey('jest-empty'),
                  title: l10n.jestEmptyTitle,
                  body: l10n.jestEmptyBody,
                  onClose: _leave,
                  love: large ? null : AtchaLove.hairstroke,
                )
              : _IdeaPaper(
                  idea: idea,
                  partner: partner,
                  many: view.open.length > 1,
                  large: large,
                  onDone: () async {
                    await ref
                        .read(gestureLocalProvider.notifier)
                        .markDone(idea, today);
                    if (mounted) setState(() => _doneNow = true);
                  },
                  onAnother: () => unawaited(
                    ref
                        .read(gestureLocalProvider.notifier)
                        .another(today, view.open.length),
                  ),
                  onNotToday: () async {
                    await ref
                        .read(gestureLocalProvider.notifier)
                        .hideToday(today);
                    if (mounted) _leave();
                  },
                ),
        ),
      ],
    );
  }
}

/// The paper with the partner's own words.
class _IdeaPaper extends StatelessWidget {
  const _IdeaPaper({
    required this.idea,
    required this.partner,
    required this.many,
    required this.large,
    required this.onDone,
    required this.onAnother,
    required this.onNotToday,
  });

  final GestureIdea idea;
  final String partner;
  final bool many;
  final bool large;
  final VoidCallback onDone;
  final VoidCallback onAnother;
  final VoidCallback onNotToday;

  /// The words are the partner's and any length up to 160: set them large
  /// when short, smaller as they grow.
  static (double, double) _size(int length) {
    if (length <= 44) return (28, 34);
    if (length <= 90) return (23, 29);
    return (19, 25);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final (size, line) = _size(idea.text.characters.length);
    return AtPaper(
      key: const ValueKey('jest-paper'),
      padding: const EdgeInsets.fromLTRB(24, 26, 24, 20),
      tapes: const [AtTapeSpec(AtHue.coral, left: 24)],
      over: [
        if (!large)
          const Positioned(
            right: 10,
            top: -120,
            child: BabScene(AtchaLove.hairstroke, height: 150),
          ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AtEyebrow(l10n.jestPaperEyebrow, onPaper: true),
          const SizedBox(height: 10),
          Text(
            '“${idea.text}”',
            key: const ValueKey('jest-text'),
            style: AtType.h3.copyWith(
              color: at.ink,
              fontSize: size,
              height: line / size,
            ),
            textScaler: AtchaType.displayScaler(context),
          ),
          const SizedBox(height: 14),
          Text(
            idea.isWish
                ? l10n.jestFromWish(partner)
                : l10n.jestFromOffer(partner),
            style: AtType.small.copyWith(color: at.ink2),
          ),
          const SizedBox(height: 18),
          AtButton(
            key: const ValueKey('jest-done-button'),
            label: l10n.jestDone,
            onPressed: onDone,
          ),
          const SizedBox(height: 6),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (many)
                AtLink(
                  l10n.jestOther,
                  key: const ValueKey('jest-other'),
                  onPaper: true,
                  onPressed: onAnother,
                )
              else
                const SizedBox.shrink(),
              AtLink(
                l10n.jestNotToday,
                key: const ValueKey('jest-not-today'),
                onPaper: true,
                onPressed: onNotToday,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A paper with only a line and a way out: after "Yaptım", or when there is
/// nothing asked of you.
class _CalmPaper extends StatelessWidget {
  const _CalmPaper({
    super.key,
    required this.title,
    required this.body,
    required this.onClose,
    this.love,
  });

  final String title;
  final String body;
  final VoidCallback onClose;
  final AtchaLove? love;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    return AtPaper(
      padding: const EdgeInsets.fromLTRB(24, 26, 24, 20),
      tapes: const [AtTapeSpec(AtHue.coral, left: 24)],
      over: [
        if (love != null)
          Positioned(right: 10, top: -120, child: BabScene(love!, height: 150)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text.rich(
            atRich(
              title,
              AtType.h3.copyWith(color: at.ink, fontSize: 28, height: 34 / 28),
            ),
            textScaler: AtchaType.displayScaler(context),
          ),
          const SizedBox(height: 12),
          Text(body, style: AtType.small.copyWith(color: at.ink2)),
          const SizedBox(height: 18),
          AtButton(
            key: const ValueKey('jest-close'),
            label: l10n.jestClose,
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}

/// The thin row on Today: "Küçük bir jest". Draws nothing unless the partner
/// has left something you have not done or put off for today.
class SmallGestureTodayLine extends ConsumerWidget {
  const SmallGestureTodayLine({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(smallGestureProvider);
    if (!view.hasOpen) return const SizedBox.shrink();
    final l10n = context.l10n;
    return AtRow(
      key: const ValueKey('small-gesture-line'),
      title: l10n.jestTodayTitle,
      meta: l10n.jestTodayMeta,
      hue: AtHue.coral,
      icon: AtIcons.gift,
      onPressed: () => unawaited(context.push(Routes.jest)),
    );
  }
}
