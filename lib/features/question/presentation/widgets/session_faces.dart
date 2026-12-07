import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../design/design.dart';
import '../../../session/presentation/avatar_providers.dart';
import '../../../session/presentation/session_controller.dart';

const _hilo = AssetImage('assets/atcha/cast/avatar_hilo.webp');
const _selo = AssetImage('assets/atcha/cast/avatar_selo.webp');

/// The two of you as two overlapping round photos (the board's `avpair`):
/// your photo and your partner's when they have them, else Hilo and Selo.
class SessionAvPair extends ConsumerWidget {
  const SessionAvPair({super.key, this.size = 30, this.onPaper = false});

  final double size;
  final bool onPaper;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasPartner =
        ref.watch(sessionProvider).value?.partner?.firstName.isNotEmpty ??
        false;
    final mine = ref.watch(myAvatarImageProvider);
    final theirs = hasPartner ? ref.watch(partnerAvatarImageProvider) : null;
    return AtAvPair(
      size: size,
      onPaper: onPaper,
      first: mine ?? _hilo,
      second: theirs ?? _selo,
    );
  }
}

/// One of the two as a round photo: their own avatar (the profile picture
/// they chose: a photo, Hilo or Selo) wherever it is set; without one, the
/// first letter of their name in the one letter style every face shares
/// ([FaceDisc]). Hilo and Selo are never guessed for someone who has not
/// chosen them: a wrong face on an answer breaks trust. [ring] is the colour
/// around it (the paper or the canvas it sits on).
class SessionFace extends ConsumerWidget {
  const SessionFace({
    super.key,
    this.partner = false,
    this.size = 30,
    this.onPaper = false,
    this.ringWidth = 2,
  });

  final bool partner;
  final double size;
  final bool onPaper;
  final double ringWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photo = ref.watch(
      partner ? partnerAvatarImageProvider : myAvatarImageProvider,
    );
    final session = ref.watch(sessionProvider).value;
    final name = partner ? session?.partner?.firstName : session?.me.firstName;
    final letter = Avatar.initialsOf(name);
    return FaceDisc(
      image: photo ?? (letter.isEmpty ? (partner ? _selo : _hilo) : null),
      letter: letter,
      size: size,
      onPaper: onPaper,
      ringWidth: ringWidth,
    );
  }
}

/// A face as a disc: [image] when there is one, else [letter] on felt: the
/// same felt and ivory letter for both of you, in every game, journey and
/// answer, so a letter never reads as a colour code.
class FaceDisc extends StatelessWidget {
  const FaceDisc({
    super.key,
    this.image,
    this.letter = '',
    this.size = 30,
    this.onPaper = false,
    this.ringWidth = 2,
  });

  final ImageProvider? image;
  final String letter;
  final double size;
  final bool onPaper;
  final double ringWidth;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final photo = image;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: at.felt,
          border: ringWidth <= 0
              ? null
              : Border.all(
                  color: onPaper ? at.ink : at.wine1,
                  width: ringWidth,
                ),
          image: photo == null
              ? null
              : DecorationImage(
                  image: photo,
                  fit: BoxFit.cover,
                  // A photo that cannot be read leaves the felt disc.
                  onError: (_, _) {},
                ),
        ),
        child: photo == null && letter.isNotEmpty
            ? Text(
                letter,
                textScaler: TextScaler.noScaling,
                style: AtType.cap.copyWith(
                  color: at.ivory,
                  fontWeight: FontWeight.w700,
                  fontSize: size * 0.42,
                  height: 1,
                ),
              )
            : null,
      ),
    );
  }
}
