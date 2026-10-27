import 'package:flutter/material.dart';

import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../domain/guide.dart';

/// A pair scene (a cut-out of Hilo and Selo) at [height], pre-sized to what
/// the screen can show. Never takes part in hit testing or semantics.
class JourneyScene extends StatelessWidget {
  const JourneyScene(this.love, {super.key, required this.height});

  final AtchaLove love;
  final double height;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Image.asset(
          love.asset,
          height: height,
          width: height * love.aspect,
          cacheHeight: (height * dpr).ceil(),
          fit: BoxFit.contain,
          gaplessPlayback: true,
        ),
      ),
    );
  }
}

/// The scene a journey stands in (the pair, by what it is about): the same one
/// every time for the same kind of journey.
AtchaLove journeyScene(GuideCategory c) => switch (c) {
  GuideCategory.appreciation => AtchaLove.hairstroke,
  GuideCategory.ritual => AtchaLove.stars,
  GuideCategory.conversation => AtchaLove.backrest,
  GuideCategory.communication => AtchaLove.earwhisper,
  GuideCategory.trust => AtchaLove.forehead,
  GuideCategory.repair => AtchaLove.embrace,
};

/// The unique cover of a journey, rounded to sit inside a paper.
class JourneyCover extends StatelessWidget {
  const JourneyCover({
    super.key,
    required this.guideId,
    required this.category,
    required this.art,
    this.height = 150,
    this.radius = 16,
  });

  final String guideId;
  final GuideCategory category;
  final String? art;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: GuideArt(guideId, category, art, maxHeight: height),
    ),
  );
}

/// A calm note when there is nothing to open here, or something went wrong: a
/// scene of the pair, a serif title (an accent word between `<i>` marks), a
/// line, and one button. Never an alarm.
class JourneyNote extends StatelessWidget {
  const JourneyNote({
    super.key,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.love = AtchaLove.blanket,
    this.height = 130,
  });

  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final AtchaLove love;
  final double height;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 32),
        Center(child: JourneyScene(love, height: height)),
        const SizedBox(height: 24),
        Semantics(
          header: true,
          liveRegion: true,
          child: Text.rich(
            atRich(
              title,
              AtType.h2.copyWith(
                color: at.ivory,
                fontSize: 27,
                height: 33 / 27,
              ),
            ),
            textAlign: TextAlign.center,
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        if (message != null) ...[
          const SizedBox(height: 12),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300),
              child: Text(
                message!,
                textAlign: TextAlign.center,
                style: AtType.small.copyWith(color: at.ivory2),
              ),
            ),
          ),
        ],
        if (actionLabel != null) ...[
          const SizedBox(height: 24),
          Center(
            child: AtButton(
              label: actionLabel!,
              onPressed: onAction,
              kind: AtButtonKind.canvas,
              expand: false,
              small: true,
            ),
          ),
        ],
      ],
    );
  }
}

/// One of the two as a round picture (your photo or your partner's) with a
/// ring in the colour of the ground it sits on; without a photo, the first
/// letter of the name on the person's tone.
class JourneyFace extends StatelessWidget {
  const JourneyFace({
    super.key,
    required this.name,
    required this.hue,
    this.image,
    this.size = 30,
    this.onPaper = false,
  });

  final String name;
  final AtHue hue;
  final ImageProvider? image;
  final double size;
  final bool onPaper;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final tone = at.hue(hue);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: tone.ink,
          border: Border.all(color: onPaper ? at.paper : at.wine1, width: 2),
          image: image == null
              ? null
              : DecorationImage(image: image!, fit: BoxFit.cover),
        ),
        child: image == null
            ? Text(
                Avatar.initialsOf(name),
                style: AtType.cap.copyWith(
                  color: const Color(0xFF2B0B17),
                  fontWeight: FontWeight.w700,
                  fontSize: size * .42,
                  height: 1,
                ),
              )
            : null,
      ),
    );
  }
}
