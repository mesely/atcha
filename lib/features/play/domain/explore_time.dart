import '../../question/domain/activity_item.dart';

/// "Bu akşam ne kadar vaktiniz var?": the four answers of Keşfet's time chips
/// (the board's `2 dk · 10 dk · 30 dk · Bir akşam`).
///
/// A choice does not hide the app; it orders it. What fits the time comes
/// first (the longest of it, so the time is well used), what does not fit
/// follows, shortest first, and only when too little fits to fill a shelf.
enum ExploreTime {
  quick(2),
  short(10),
  half(30),
  evening(null);

  const ExploreTime(this.minutes);

  /// The minutes this choice stands for; null: the whole evening.
  final int? minutes;

  /// Whether an item of [minutes] (null: it does not say) fits. The evening
  /// takes everything; an item of unknown length fits only the half hour.
  bool fits(int? minutes) {
    final budget = this.minutes;
    if (budget == null) return true;
    if (minutes == null) return this == half;
    return minutes <= budget;
  }

  /// The chip that is on when Keşfet opens.
  static const defaultChoice = short;
}

/// The minutes of a round of [roundSize] questions: a quick pick of two
/// sides takes about 36 seconds a question in the "Eşleşme" family and 24 in
/// the "Hangimiz" one (the catalogue carries the size of a round, not its
/// minutes; five questions read "3 dk" and "2 dk").
int roundMinutes(CompareMode mode, int roundSize) {
  final seconds = mode == CompareMode.who ? 24 : 36;
  final minutes = (roundSize * seconds / 60).round();
  return minutes < 1 ? 1 : minutes;
}

/// [items] ordered for [time]: the ones that fit first (longest first), the
/// rest after them (shortest first). When [fill] or more fit, the rest are
/// left out, so the choice reads as a choice; with fewer, the nearest
/// ones fill the shelf rather than leave it bare. Items with unknown minutes
/// keep their given order at the end of their group.
List<T> orderForTime<T>(
  List<T> items,
  ExploreTime time,
  int? Function(T) minutesOf, {
  int fill = 3,
  int? limit,
}) {
  final indexed = [for (final (i, v) in items.indexed) (i, v)];
  int byMinutes((int, T) a, (int, T) b, {required bool longestFirst}) {
    final ma = minutesOf(a.$2);
    final mb = minutesOf(b.$2);
    if (ma == null && mb == null) return a.$1.compareTo(b.$1);
    if (ma == null) return 1;
    if (mb == null) return -1;
    final c = longestFirst ? mb.compareTo(ma) : ma.compareTo(mb);
    return c != 0 ? c : a.$1.compareTo(b.$1);
  }

  final fit = [
    for (final e in indexed)
      if (time.fits(minutesOf(e.$2))) e,
  ]..sort((a, b) => byMinutes(a, b, longestFirst: true));
  final rest = [
    for (final e in indexed)
      if (!time.fits(minutesOf(e.$2))) e,
  ]..sort((a, b) => byMinutes(a, b, longestFirst: false));
  final out = [
    for (final e in fit) e.$2,
    if (fit.length < fill)
      for (final e in rest.take(fill - fit.length)) e.$2,
  ];
  return limit == null ? out : out.take(limit).toList();
}
