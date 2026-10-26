import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/text/tr_case.dart';
import '../motion.dart';
import '../theme.dart';
import '../tokens.dart';
import '../typography.dart';
import 'pressable.dart';
import 'surfaces.dart';

/// Which partner an avatar stands for. Consistent everywhere: you are a
/// filled ivory disc (left, first), your partner a rose ring (right,
/// second). Shape and position carry it, never color alone.
enum AvatarRole { you, partner }

/// A circular avatar: a photo, an initial, or a waiting ring.
///
/// - [role] `you`: a filled ivory disc with a wine initial (on paper, a wine
///   disc with an ivory initial).
/// - [role] `partner`: a rose ring with a rose initial (deep rose on paper).
/// - [waiting]: a dashed ring with no initial, for a partner who hasn't
///   joined or answered yet; it breathes softly ([breathe]).
///
/// The initial comes from [initial] (a real name, or the letter itself),
/// never from a display label such as "Sen".
class Avatar extends StatelessWidget {
  const Avatar({
    super.key,
    this.initial,
    this.role = AvatarRole.you,
    this.image,
    this.size = 40,
    this.waiting = false,
    this.breathe = false,
    this.gapColor,
    this.semanticLabel,
  });

  /// A real name (its first letter is shown) or the initial itself. Null:
  /// no letter (a plain disc or ring).
  final String? initial;
  final AvatarRole role;
  final ImageProvider? image;
  final double size;

  /// Not here yet: a dashed ring.
  final bool waiting;

  /// Breathe while [waiting] (static under reduced motion).
  final bool breathe;

  /// A ring in the surface color around the avatar, where avatars overlap.
  final Color? gapColor;

  /// Read by screen readers; null excludes the avatar from semantics.
  final String? semanticLabel;

  /// The first letter of [name], Turkish-uppercased (`ilkay` → `İ`).
  static String initialsOf(String? name) {
    final words = (name ?? '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty);
    if (words.isEmpty) return '';
    return trUpper(String.fromCharCode(words.first.runes.first));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final onPaper = context.onPaper;
    final letter = initialsOf(initial);
    final ringWidth = math.max(1.5, size * 0.05);

    final Widget face;
    if (waiting) {
      face = CustomPaint(
        size: Size.square(size),
        painter: _DashedRingPainter(
          color: onPaper
              ? colors.onPaper.withValues(alpha: 0.32)
              : colors.textPrimary.withValues(alpha: 0.4),
          width: ringWidth,
        ),
      );
    } else if (role == AvatarRole.you) {
      final ink = onPaper ? colors.paperHighlight : colors.onYou;
      face = Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          // A photo is framed like your partner's: one even ring.
          border: image != null
              ? Border.all(
                  color: onPaper ? colors.ink : colors.paperHighlight,
                  width: ringWidth,
                )
              : colors.isLight && !onPaper
              ? Border.all(color: colors.textTertiary, width: ringWidth)
              : null,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: onPaper
                ? [colors.tones.inkTop, colors.ink]
                : [
                    Color.lerp(colors.you, colors.paperHighlight, 0.3)!,
                    colors.you,
                  ],
          ),
        ),
        child: image == null
            ? _content(context, letter, ink)
            : Padding(
                padding: EdgeInsets.all(ringWidth + 1),
                child: ClipOval(child: _content(context, letter, ink)),
              ),
      );
    } else {
      final ring = onPaper ? colors.partnerOnPaper : colors.partner;
      face = Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: ring, width: ringWidth),
          color: ring.withValues(alpha: onPaper ? 0.06 : 0.1),
        ),
        child: image == null
            ? _content(context, letter, ring)
            : Padding(
                padding: EdgeInsets.all(ringWidth + 1),
                child: ClipOval(child: _content(context, letter, ring)),
              ),
      );
    }

    Widget avatar = face;
    if (waiting && breathe) avatar = avatar.atchaBreathe(depth: 0.05);
    if (gapColor != null) {
      avatar = Container(
        padding: EdgeInsets.all(math.max(2, size * 0.06)),
        decoration: BoxDecoration(shape: BoxShape.circle, color: gapColor),
        child: avatar,
      );
    }
    if (semanticLabel == null) return ExcludeSemantics(child: avatar);
    return Semantics(
      label: semanticLabel,
      image: image != null,
      excludeSemantics: true,
      child: avatar,
    );
  }

  Widget _content(BuildContext context, String letter, Color ink) {
    final text = Text(
      letter,
      style: context.type.title3.copyWith(
        fontFamily: size >= 40 ? AtchaType.displayFamily : null,
        fontWeight: FontWeight.w500,
        fontSize: size * 0.42,
        height: 1,
        letterSpacing: 0,
        color: ink,
      ),
      textScaler: TextScaler.noScaling,
    );
    if (image == null) return text;
    // The initial stays until the photo is ready, then the photo fades in
    // over it: never an empty circle while it loads.
    return Stack(
      alignment: Alignment.center,
      children: [
        text,
        Image(
          image: image!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          frameBuilder: (context, child, frame, sync) => sync
              ? child
              : AnimatedOpacity(
                  duration: const Duration(milliseconds: 180),
                  opacity: frame == null ? 0 : 1,
                  child: child,
                ),
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _DashedRingPainter extends CustomPainter {
  const _DashedRingPainter({required this.color, required this.width});

  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final r = (size.shortestSide - width) / 2;
    final c = size.center(Offset.zero);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    final circumference = 2 * math.pi * r;
    final dashes = math.max(8, (circumference / (width * 4.5)).floor());
    final sweep = 2 * math.pi / dashes;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        i * sweep - math.pi / 2,
        sweep * 0.45,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedRingPainter old) =>
      old.color != color || old.width != width;
}

/// Circular avatar keyed by a name (legacy API; prefer [Avatar]).
///
/// [name] is a real name: its first letter is the initial.
class AtchaAvatar extends StatelessWidget {
  const AtchaAvatar({
    super.key,
    required this.name,
    this.role = AvatarRole.you,
    this.image,
    this.size = 40,
    this.ringColor,
    this.initial,
  });

  /// Read by screen readers. Also the initial's source unless [initial] is
  /// set.
  final String name;
  final AvatarRole role;
  final ImageProvider? image;
  final double size;

  /// A gap ring in the surface color, used where avatars overlap.
  final Color? ringColor;

  /// The real name (or letter) for the initial, when [name] is a label.
  final String? initial;

  static String initialsOf(String name) => Avatar.initialsOf(name);

  @override
  Widget build(BuildContext context) => Avatar(
    initial: initial ?? name,
    role: role,
    image: image,
    size: size,
    gapColor: ringColor,
    semanticLabel: name,
  );
}

/// Two overlapping circles: the brand mark, you and your partner, and the
/// entry point to profile and settings.
///
/// You (left, on top) are the filled disc; your partner (right) the rose
/// ring. [partnerName] null (not linked yet) shows the waiting ring.
class PairedAvatars extends StatelessWidget {
  const PairedAvatars({
    super.key,
    required this.yourName,
    this.partnerName,
    this.yourImage,
    this.partnerImage,
    this.size = 36,
    this.onPressed,
    this.semanticLabel,
    this.partnerWaiting,
  });

  /// Your real first name (the initial's source).
  final String yourName;
  final String? partnerName;
  final ImageProvider? yourImage;
  final ImageProvider? partnerImage;
  final double size;
  final VoidCallback? onPressed;

  /// The tap's label; defaults to "Profil ve ayarlar".
  final String? semanticLabel;

  /// Forces the waiting ring for the partner (defaults to
  /// `partnerName == null`).
  final bool? partnerWaiting;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final onPaper = context.onPaper;
    final overlap = size * 0.3;
    final gap = math.max(2.0, size * 0.06);
    final waiting = partnerWaiting ?? partnerName == null;
    final mark = SizedBox(
      width: size * 2 - overlap + gap,
      height: size + gap * 2,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: size - overlap + gap,
            top: gap,
            child: Avatar(
              initial: partnerName,
              role: AvatarRole.partner,
              image: partnerImage,
              size: size,
              waiting: waiting,
              breathe: waiting,
            ),
          ),
          Positioned(
            left: 0,
            top: 0,
            child: Avatar(
              initial: yourName,
              image: yourImage,
              size: size,
              gapColor: onPaper ? colors.paper : colors.backgroundPrimary,
            ),
          ),
        ],
      ),
    );

    if (onPressed == null) return ExcludeSemantics(child: mark);
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel ?? context.l10n.coupleMarkLabel,
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.pillAll,
      builder: (context, state) => AnimatedOpacity(
        duration: context.motion.fast,
        opacity: state.pressed ? 0.75 : 1,
        child: Padding(
          padding: const EdgeInsets.all(AtchaSpace.xs),
          child: mark,
        ),
      ),
    );
  }
}

/// Legacy name of [PairedAvatars] (kept so feature code compiles).
class CoupleMark extends StatelessWidget {
  const CoupleMark({
    super.key,
    required this.yourName,
    this.partnerName,
    this.yourImage,
    this.partnerImage,
    this.size = 32,
    this.onPressed,
  });

  final String yourName;
  final String? partnerName;
  final ImageProvider? yourImage;
  final ImageProvider? partnerImage;
  final double size;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => PairedAvatars(
    yourName: yourName,
    partnerName: partnerName,
    yourImage: yourImage,
    partnerImage: partnerImage,
    size: size,
    onPressed: onPressed,
  );
}
