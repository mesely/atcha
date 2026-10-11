import 'package:flutter/foundation.dart';

import '../../question/domain/activity_item.dart';

/// A game family a theme can be played with (`pack_catalog` → games).
@immutable
class ThemeGame {
  const ThemeGame({
    required this.id,
    required this.title,
    required this.mode,
    required this.roundSize,
    required this.questionCount,
    required this.fullRound,
  });

  factory ThemeGame.fromJson(Map<String, Object?> json) => ThemeGame(
    id: json['id']! as String,
    title: LocalizedText.fromJson(json['title']),
    mode: switch (CompareMode.parse(json['mode'])) {
      CompareMode.predict => CompareMode.match,
      final mode => mode,
    },
    roundSize: (json['round_size'] as num?)?.toInt() ?? 5,
    questionCount: (json['question_count'] as num?)?.toInt() ?? 0,
    fullRound: json['full_round'] == true,
  );

  final String id;
  final LocalizedText title;
  final CompareMode mode;
  final int roundSize;
  final int questionCount;

  /// Enough questions for a whole round (a shorter round still works).
  final bool fullRound;
}

/// A theme (content pack) for "pick a theme → pick a game". Counts only:
/// question bodies stay on the server, premium themes show as [locked].
@immutable
class ThemePack {
  const ThemePack({
    required this.id,
    required this.title,
    required this.description,
    required this.tone,
    required this.isPremium,
    required this.locked,
    required this.questionCount,
    required this.guideCount,
    required this.games,
    this.art,
  });

  factory ThemePack.fromJson(Map<String, Object?> json) => ThemePack(
    id: json['id']! as String,
    title: LocalizedText.fromJson(json['title']),
    description: LocalizedText.fromJson(json['description']),
    tone: Tone.parse(json['tone']),
    isPremium: json['is_premium'] == true,
    locked: json['locked'] == true,
    art: json['art'] as String?,
    questionCount: (json['question_count'] as num?)?.toInt() ?? 0,
    guideCount: (json['guide_count'] as num?)?.toInt() ?? 0,
    games: [
      for (final g in (json['games'] as List?) ?? const [])
        if (g is Map) ThemeGame.fromJson(g.cast<String, Object?>()),
    ],
  );

  final String id;
  final LocalizedText title;
  final LocalizedText description;
  final Tone tone;
  final bool isPremium;
  final bool locked;

  /// A key from the shared art vocabulary.
  final String? art;

  /// Game questions in this theme.
  final int questionCount;

  /// Guides filed under this theme.
  final int guideCount;

  /// Game families with at least one question in this theme.
  final List<ThemeGame> games;

  ThemeGame? game(String id) {
    for (final g in games) {
      if (g.id == id) return g;
    }
    return null;
  }
}

/// Themes this couple can browse (`pack_catalog`). Flirty themes appear only
/// once both partners opted in; the daily-only pool is left out.
@immutable
class PackCatalog {
  const PackCatalog({required this.isPremium, required this.packs});

  factory PackCatalog.fromJson(Map<String, Object?> json) => PackCatalog(
    isPremium: json['is_premium'] == true,
    packs: [
      for (final p in (json['packs'] as List?) ?? const [])
        if (p is Map &&
            ((p['question_count'] as num? ?? 0) > 0 ||
                (p['guide_count'] as num? ?? 0) > 0))
          ThemePack.fromJson(p.cast<String, Object?>()),
    ],
  );

  static const empty = PackCatalog(isPremium: false, packs: []);

  final bool isPremium;
  final List<ThemePack> packs;

  ThemePack? pack(String id) {
    for (final p in packs) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Themes this couple can open now.
  List<ThemePack> get open => [
    for (final p in packs)
      if (!p.locked) p,
  ];
}
