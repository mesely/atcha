import 'package:flutter/material.dart';

import '../../../../design/design.dart';

/// Who is where, in one glance: your avatar and your partner's, overlapping
/// like the brand mark, each marked once they answered, and one line.
///
/// A partner who hasn't answered is a dashed ring that breathes; with no
/// partner yet ([partnerName] null) the ring stays empty and still.
class PresenceLine extends StatelessWidget {
  const PresenceLine({
    super.key,
    required this.yourName,
    required this.partnerName,
    required this.youDone,
    required this.partnerDone,
    required this.text,
    this.emphasis = false,
  });

  final String yourName;
  final String? partnerName;
  final bool youDone;
  final bool partnerDone;
  final String text;

  /// The line asks something of you (your turn, open them): stronger ink.
  final bool emphasis;

  static const double _size = AtchaSpace.x2l + AtchaSpace.xs;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final gap = context.onPaper ? colors.paper : colors.backgroundPrimary;
    final partner = partnerName;
    return Semantics(
      liveRegion: true,
      label: text,
      excludeSemantics: true,
      child: Row(
        children: [
          SizedBox(
            width: _size * 1.75 + AtchaSpace.sm,
            height: _size + AtchaSpace.sm,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                PositionedDirectional(
                  start: _size * 0.75,
                  top: 0,
                  child: _Marked(
                    done: partnerDone,
                    child: Avatar(
                      initial: partner,
                      role: AvatarRole.partner,
                      size: _size,
                      waiting: partner == null,
                      breathe: partner != null && !partnerDone,
                      gapColor: gap,
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: 0,
                  top: 0,
                  child: _Marked(
                    done: youDone,
                    child: Avatar(
                      initial: yourName,
                      size: _size,
                      gapColor: gap,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AtchaSpace.md),
          Expanded(
            child: Text(
              text,
              style: (emphasis ? type.bodyStrong : type.subhead).copyWith(
                color: emphasis ? context.ink : context.inkSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A small sealed tick on an avatar's shoulder once that person answered.
class _Marked extends StatelessWidget {
  const _Marked({required this.done, required this.child});

  final bool done;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (!done) return child;
    const badge = AtchaSpace.lg;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        PositionedDirectional(
          end: -AtchaSpace.xxs,
          bottom: -AtchaSpace.xxs,
          child: Container(
            width: badge,
            height: badge,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.onPaper
                  ? colors.tones.inkTop
                  : colors.selectedFill,
              border: Border.all(
                color: context.onPaper
                    ? colors.paper
                    : colors.backgroundPrimary,
                width: AtchaSpace.xxs,
              ),
            ),
            child: Icon(
              AtchaIcons.check,
              size: AtchaSpace.sm + AtchaSpace.xxs,
              color: context.onPaper
                  ? colors.paperHighlight
                  : colors.onSelected,
            ),
          ).atchaPop(),
        ),
      ],
    );
  }
}
