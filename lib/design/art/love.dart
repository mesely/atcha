import 'package:flutter/material.dart';

import '../tokens.dart';

/// Hilo and Selo, touching: the scenes that live in the empty places of the
/// app (docs/design/ATCHA_PAIR_PLACEMENT.md). Every scene is a transparent
/// cut-out with its soft contact shadow, made by tool/v109/art/build_pair.py.
/// Faces never change; clothes follow the concept.
enum AtchaLove {
  // Lying and sitting: they rest on a surface (a perch, a hairline).
  lying('love_lying', 427, 756, rests: true),
  spoon('love_spoon', 424, 756, rests: true),
  stars('love_stars', 464, 756, rests: true),
  blanket('love_blanket', 554, 756, rests: true),
  lap('love_lap', 375, 756, rests: true),
  album('love_album', 685, 756, rests: true),
  picnic('love_picnic', 714, 756, rests: true),
  phones('love_phones', 366, 756, rests: true),
  think('love_think', 376, 756, rests: true),
  backrest('love_backrest', 896, 752, rests: true),
  tickle('love_tickle', 489, 756, rests: true),
  // Standing: they can peek over the edge of a card.
  kitchen('love_kitchen', 481, 676),
  forehead('love_forehead', 290, 676),
  kiss('love_kiss', 311, 676),
  dance('love_dance', 324, 676),
  piggy('love_piggy', 334, 676),
  embrace('love_embrace', 290, 676),
  flags('love_flags', 379, 676),
  lipkiss('love_lipkiss', 321, 676),
  lift('love_lift', 371, 676),
  point('love_point', 529, 676),
  cheers('love_cheers', 335, 676),
  heart('love_heart', 332, 676),
  whisper('love_whisper', 486, 676),
  pinky('love_pinky', 517, 676),
  // 1.1: ten new poses (touch, play, closeness).
  backhug('love_backhug', 317, 676),
  hairstroke('love_hairstroke', 323, 676),
  hairtug('love_hairtug', 345, 676),
  gaze('love_gaze', 310, 676),
  chase('love_chase', 392, 676),
  earwhisper('love_earwhisper', 351, 676),
  earbuds('love_earbuds', 367, 676),
  umbrella('love_umbrella', 337, 676),
  walk('love_walk', 390, 676);

  const AtchaLove(this._file, this.width, this.height, {this.rests = false});

  final String _file;

  /// Pixel size of the shipped cut-out.
  final int width;
  final int height;

  /// Sitting or lying: the scene brings its own ground.
  final bool rests;

  String get asset => 'assets/atcha/cast/$_file.webp';

  double get aspect => width / height;
}

/// Where a scene is placed. Each spot owns a small pool; one scene of it shows
/// per 8-hour block, so the app looks different tonight from this morning and
/// never changes while you use it.
enum LoveSpot {
  /// The Keşfet header: a couple peeking over the recommendation card.
  explore([
    AtchaLove.embrace,
    AtchaLove.forehead,
    AtchaLove.lipkiss,
    AtchaLove.kiss,
    AtchaLove.dance,
    AtchaLove.pinky,
    AtchaLove.backhug,
    AtchaLove.hairstroke,
    AtchaLove.gaze,
    AtchaLove.hairtug,
  ]),

  /// The end of Keşfet: resting, or on their way somewhere together.
  exploreEnd([
    AtchaLove.stars,
    AtchaLove.picnic,
    AtchaLove.walk,
    AtchaLove.lap,
    AtchaLove.umbrella,
    AtchaLove.earbuds,
    AtchaLove.chase,
  ]),

  /// Konuş, above the list: the couple stands on its first row.
  discuss([
    AtchaLove.whisper,
    AtchaLove.point,
    AtchaLove.cheers,
    AtchaLove.lift,
    AtchaLove.lipkiss,
    AtchaLove.forehead,
    AtchaLove.earwhisper,
    AtchaLove.gaze,
  ]),

  /// Konuş, the end of the list and empty threads: curled up.
  discussEnd([AtchaLove.blanket, AtchaLove.phones, AtchaLove.lap]),

  /// Ayarlar, beside the title: the couple that the settings are for.
  settings([
    AtchaLove.pinky,
    AtchaLove.forehead,
    AtchaLove.dance,
    AtchaLove.embrace,
    AtchaLove.kiss,
    AtchaLove.backhug,
    AtchaLove.hairstroke,
  ]),

  /// Ayarlar, half way down: resting.
  settingsEnd([
    AtchaLove.backrest,
    AtchaLove.blanket,
    AtchaLove.picnic,
    AtchaLove.lap,
  ]),

  /// "Bu hafta biz": the week of the two of you, together.
  week([
    AtchaLove.cheers,
    AtchaLove.heart,
    AtchaLove.pinky,
    AtchaLove.embrace,
    AtchaLove.lift,
    AtchaLove.dance,
    AtchaLove.walk,
    AtchaLove.gaze,
  ]),

  /// Over a result the two of you got right (or wrongly, together).
  result([
    AtchaLove.lift,
    AtchaLove.lipkiss,
    AtchaLove.pinky,
    AtchaLove.embrace,
    AtchaLove.kiss,
    AtchaLove.cheers,
    AtchaLove.chase,
    AtchaLove.hairtug,
  ]),

  /// Geçmiş: an album on a lap, sitting on the add-memory card.
  memories([AtchaLove.album, AtchaLove.lap, AtchaLove.picnic]),

  /// Biz: the relationship profile.
  us([
    AtchaLove.embrace,
    AtchaLove.lipkiss,
    AtchaLove.dance,
    AtchaLove.forehead,
    AtchaLove.kiss,
    AtchaLove.piggy,
    AtchaLove.lift,
    AtchaLove.hairstroke,
    AtchaLove.gaze,
    AtchaLove.umbrella,
  ]),

  /// Games and topics.
  play([
    AtchaLove.picnic,
    AtchaLove.stars,
    AtchaLove.phones,
    AtchaLove.piggy,
    AtchaLove.earbuds,
    AtchaLove.chase,
    AtchaLove.hairtug,
  ]),

  /// Empty states, anywhere.
  empty([AtchaLove.blanket, AtchaLove.lying, AtchaLove.phones]),

  /// Bugün: by the time of day (morning kitchen, evening blanket, night
  /// asleep); see [pickLove].
  today([
    AtchaLove.kitchen,
    AtchaLove.picnic,
    AtchaLove.blanket,
    AtchaLove.spoon,
  ]);

  const LoveSpot(this.pool);

  final List<AtchaLove> pool;
}

/// The clock the scenes follow. Tests pin it, so goldens do not change with the
/// 8-hour block they happen to run in.
DateTime Function() loveClock = DateTime.now;

/// The scene for [spot] right now. [now] is injected by tests.
AtchaLove pickLove(LoveSpot spot, DateTime now) {
  final pool = spot.pool;
  if (spot == LoveSpot.today) {
    final h = now.hour;
    return switch (h) {
      >= 5 && < 11 => AtchaLove.kitchen,
      >= 11 && < 17 => AtchaLove.picnic,
      >= 17 && < 22 => AtchaLove.blanket,
      _ => AtchaLove.spoon,
    };
  }
  final hours = now.millisecondsSinceEpoch ~/ Duration.millisecondsPerHour;
  return pool[(hours ~/ 8 + spot.index) % pool.length];
}

/// The scene that fronts a game: its intro page, its rounds and its results.
AtchaLove loveForGame(String? gameTypeId) => switch (gameTypeId) {
  'who_more' => AtchaLove.point,
  'this_or_that' || 'would_you_rather' => AtchaLove.cheers,
  'red_green' => AtchaLove.flags,
  'kac_kalp' => AtchaLove.heart,
  'what_would_you_do' => AtchaLove.whisper,
  'hizli_tur' => AtchaLove.piggy,
  'bizim_quiz' => AtchaLove.album,
  // Tahmin Et, Sırala: heads together over the cards.
  _ => AtchaLove.think,
};

/// One scene, sized by [height] (the width follows). Quiet: no semantics, a
/// repaint boundary of its own, and, when it sits inside a scrolling list,
/// it settles into place as you reach it (see [LoveSettle]).
class LoveFigure extends StatelessWidget {
  const LoveFigure(
    this.love, {
    super.key,
    required this.height,
    this.settle = true,
    this.alignment = Alignment.bottomCenter,
  });

  final AtchaLove love;
  final double height;
  final bool settle;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final image = RepaintBoundary(
      child: SizedBox(
        height: height,
        width: height * love.aspect,
        child: Image.asset(
          love.asset,
          fit: BoxFit.contain,
          alignment: alignment,
          gaplessPlayback: true,
          excludeFromSemantics: true,
        ),
      ),
    );
    return ExcludeSemantics(child: settle ? LoveSettle(child: image) : image);
  }
}

/// The pair arrives with you: while its list scrolls, the figure enters a
/// little low (up to 36 pt), a little stretched (scaleY up to 1.05, anchored
/// at its feet) and a little transparent, and eases to rest as it reaches the
/// middle of the screen. Transform and opacity only; no controller, no ticker,
/// no layout; nothing at all under reduced motion or outside a scrollable.
class LoveSettle extends StatelessWidget {
  const LoveSettle({super.key, required this.child});

  final Widget child;

  /// How far (as a share of the viewport) from the bottom edge the figure is
  /// at rest.
  static const restAt = 0.42;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final scrollable = Scrollable.maybeOf(context);
    if (scrollable == null) return child;
    return _Settling(
      position: scrollable.position,
      scrollable: scrollable,
      child: child,
    );
  }
}

class _Settling extends StatefulWidget {
  const _Settling({
    required this.position,
    required this.scrollable,
    required this.child,
  });

  final ScrollPosition position;
  final ScrollableState scrollable;
  final Widget child;

  @override
  State<_Settling> createState() => _SettlingState();
}

class _SettlingState extends State<_Settling> {
  /// 0 = at the bottom edge of the viewport, 1 = at rest.
  double _t = 1;

  @override
  void initState() {
    super.initState();
    widget.position.addListener(_schedule);
    _schedule();
  }

  @override
  void didUpdateWidget(_Settling old) {
    super.didUpdateWidget(old);
    if (old.position != widget.position) {
      old.position.removeListener(_schedule);
      widget.position.addListener(_schedule);
    }
    // The layout above may have moved without a scroll.
    _schedule();
  }

  @override
  void dispose() {
    widget.position.removeListener(_schedule);
    super.dispose();
  }

  bool _scheduled = false;

  /// A scroll notifies before the viewport lays its children out, so the
  /// figure is measured after the frame, once per frame.
  void _schedule() {
    if (_scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      _update();
    });
  }

  void _update() {
    if (!mounted) return;
    final box = context.findRenderObject();
    final viewport = widget.scrollable.context.findRenderObject();
    if (box is! RenderBox ||
        viewport is! RenderBox ||
        !box.attached ||
        !box.hasSize ||
        !viewport.hasSize) {
      return;
    }
    final top = box.localToGlobal(Offset.zero, ancestor: viewport).dy;
    final center = top + box.size.height / 2;
    final h = viewport.size.height;
    final t = ((h - center) / (h * LoveSettle.restAt)).clamp(0.0, 1.0);
    // The decimals keep a tiny scroll from repainting.
    if ((t - _t).abs() < 0.004) return;
    setState(() => _t = t);
  }

  @override
  Widget build(BuildContext context) {
    final e = Curves.easeOutCubic.transform(_t);
    final lag = 1 - e;
    if (lag < 0.001) return widget.child;
    return Opacity(
      opacity: 0.35 + 0.65 * e,
      child: Transform.translate(
        offset: Offset(0, lag * 36),
        child: Transform(
          alignment: Alignment.bottomCenter,
          transform: Matrix4.diagonal3Values(1, 1 + lag * 0.05, 1),
          child: widget.child,
        ),
      ),
    );
  }
}

/// The scene for [spot] right now, at [height].
class LoveScene extends StatelessWidget {
  const LoveScene(
    this.spot, {
    super.key,
    required this.height,
    this.settle = true,
  });

  final LoveSpot spot;
  final double height;
  final bool settle;

  @override
  Widget build(BuildContext context) =>
      LoveFigure(pickLove(spot, loveClock()), height: height, settle: settle);
}

/// A scene in its own band of the page: centred, with air around it. The
/// scene is picked for [spot] and the hour.
class LoveInterlude extends StatelessWidget {
  const LoveInterlude(
    this.spot, {
    super.key,
    this.now,
    this.tallHeight = 170,
    this.wideHeight = 126,
  });

  final LoveSpot spot;
  final DateTime? now;
  final double tallHeight;
  final double wideHeight;

  @override
  Widget build(BuildContext context) {
    final love = pickLove(spot, now ?? loveClock());
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AtchaSpace.xl),
      child: Center(
        child: LoveFigure(love, height: love.rests ? wideHeight : tallHeight),
      ),
    );
  }
}

/// A scene behind the top edge of [card]: the couple peeks over it (standing
/// scenes, their lower half hidden) or sits on it (lying and sitting scenes
/// rest on the edge). The card is drawn last, so it covers what is behind it.
class LovePerch extends StatelessWidget {
  const LovePerch({
    super.key,
    required this.love,
    required this.card,
    this.height = 190,
    this.peek = 0.5,
    this.end = AtchaSpace.lg,
  });

  final AtchaLove love;
  final Widget card;

  /// Height of the whole scene.
  final double height;

  /// For a standing scene, the share of its height that shows above the card.
  final double peek;

  /// Distance from the card's trailing edge.
  final double end;

  @override
  Widget build(BuildContext context) {
    // How much of the scene stands above the card.
    final above = love.rests ? height - 6 : height * peek;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Behind: the card is drawn after it and covers what overlaps.
        PositionedDirectional(
          top: 0,
          end: end,
          child: LoveFigure(
            love,
            height: height,
            alignment: love.rests
                ? Alignment.bottomCenter
                : Alignment.topCenter,
          ),
        ),
        Padding(
          padding: EdgeInsets.only(top: above),
          child: card,
        ),
      ],
    );
  }
}

/// Words (or nothing) on one side and the couple on the other, standing on the
/// band's bottom edge: the heading of a result, the top of Konuş. A resting
/// scene is drawn a little smaller so it keeps the band's rhythm.
class LoveBand extends StatelessWidget {
  const LoveBand({
    super.key,
    required this.love,
    this.child,
    this.height = 132,
  });

  final AtchaLove love;

  /// The words beside the couple, resting on the same bottom edge.
  final Widget? child;
  final double height;

  @override
  Widget build(BuildContext context) {
    final figure = LoveFigure(
      love,
      height: love.rests ? height * 0.78 : height,
    );
    if (child == null) {
      return Align(alignment: AlignmentDirectional.centerEnd, child: figure);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: child!),
        const SizedBox(width: AtchaSpace.md),
        figure,
      ],
    );
  }
}
