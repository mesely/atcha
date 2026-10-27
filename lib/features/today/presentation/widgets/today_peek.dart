import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../design/design.dart';
import '../../../session/presentation/avatar_providers.dart';
import '../../../session/presentation/session_controller.dart';

/// The two of you looking over the top edge of the day's card: Hilo for you,
/// Selo for your partner, as busts that show down to the chin (the characters
/// are Bugün's avatars; the profile photos live in the top row). Profile
/// photos can be switched back on with [usePhotos], which is off.
///
/// Put it in [AtPaper.under]; it positions itself over the whole card.
class TodayPeek extends ConsumerWidget {
  const TodayPeek({
    super.key,
    this.who = AtPeekWho.both,
    this.size = 98,
    this.tilt = 5,
    this.left = 40,
    this.alt = false,
  });

  final AtPeekWho who;

  /// The bust's width (a photo is a round three quarters of it).
  final double size;

  /// Degrees each head leans toward the other.
  final double tilt;
  final double left;

  /// The second outfit of the busts (`bust_*_b`).
  final bool alt;

  /// Whether a profile photo replaces a cast bust here. Off: the characters
  /// look over the card, always.
  static const bool usePhotos = false;

  /// Bust image widths over heights, by file: how tall a bust of a given
  /// width is.
  static const _aspect = {
    'hilo': 343 / 520,
    'hilo_b': 391 / 520,
    'selo': 311 / 520,
    'selo_b': 326 / 520,
  };

  /// How much of a bust shows over the edge: the face down to the chin.
  static const _bustVisible = 0.56;

  /// A photo's share above the edge: the whole face, the paper holds the rest.
  static const _photoVisible = 0.82;

  double get _photo => size * .74;

  ({double width, double top}) _bust(String name, double w, {double lift = 0}) {
    final key = alt ? '${name}_b' : name;
    final h = w / _aspect[key]!;
    return (width: w, top: -(h * _bustVisible) - lift);
  }

  /// How much room the card needs above it for the heads that look over it.
  static double reserve(
    WidgetRef ref,
    AtPeekWho who, {
    double size = 98,
    bool alt = false,
  }) {
    final photos = usePhotos && _photos(ref, who);
    if (photos) return size * .74 * _photoVisible + 22;
    double bust(String name, double w) {
      final key = alt ? '${name}_b' : name;
      return w / _aspect[key]! * _bustVisible;
    }

    final hilo = bust('hilo', size);
    final selo = bust('selo', size * 1.1) + 8;
    return switch (who) {
          AtPeekWho.hilo => hilo,
          AtPeekWho.selo => selo,
          AtPeekWho.both => math.max(hilo, selo),
        } +
        20;
  }

  static bool _photos(WidgetRef ref, AtPeekWho who) {
    final partner = ref.watch(
      sessionProvider.select(
        (s) => s.value?.partner?.firstName.isNotEmpty ?? false,
      ),
    );
    final mine = ref.watch(myAvatarImageProvider) != null;
    final theirs = partner && ref.watch(partnerAvatarImageProvider) != null;
    return switch (who) {
      AtPeekWho.hilo => mine,
      AtPeekWho.selo => theirs,
      AtPeekWho.both => mine && theirs,
    };
  }

  Widget _face(ImageProvider image, double angle) {
    final d = _photo;
    return Transform.rotate(
      angle: angle * math.pi / 180,
      alignment: Alignment.bottomCenter,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Color(0x66000000),
              offset: Offset(0, 4),
              blurRadius: 8,
              spreadRadius: -3,
            ),
          ],
        ),
        child: AtFace(image: image, size: d, onPaper: true),
      ),
    );
  }

  Widget _head(String name, double w, double angle) => Transform.rotate(
    angle: angle * math.pi / 180,
    alignment: Alignment.bottomCenter,
    child: Image(
      image: AssetImage('assets/atcha/cast/bust_$name${alt ? '_b' : ''}.webp'),
      width: w,
      excludeFromSemantics: true,
    ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final partnerKnown =
        ref.watch(sessionProvider).value?.partner?.firstName.isNotEmpty ??
        false;
    final mine = usePhotos ? ref.watch(myAvatarImageProvider) : null;
    final theirs = usePhotos && partnerKnown
        ? ref.watch(partnerAvatarImageProvider)
        : null;
    final children = <Widget>[];

    if (who != AtPeekWho.selo) {
      if (mine != null) {
        children.add(
          Positioned(
            left: left,
            top: -(_photo * _photoVisible),
            child: _face(mine, -tilt),
          ),
        );
      } else {
        final b = _bust('hilo', size);
        children.add(
          Positioned(
            left: left,
            top: b.top,
            child: _head('hilo', b.width, -tilt),
          ),
        );
      }
    }
    if (who != AtPeekWho.hilo) {
      final x = who == AtPeekWho.selo
          ? left
          : left + (mine != null ? _photo * .72 : size - 20);
      if (theirs != null) {
        children.add(
          Positioned(
            left: x,
            top: -(_photo * _photoVisible) - 4,
            child: _face(theirs, tilt),
          ),
        );
      } else {
        final b = _bust('selo', size * 1.1, lift: 8);
        children.add(
          Positioned(left: x, top: b.top, child: _head('selo', b.width, tilt)),
        );
      }
    }
    return Positioned.fill(
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: Stack(clipBehavior: Clip.none, children: children),
        ),
      ),
    );
  }
}
