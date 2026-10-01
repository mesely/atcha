import 'package:flutter/material.dart';

import '../../core/text/tr_case.dart';
import '../theme.dart';
import '../tokens.dart';
import 'cards.dart';
import 'pressable.dart';

/// Which partner an avatar stands for. Partners are told apart by position
/// and fill, never by color: you are filled (inverse), your partner outlined.
enum AvatarRole { you, partner }

/// Circular avatar: a photo, or initials set in the serif.
class AtchaAvatar extends StatelessWidget {
  const AtchaAvatar({
    super.key,
    required this.name,
    this.role = AvatarRole.you,
    this.image,
    this.size = 40,
    this.ringColor,
  });

  final String name;
  final AvatarRole role;
  final ImageProvider? image;
  final double size;

  /// A ring in the background color, used where avatars overlap.
  final Color? ringColor;

  static String initialsOf(String name) {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    if (words.isEmpty) return '';
    final first = String.fromCharCode(words.first.runes.first);
    return trUpper(first);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final filled = role == AvatarRole.you;
    // On the inverse surface the roles keep their shape (filled vs outlined)
    // but swap ink and paper, so the outlined partner stays visible on black.
    final inverse = HeroScope.isInverse(context);
    final ink = inverse ? colors.textOnInverse : colors.surfaceInverse;
    final paper = inverse ? colors.surfaceInverse : colors.textOnInverse;
    final fg = filled ? paper : ink;
    final initials = Text(
      initialsOf(name),
      style: context.type.quote.copyWith(
        fontSize: size * 0.48,
        height: 1,
        letterSpacing: 0,
        color: fg,
      ),
      textScaler: TextScaler.noScaling,
    );

    Widget avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? ink : null,
        border: filled ? null : Border.all(color: ink),
      ),
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      child: image == null
          ? initials
          : Image(
              image: image!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => initials,
            ),
    );
    if (ringColor != null) {
      avatar = Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(shape: BoxShape.circle, color: ringColor),
        child: avatar,
      );
    }
    return Semantics(
      label: name,
      image: image != null,
      excludeSemantics: true,
      child: avatar,
    );
  }
}

/// Two overlapping circles: the brand mark and the profile entry point.
///
/// [partnerName] null renders an empty outlined circle (not linked yet).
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
  Widget build(BuildContext context) {
    final colors = context.colors;
    final inverse = HeroScope.isInverse(context);
    final overlap = size * 0.32;
    final mark = SizedBox(
      width: size * 2 - overlap,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: size - overlap,
            child: partnerName == null
                ? Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: inverse
                            ? colors.textOnInverseSecondary
                            : colors.textTertiary,
                      ),
                    ),
                  )
                : AtchaAvatar(
                    name: partnerName!,
                    role: AvatarRole.partner,
                    image: partnerImage,
                    size: size,
                  ),
          ),
          Positioned(
            left: -2,
            top: -2,
            child: AtchaAvatar(
              name: yourName,
              image: yourImage,
              size: size,
              ringColor: inverse
                  ? colors.surfaceInverse
                  : colors.backgroundPrimary,
            ),
          ),
        ],
      ),
    );

    if (onPressed == null) {
      return ExcludeSemantics(child: mark);
    }
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: context.l10n.coupleMarkLabel,
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.pillAll,
      builder: (context, state) => AnimatedOpacity(
        duration: context.motion.fast,
        opacity: state.pressed ? 0.7 : 1,
        child: Padding(
          padding: const EdgeInsets.all(AtchaSpace.sm),
          child: mark,
        ),
      ),
    );
  }
}
