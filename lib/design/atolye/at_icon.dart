import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'at_tokens.dart';

/// The names of the board's own icon set (`assets/atcha/icons/<name>.svg`,
/// exported by `tool/v111/export_atolye_assets.py`). One 1.7 stroke, round
/// caps, drawn slightly off-true; nothing from Material or Phosphor.
abstract final class AtIcons {
  static const String back = 'back';
  static const String bell = 'bell';
  static const String book = 'book';
  static const String bookmark = 'bookmark';
  static const String bulb = 'bulb';
  static const String calendar = 'calendar';
  static const String camera = 'camera';
  static const String capsule = 'capsule';
  static const String cards = 'cards';
  static const String check = 'check';
  static const String chevD = 'chev_d';
  static const String chevR = 'chev_r';
  static const String clock = 'clock';
  static const String close = 'close';
  static const String copy = 'copy';
  static const String edit = 'edit';
  static const String envelope = 'envelope';
  static const String explore = 'explore';
  static const String eye = 'eye';
  static const String filter = 'filter';
  static const String flag = 'flag';
  static const String forward = 'forward';
  static const String gift = 'gift';
  static const String globe = 'globe';
  static const String hand = 'hand';
  static const String heart = 'heart';
  static const String history = 'history';
  static const String home = 'home';
  static const String hourglass = 'hourglass';
  static const String image = 'image';
  static const String info = 'info';
  static const String key = 'key';
  static const String link = 'link';
  static const String map = 'map';
  static const String moon = 'moon';
  static const String more = 'more';
  static const String mug = 'mug';
  static const String plus = 'plus';
  static const String puzzle = 'puzzle';
  static const String quote = 'quote';
  static const String ribbon = 'ribbon';
  static const String search = 'search';
  static const String send = 'send';
  static const String settings = 'settings';
  static const String share = 'share';
  static const String shuffle = 'shuffle';
  static const String smile = 'smile';
  static const String sprout = 'sprout';
  static const String stamp = 'stamp';
  static const String star = 'star';
  static const String sun = 'sun';
  static const String talk = 'talk';
  static const String today = 'today';
  static const String trash = 'trash';
  static const String us = 'us';
  static const String user = 'user';
  static const String wave = 'wave';
}

/// A thread-line icon of the board. Tinted with [color] (the ink of the place
/// it sits on); [blob] lays the organic felt shape of a tab behind it.
class AtIcon extends StatelessWidget {
  const AtIcon(
    this.name, {
    super.key,
    this.size = 24,
    this.color,
    this.blob,
    this.blobColor,
    this.semanticLabel,
  });

  final String name;
  final double size;

  /// The line colour; the canvas ivory when null.
  final Color? color;

  /// A blob key (`a`, `b`, `c`, `d` or `lens`), drawn 1.2 / 1.4 grid units
  /// down and right of the line, in [blobColor].
  final String? blob;
  final Color? blobColor;
  final String? semanticLabel;

  static String _path(String n) => 'assets/atcha/icons/$n.svg';

  @override
  Widget build(BuildContext context) {
    final line = color ?? context.at.ivory;
    final unit = size / 24;
    final child = Stack(
      clipBehavior: Clip.none,
      children: [
        if (blob != null)
          Positioned(
            left: 1.2 * unit,
            top: 1.4 * unit,
            width: size,
            height: size,
            child: SvgPicture.asset(
              _path('blob_$blob'),
              colorFilter: ColorFilter.mode(blobColor ?? line, BlendMode.srcIn),
            ),
          ),
        SvgPicture.asset(
          _path(name),
          width: size,
          height: size,
          colorFilter: ColorFilter.mode(line, BlendMode.srcIn),
        ),
      ],
    );
    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null,
      excludeSemantics: semanticLabel == null,
      child: SizedBox(width: size, height: size, child: child),
    );
  }
}
