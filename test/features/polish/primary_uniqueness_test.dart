import 'dart:convert';
import 'dart:io';

import 'package:atcha/design/art/art.dart';
import 'package:flutter_test/flutter_test.dart';

Set<String> seedIds(String table) {
  final seed = File('supabase/seed.sql').readAsStringSync();
  final out = <String>{};
  for (final block in RegExp(
    'insert into public\\.$table .*?on conflict',
    dotAll: true,
  ).allMatches(seed)) {
    out.addAll(
      RegExp(
        r"^\s*\('([^']+)'",
        multiLine: true,
      ).allMatches(block.group(0)!).map((m) => m.group(1)!),
    );
  }
  return out;
}

String identity(String key) {
  final cell = uniquePrimaryCells[key];
  if (cell != null) return 'unique:${cell.$1}/${cell.$2}';
  if (key.startsWith('topic:')) {
    return 'legacy:${topicVisual(key.substring(6)).name}';
  }
  throw StateError('Missing primary mapping: $key');
}

void main() {
  test('actual seed topics and journeys have distinct primary cells and both accepted themes', () {
    final topics = seedIds('content_packs');
    final guides = seedIds('guides');
    expect(topics.length, 25);
    expect(guides.length, 44);
    final keys = [
      ...topics.map((id) => 'topic:$id'),
      ...guides.map((id) => 'guide:$id'),
    ];
    expect(keys.map(identity).toSet().length, keys.length);
    for (final id in guides) {
      expect(uniquePrimaryCells.containsKey('guide:$id'), isTrue, reason: id);
    }
    final log = jsonDecode(
      File('tool/assets/unique_primary_v19.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final accepted = (log['accepted'] as Map<String, dynamic>).map(
      (key, value) => MapEntry(key, value as Map<String, dynamic>),
    );
    expect(accepted.length, 20);
    expect(
      (log['concepts'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map((e) => e['key'])
          .toSet(),
      uniquePrimaryCells.keys.toSet(),
    );
    for (final entry in accepted.values) {
      expect(entry['inspected'], isTrue);
      expect(File(entry['file'] as String).existsSync(), isTrue);
    }
    expect(accepted.values.map((e) => e['sha256']).toSet().length, 20);
    expect(
      File('assets/atcha/catalog/conversation_red.webp').existsSync(),
      isTrue,
    );
    expect(
      File('assets/atcha/catalog/conversation_sun.webp').existsSync(),
      isTrue,
    );
  });
  test('date theatre has its own primary artwork, not the museum fallback', () {
    expect(datePrimaryIdentity(CatalogVisual.theatre), 'date:theatre');
    expect(datePrimaryIdentity(CatalogVisual.play), 'date:game');
    final dates = uniquePrimaryCells.entries
        .where((e) => e.key.startsWith('date:'))
        .map((e) => e.value)
        .toSet();
    final topicsAndGuides = uniquePrimaryCells.entries
        .where((e) => !e.key.startsWith('date:'))
        .map((e) => e.value)
        .toSet();
    expect(dates.length, 6);
    expect(dates.intersection(topicsAndGuides), isEmpty);
  });
}
