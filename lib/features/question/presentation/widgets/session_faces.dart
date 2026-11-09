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

/// One of the two as a round photo: yours or your partner's, else Hilo or
/// Selo. [ring] is the colour around it (the paper or the canvas it sits on).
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
    final at = context.at;
    final photo = ref.watch(
      partner ? partnerAvatarImageProvider : myAvatarImageProvider,
    );
    // Without a photo, the name's initial: Hilo and Selo would guess who is
    // the woman and who the man, and a wrong face on an answer breaks trust.
    final session = ref.watch(sessionProvider).value;
    final name = partner ? session?.partner?.firstName : session?.me.firstName;
    final initial = (name == null || name.isEmpty)
        ? null
        : name.characters.first.toUpperCase();
    final fallback = photo == null && initial == null
        ? (partner ? _selo : _hilo)
        : null;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: photo == null && initial != null
            ? (partner ? at.ink2 : at.ink)
            : at.felt,
        border: Border.all(
          color: onPaper ? at.ink : at.wine1,
          width: ringWidth,
        ),
        image: photo != null || fallback != null
            ? DecorationImage(image: photo ?? fallback!, fit: BoxFit.cover)
            : null,
      ),
      child: photo == null && initial != null
          ? Text(
              initial,
              style: AtType.cap.copyWith(
                color: at.paper,
                fontWeight: FontWeight.w700,
                fontSize: size * 0.44,
                height: 1,
              ),
            )
          : null,
    );
  }
}
