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

/// Two tones closer than this read alike; the order is left as it is.
const _alike = .15;

/// Fills grid rows so a dark artwork sits beside a light one and the
/// columns stay even, keeping the catalog order as far as it can: a row
/// only borrows its partner from the next few items, and inside a row the
/// heavier artwork goes to the column that is lightest so far.
class ToneBalancer<T> {
  ToneBalancer(this.tone, {this.columns = 2})
    : _sums = List<double>.filled(columns, 0);

  final double Function(T) tone;
  final int columns;
  final List<double> _sums;

  /// Removes up to [count] items from the front of [rest] and returns them
  /// in column order.
  List<T> take(List<T> rest, [int? count]) {
    final n = count ?? columns;
    final row = <T>[rest.removeAt(0)];
    while (row.length < n && rest.isNotEmpty) {
      final mean = row.map(tone).reduce((a, b) => a + b) / row.length;
      var pick = 0;
      var gap = (tone(rest.first) - mean).abs();
      for (var i = 1; i < rest.length && i < 3; i++) {
        final g = (tone(rest[i]) - mean).abs();
        if (g > gap + _alike) (pick, gap) = (i, g);
      }
      row.add(rest.removeAt(pick));
    }
    final free = [for (var c = 0; c < row.length; c++) c];
    final placed = List<T?>.filled(row.length, null);
    for (final item in [...row]..sort((a, b) => tone(b).compareTo(tone(a)))) {
      free.sort((a, b) {
        final d = _sums[a].compareTo(_sums[b]);
        return d != 0 ? d : a.compareTo(b);
      });
      final c = free.removeAt(0);
      placed[c] = item;
      _sums[c] += tone(item);
    }
    return [for (final p in placed) p as T];
  }
}

/// [items] reordered for a row-major grid of [columns] (see [ToneBalancer]).
List<T> balancedOrder<T>(
  List<T> items,
  double Function(T) tone, {
  int columns = 2,
}) {
  if (columns < 2) return items;
  final rest = [...items];
  final balancer = ToneBalancer<T>(tone, columns: columns);
  return [for (; rest.isNotEmpty;) ...balancer.take(rest)];
}
