import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design/design.dart';
import '../../session/presentation/avatar_providers.dart';
import '../../session/presentation/session_controller.dart';

/// Where one of you is with a shared thing.
enum FaceState {
  /// Nothing yet.
  open,

  /// Answered (sealed or revealed): a check on the shoulder.
  done,

  /// Your partner has it open right now: a lit ring (Şu an buradayız).
  here,
}

/// The two of you as one object: your face and your partner's, overlapping
/// like the brand mark, each carrying their own state. The same grammar on
/// Today, in Konuş and on a result: you on the left (filled), your partner
/// on the right (rose ring), a check once answered, a breathing dashed ring
/// while they haven't, a soft glow while they are here.
class CoupleFaces extends ConsumerWidget {
  const CoupleFaces({
    super.key,
    this.you = FaceState.open,
    this.partner = FaceState.open,
    this.size = 32,
    this.waitingForPartner = false,
  });

  final FaceState you;
  final FaceState partner;
  final double size;

  /// You are done and the partner is not: their ring breathes.
  final bool waitingForPartner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).value;
    final yourImage = ref.watch(myAvatarImageProvider);
    final partnerImage = ref.watch(partnerAvatarImageProvider);
    final colors = context.colors;
    final gap = context.onPaper ? colors.paper : colors.backgroundPrimary;
    final partnerName = session?.partner?.firstName;
    final overlap = size * 0.72;
    return ExcludeSemantics(
      child: SizedBox(
        width: size + overlap + AtchaSpace.xs,
        height: size + AtchaSpace.xs,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            PositionedDirectional(
              start: overlap,
              top: 0,
              child: _Face(
                state: partner,
                size: size,
                child: Avatar(
                  initial: partnerName,
                  role: AvatarRole.partner,
                  image: partnerImage,
                  size: size,
                  waiting: partnerName == null,
                  breathe: waitingForPartner && partner == FaceState.open,
                  gapColor: gap,
                ),
              ),
            ),
            PositionedDirectional(
              start: 0,
              top: 0,
              child: _Face(
                state: you,
                size: size,
                child: Avatar(
                  initial: session?.me.firstName,
                  image: yourImage,
                  size: size,
                  gapColor: gap,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Face extends StatelessWidget {
  const _Face({required this.state, required this.size, required this.child});

  final FaceState state;
  final double size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final onPaper = context.onPaper;
    final badge = (size * 0.46).clamp(10.0, 20.0);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (state == FaceState.here)
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: (onPaper ? colors.partnerOnPaper : colors.partner)
                        .withValues(alpha: 0.55),
                    blurRadius: size * 0.45,
                    spreadRadius: size * 0.06,
                  ),
                ],
              ),
            ),
          ).atchaBreathe(),
        child,
        if (state == FaceState.done)
          PositionedDirectional(
            end: -AtchaSpace.xxs,
            bottom: -AtchaSpace.xxs,
            child: Container(
              width: badge,
              height: badge,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: onPaper ? colors.tones.inkTop : colors.selectedFill,
                border: Border.all(
                  color: onPaper ? colors.paper : colors.backgroundPrimary,
                  width: AtchaSpace.xxs,
                ),
              ),
              child: Icon(
                AtchaIcons.check,
                size: badge * 0.62,
                color: onPaper ? colors.paperHighlight : colors.onSelected,
              ),
            ),
          ),
      ],
    );
  }
}
