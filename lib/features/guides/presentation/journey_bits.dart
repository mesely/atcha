import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../play/presentation/hub/atolye_looks.dart';
import '../domain/guide.dart';

/// Leaves a journey for where it was opened. Reached from a link or a
/// notification there is nothing under it: then Bugün for the day's journey
/// ([today]), else Birlikte's journeys.
void leaveJourney(BuildContext context, {bool today = false}) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(today ? Routes.today : Routes.togetherPlaces);
  }
}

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

/// Catalogue text set with Turkish typographic quotes: each pair of straight
/// `"` becomes “…”, so a quoted word reads as print, not as typing.
String curlyQuotes(String text) {
  if (!text.contains('"')) return text;
  var open = true;
  final out = StringBuffer();
  for (final ch in text.split('')) {
    if (ch == '"') {
      out.write(open ? '\u201C' : '\u201D');
      open = !open;
    } else {
      out.write(ch);
    }
  }
  return out.toString();
}

/// The paper-cut object each art key (`is_art_key` on the server) draws as.
const Map<String, String> _artObjects = {
  'coffee': 'mug',
  'tea': 'mug',
  'breakfast': 'mug',
  'cooking': 'mug',
  'pizza': 'mug',
  'dessert': 'cake',
  'gift': 'cake',
  'wine': 'sunset',
  'picnic': 'sunset',
  'sunset': 'sunset',
  'beach': 'sunset',
  'stars': 'star',
  'candle': 'star',
  'sparkles': 'star',
  'moon': 'moon',
  'tent': 'moon',
  'forest': 'tree',
  'book': 'tree',
  'plant': 'sprout',
  'flower': 'sprout',
  'mountain': 'flags',
  'map': 'flags',
  'sport': 'flags',
  'bike': 'flags',
  'walk': 'flags',
  'car': 'flags',
  'train': 'bell',
  'museum': 'camera',
  'camera': 'camera',
  'theatre': 'clapper',
  'film': 'clapper',
  'palette': 'clapper',
  'music': 'headphones',
  'videocall': 'headphones',
  'dance': 'ring',
  'letter': 'letter',
  'boardgame': 'cards',
  'puzzle': 'cards',
  'bath': 'mend',
  'home': 'key',
  'market': 'piggy',
  'balloon': 'balloons',
};

/// A journey's paper-cut object and hue: the hue of its kind, the object its
/// own [art] names (an object, or an art key drawn as one), else its kind's.
(String, AtHue) journeyObject(GuideCategory category, String art) {
  final (object, hue) = journeyLook(category);
  if (AtObjects.names.contains(art)) return (art, hue);
  return (_artObjects[art] ?? object, hue);
}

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

/// Centred text whose lines are as even as they can be at the same line
/// count (CSS `text-wrap: balance`): the narrowest width that still takes as
/// few lines as the full width, so the last line never holds a lone word.
class BalancedText extends StatelessWidget {
  const BalancedText(this.text, {super.key, required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    return LayoutBuilder(
      builder: (context, c) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: style),
          textAlign: TextAlign.center,
          textDirection: direction,
          textScaler: scaler,
        );
        int lines(double w) {
          painter.layout(maxWidth: w);
          return painter.computeLineMetrics().length;
        }

        var width = c.maxWidth;
        if (width.isFinite) {
          final target = lines(width);
          if (target > 1) {
            var lo = width / 2;
            var hi = width;
            while (hi - lo > 1) {
              final mid = (lo + hi) / 2;
              if (lines(mid) <= target) {
                hi = mid;
              } else {
                lo = mid;
              }
            }
            width = hi.ceilToDouble();
          }
        }
        painter.dispose();
        return Center(
          child: SizedBox(
            width: width.isFinite ? width : null,
            child: Text(text, textAlign: TextAlign.center, style: style),
          ),
        );
      },
    );
  }
}
