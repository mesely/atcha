import 'package:flutter/foundation.dart';

import '../../../../design/design.dart';

/// How a month looks as a postcard: the pale hue its card is washed with and
/// the paper-cut object that stands for it on a thumbnail, a year-book tile
/// or a stamp. Fixed per calendar month, so a deck of postcards has variety
/// without ever looking graded.
@immutable
class MonthStyle {
  const MonthStyle(this.object, this.hue);

  /// A name of [AtObjects.names].
  final String object;
  final AtHue hue;
}

const List<MonthStyle> _months = [
  MonthStyle('moon', AtHue.lav), // Ocak
  MonthStyle('letter', AtHue.rose), // Şubat
  MonthStyle('sprout', AtHue.sage), // Mart
  MonthStyle('cake', AtHue.coral), // Nisan
  MonthStyle('camera', AtHue.kraft), // Mayıs
  MonthStyle('flags', AtHue.cini), // Haziran
  MonthStyle('balloons', AtHue.rose), // Temmuz
  MonthStyle('mug', AtHue.saffron), // Ağustos
  MonthStyle('sunset', AtHue.cini), // Eylül
  MonthStyle('balloons', AtHue.nar), // Ekim
  MonthStyle('bell', AtHue.kraft), // Kasım
  MonthStyle('star', AtHue.lav), // Aralık
];

/// The style of the 1-based calendar [month].
MonthStyle monthStyle(int month) => _months[(month - 1) % 12];
