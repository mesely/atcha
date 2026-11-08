import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'explore_time.dart';
import 'pack_catalog.dart';

/// How far a couple has come in one topic: the stages of a bond, named for
/// what attachment research says builds one: curiosity about each other, then
/// closeness, trust, a secure base, a deep bond. A stage is reached by
/// answering questions of the topic together (both answered, then opened).
enum BondStage {
  curiosity,
  closeness,
  trust,
  secureBase,
  deepBond;

  BondStage? get next => index + 1 < values.length ? values[index + 1] : null;
}

/// Where a couple stands in one topic.
@immutable
class TopicBond {
  const TopicBond({required this.together, required this.total});

  /// Questions of the topic answered together.
  final int together;

  /// Game questions the topic holds (a small topic needs fewer to be finished).
  final int total;

  /// Questions answered together at which each stage begins. A big topic asks
  /// for 6, 16, 32 and 60; a small one scales down (never fewer than two more
  /// per stage), so every topic can be finished.
  static List<int> thresholdsFor(int total) {
    const base = [0, 6, 16, 32, 60];
    const share = [0.0, 0.08, 0.2, 0.4, 0.7];
    final out = <int>[0];
    for (var i = 1; i < base.length; i++) {
      final scaled = (total * share[i]).round();
      out.add(math.min(base[i], math.max(scaled, out.last + 2)));
    }
    return out;
  }

  List<int> get thresholds => thresholdsFor(total);

  BondStage get stage {
    final t = thresholds;
    var s = 0;
    for (var i = 0; i < t.length; i++) {
      if (together >= t[i]) s = i;
    }
    return BondStage.values[s];
  }

  BondStage? get nextStage => stage.next;

  /// Questions to the next stage; 0 at the deepest.
  int get remaining {
    final n = nextStage;
    return n == null ? 0 : thresholds[n.index] - together;
  }

  /// 0..1 inside the current stage (1 at the deepest).
  double get progress {
    final n = nextStage;
    if (n == null) return 1;
    final from = thresholds[stage.index];
    final to = thresholds[n.index];
    return ((together - from) / (to - from)).clamp(0.0, 1.0);
  }

  bool get started => together > 0;
}

/// A topic and a game to play in it, with the stage the couple is in.
@immutable
class BondSuggestion {
  const BondSuggestion({
    required this.pack,
    required this.game,
    required this.bond,
    this.fitsTime = false,
  });

  final ThemePack pack;
  final ThemeGame game;
  final TopicBond bond;

  /// The round was chosen to fit the time the couple said they have (it
  /// would not have been picked otherwise): "Neden bu?" says so.
  final bool fitsTime;

  /// How long the round takes, about.
  int get minutes => roundMinutes(game.mode, game.roundSize);
}

/// Topics that lead naturally to each other: after a round in one, these
/// follow first.
const bondKin = <String, List<String>>{
  'romantik': ['yakinlik', 'flortoz', 'takdir_minnet', 'anilar'],
  'flortoz': ['romantik', 'yakinlik', 'arzu'],
  'yakinlik': ['romantik', 'arzu', 'flortoz', 'cesur_gece'],
  'arzu': ['yakinlik', 'cesur_gece', 'flortoz'],
  'cesur_gece': ['arzu', 'yakinlik'],
  'derin': ['iletisim', 'onarim_baglanma', 'sinirlar', 'takdir_minnet'],
  'iletisim': ['derin', 'onarim_baglanma', 'sinirlar'],
  'onarim_baglanma': ['iletisim', 'derin', 'takdir_minnet', 'yanimda'],
  'gelecek': ['kariyer', 'para', 'evlilik', 'birlikte_yasam', 'dugun_nisan'],
  'para': ['para_hayat', 'gelecek', 'kariyer'],
  'para_hayat': ['para', 'birlikte_yasam'],
  'kariyer': ['gelecek', 'para'],
  'evlilik': ['dugun_nisan', 'gelecek', 'aile', 'kayin_aile'],
  'aile': ['kayin_aile', 'evlilik', 'gelenek_degerler'],
  'kayin_aile': ['aile', 'evlilik'],
  'eglenceli': ['bizim_evde', 'sosyal_hayat', 'anilar'],
  'bizim_evde': ['birlikte_yasam', 'eglenceli'],
  'birlikte_yasam': ['bizim_evde', 'para_hayat'],
  'anilar': ['romantik', 'takdir_minnet', 'eglenceli'],
  'uzak_mesafe': ['iletisim', 'romantik'],
  'sosyal_hayat': ['eglenceli', 'aile'],
  'sinirlar': ['kiskanclik', 'derin', 'iletisim'],
  'kiskanclik': ['sinirlar', 'derin'],
  'takdir_minnet': ['romantik', 'iyi_haber'],
  'iyi_haber': ['takdir_minnet', 'eglenceli'],
  'yanimda': ['iletisim', 'onarim_baglanma', 'takdir_minnet'],
  'dugun_nisan': ['evlilik', 'gelenek_degerler'],
  'gelenek_degerler': ['aile', 'dugun_nisan'],
};

/// A steady pseudo-random number in 0..1 for [seed]: the same suggestion
/// holds for a while, then moves on.
double _spread(String seed) {
  var h = 0x811C9DC5;
  for (final u in seed.codeUnits) {
    h = ((h ^ u) * 0x01000193) & 0x7FFFFFFF;
  }
  return (h % 10007) / 10007;
}

/// What to play next. A random topic, steadily (one choice per 8 hours, or
/// per [nudge]), weighted toward topics you have begun and that are close to
/// their next stage; never a locked topic, never [excluding]. With [after]
/// (the topic just played) its kin come first, so one round leads to the
/// next. Null when nothing is playable.
///
/// With a [time] only rounds that fit it are played; when no topic has one
/// the suggestion is made as if no time was said (a suggestion never goes
/// missing for lack of a fitting round).
BondSuggestion? suggestBond({
  required List<ThemePack> packs,
  required Map<String, int> together,
  required DateTime now,
  String? after,
  String? excluding,
  int nudge = 0,
  ExploreTime? time,
}) {
  final timed = time == null
      ? null
      : _suggest(
          packs: packs,
          together: together,
          now: now,
          after: after,
          excluding: excluding,
          nudge: nudge,
          time: time,
        );
  return timed ??
      _suggest(
        packs: packs,
        together: together,
        now: now,
        after: after,
        excluding: excluding,
        nudge: nudge,
      );
}

BondSuggestion? _suggest({
  required List<ThemePack> packs,
  required Map<String, int> together,
  required DateTime now,
  required String? after,
  required String? excluding,
  required int nudge,
  ExploreTime? time,
}) {
  bool playable(ThemeGame g) =>
      g.fullRound &&
      (time == null || time.fits(roundMinutes(g.mode, g.roundSize)));
  final open = [
    for (final p in packs)
      if (!p.locked && p.id != excluding && p.games.any(playable)) p,
  ];
  if (open.isEmpty) return null;
  final kin = after == null ? const <String>[] : (bondKin[after] ?? const []);
  var pool = [
    for (final p in open)
      if (kin.contains(p.id)) p,
  ];
  if (pool.isEmpty) pool = open;
  final block = now.millisecondsSinceEpoch ~/ Duration.millisecondsPerHour ~/ 8;
  ThemePack? best;
  var bestScore = -1.0;
  for (final p in pool) {
    final bond = TopicBond(
      together: together[p.id] ?? 0,
      total: p.questionCount,
    );
    var weight = 1.0;
    if (bond.started) weight += 1;
    if (bond.nextStage != null && bond.remaining <= 6) weight += 2;
    if (bond.nextStage == null) weight -= 0.7;
    final score = weight * (0.5 + _spread('$block:$nudge:${p.id}'));
    if (score > bestScore) {
      bestScore = score;
      best = p;
    }
  }
  final pack = best!;
  final games = [
    for (final g in pack.games)
      if (playable(g)) g,
  ];
  final game =
      games[(_spread('g:$block:$nudge:${pack.id}') * games.length).floor() %
          games.length];
  return BondSuggestion(
    pack: pack,
    game: game,
    bond: TopicBond(
      together: together[pack.id] ?? 0,
      total: pack.questionCount,
    ),
    fitsTime: time != null,
  );
}
