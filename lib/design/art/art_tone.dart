import '../../features/dates/domain/date_idea.dart';
import '../tokens.dart';
import 'art_tone_data.g.dart';
import 'catalog_art.dart';

/// How heavy an artwork reads in the current theme: 0 light, 1 dark.
/// Measured from the accepted originals (tool/assets/art_tones.py).
double _tone(String key, AtchaThemeVariant variant) =>
    artTones['${key}_${variant == AtchaThemeVariant.red ? 'red' : 'sun'}'] ??
    .5;

double topicTone(String id, AtchaThemeVariant variant) =>
    uniquePrimaryCells.containsKey('topic:$id')
    ? _tone('topic:$id', variant)
    : _tone('visual:${topicVisual(id).name}', variant);

double dateIdeaTone(DateIdea idea, AtchaThemeVariant variant) {
  final visual = dateVisual(idea);
  return _tone(datePrimaryIdentity(visual) ?? 'visual:${visual.name}', variant);
}

double guideTone(String id, AtchaThemeVariant variant) =>
    _tone('guide:$id', variant);

/// Below this spread a list reads as one tone and keeps its order.
const _alike = .08;

/// Arranges [items] for a row-major grid of [columns] so heavy (dark) and
/// light artworks sit diagonally from each other, like a checkerboard, and
/// whichever tone is rarer is spread evenly over the whole list instead of
/// gathering at one end. Each tone keeps its catalog order. "Heavy" and
/// "light" are relative to the list (the midpoint of its lightest and
/// darkest art), so a theme whose art is all fairly light still balances
/// its white backgrounds against its coloured ones. [heavyFirst] cells at
/// the very start take heavy art while there is any (a page's first screen).
List<T> balancedOrder<T>(
  List<T> items,
  double Function(T) tone, {
  int columns = 2,
  int heavyFirst = 0,
}) {
  if (items.length < 2) return items;
  final tones = [for (final i in items) tone(i)];
  final lo = tones.reduce((a, b) => a < b ? a : b);
  final hi = tones.reduce((a, b) => a > b ? a : b);
  if (hi - lo < _alike) return items;
  final mid = (lo + hi) / 2;
  final heavy = [
    for (final i in items)
      if (tone(i) > mid) i,
  ];
  final light = [
    for (final i in items)
      if (tone(i) <= mid) i,
  ];
  final n = items.length;
  final cols = columns < 1 ? 1 : columns;
  // Cells that prefer the rarer tone: the checkerboard's other colour
  // (on one column, every other row).
  bool odd(int k) => cols == 1 ? k.isOdd : ((k ~/ cols) + (k % cols)).isOdd;
  final rareIsLight = light.length <= heavy.length;
  final rare = rareIsLight ? light : heavy;
  final common = rareIsLight ? heavy : light;
  final preferred = [
    for (var k = 0; k < n; k++)
      if (odd(k) && (!rareIsLight || k >= heavyFirst)) k,
  ];
  final rareCells = <int>{};
  if (rare.isNotEmpty && preferred.isNotEmpty) {
    final step = preferred.length / rare.length;
    for (var i = 0; i < rare.length && i < preferred.length; i++) {
      rareCells.add(
        preferred[(i * step + step / 2).floor().clamp(0, preferred.length - 1)],
      );
    }
  }
  // Any rare items left (more rare items than preferred cells) go after
  // the heavy start, as late as possible.
  for (var k = n - 1; rareCells.length < rare.length && k >= 0; k--) {
    if (rareIsLight && k < heavyFirst) break;
    rareCells.add(k);
  }
  final out = <T>[];
  var r = 0, c = 0;
  for (var k = 0; k < n; k++) {
    final wantRare = rareCells.contains(k);
    if ((wantRare && r < rare.length) || c >= common.length) {
      out.add(rare[r++]);
    } else {
      out.add(common[c++]);
    }
  }
  return out;
}

/// GMT+3, Mediterranean climate: 0 when [idea] suits [day]'s season, 1 when
/// it suits any season, 2 when it belongs to another one (never hidden,
/// only later in the list).
int dateSeasonRank(DateIdea idea, DateTime day) {
  final m = day.month;
  final season = switch (m) {
    12 || 1 || 2 => 'kis',
    3 || 4 || 5 => 'ilkbahar',
    6 || 7 || 8 => 'yaz',
    _ => 'sonbahar',
  };
  final fits = switch (dateVisual(idea)) {
    CatalogVisual.beach => {'yaz'},
    CatalogVisual.picnic => {'ilkbahar', 'yaz'},
    CatalogVisual.bicycle ||
    CatalogVisual.walk => {'ilkbahar', 'yaz', 'sonbahar'},
    CatalogVisual.hiking => {'ilkbahar', 'sonbahar'},
    CatalogVisual.evening || CatalogVisual.rest => {'sonbahar', 'kis'},
    _ => null,
  };
  if (fits == null) return 1;
  return fits.contains(season) ? 0 : 2;
}
