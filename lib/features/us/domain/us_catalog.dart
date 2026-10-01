import 'package:flutter/foundation.dart';

import '../../question/domain/activity_item.dart';

/// Display names the timeline needs: content pack and game type titles,
/// read once from `content_packs` and `game_types`.
@immutable
class UsCatalog {
  const UsCatalog({this.packs = const {}, this.gameTypes = const {}});

  factory UsCatalog.fromJson(Map<String, Object?> json) => UsCatalog(
    packs: _titles(json['packs']),
    gameTypes: _titles(json['game_types']),
  );

  /// Builds from `select id, title` rows of both tables.
  factory UsCatalog.fromRows({
    required List<Object?> packs,
    required List<Object?> gameTypes,
  }) => UsCatalog(packs: _rows(packs), gameTypes: _rows(gameTypes));

  static const empty = UsCatalog();

  final Map<String, LocalizedText> packs;
  final Map<String, LocalizedText> gameTypes;

  bool get isEmpty => packs.isEmpty && gameTypes.isEmpty;

  Map<String, Object?> toJson() => {
    'packs': {for (final e in packs.entries) e.key: e.value.values},
    'game_types': {for (final e in gameTypes.entries) e.key: e.value.values},
  };
}

Map<String, LocalizedText> _titles(Object? json) => {
  if (json is Map)
    for (final e in json.entries) '${e.key}': LocalizedText.fromJson(e.value),
};

Map<String, LocalizedText> _rows(List<Object?> rows) => {
  for (final row in rows)
    if (row is Map && row['id'] is String)
      row['id']! as String: LocalizedText.fromJson(row['title']),
};
