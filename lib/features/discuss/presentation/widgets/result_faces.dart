import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../../session/presentation/avatar_providers.dart';

/// The avatar sizes of every result surface, by role. Two sizes: a face
/// beside an answer ([voice]) and a face in a dense row or beside a chat
/// bubble ([compact]). The couple's own mark ([pair]) is its own role.
abstract final class ResultFace {
  /// The face heading an answer, a ranking or a journey step.
  static const double voice = 36;

  /// A face in a list of rounds, a note line or a chat run.
  static const double compact = 28;

  /// One face of the pair over a result.
  static const double pair = 56;
}

/// A person's face and name heading what they answered.
///
/// The face lives in a header region of fixed height, so a short answer, a
/// wrapping one or a missing one never moves it: faces sit at the same place
/// from one result to the next. You read from the left; your partner mirrors
/// to the right, so the two faces face each other across a pair of cards.
class ResultVoiceHeader extends StatelessWidget {
  const ResultVoiceHeader({
    super.key,
    required this.name,
    required this.role,
    this.label,
    this.size = ResultFace.voice,
    this.nameColor,
    this.image,
    this.gap = AtchaSpace.sm,
  });

  /// The person's name (the face's initial).
  final String name;

  /// The words beside the face, when they differ from [name].
  final String? label;
  final AvatarRole role;
  final double size;
  final Color? nameColor;
  final ImageProvider? image;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final partner = role == AvatarRole.partner;
    final face = SessionAvatar(
      initial: name,
      role: role,
      size: size,
      image: image,
    );
    final words = Flexible(
      child: Text(
        label ?? name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: partner ? TextAlign.end : TextAlign.start,
        style: context.type.caption.copyWith(
          color:
              nameColor ??
              (partner ? colors.partnerOnPaper : colors.onPaperSecondary),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: size),
      child: Row(
        mainAxisAlignment: partner
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          if (!partner) ...[face, SizedBox(width: gap), words],
          if (partner) ...[words, SizedBox(width: gap), face],
        ],
      ),
    );
  }
}
