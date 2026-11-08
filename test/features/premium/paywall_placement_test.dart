import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Report 5: the paywall opens only from a content intent (a locked pack,
/// a guide, the game limit…) or from Settings/Biz, never on its own: not in
/// onboarding, not on Today, not before the first joint reveal.
void main() {
  test('every way into the paywall is an explicit intent', () {
    const allowed = {
      'explore_family',
      'explore_hero',
      'explore_guide',
      'explore_ideas',
      'explore_ask',
      'explore_topic', 'topic', 'guides', 'date_idea', 'preview',
      'settings', // Ayarlar > Atcha Premium
      'biz', // Biz > Premium entry
      'ideas', // a locked date idea
      'journeys', // a locked journey in the places-and-journeys page
      'custom_question', // asking your own question
      'guide', // a locked guide
      'pack', // a locked pack
      'game_limit', // the free game limit
      'theme', // a locked theme
    };
    final call = RegExp(r"Routes\.premium\(\s*source:\s*'([a-z_]+)'");
    final found = <String, String>{};
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      for (final m in call.allMatches(f.readAsStringSync())) {
        found[m.group(1)!] = f.path;
      }
    }
    expect(found, isNotEmpty, reason: 'the scan must see the paywall calls');
    expect(found.keys.toSet().difference(allowed), isEmpty, reason: '$found');
    for (final path in found.values) {
      expect(path, isNot(contains('onboarding')));
      // Today opens Atcha+ only from a deliberate locked-card / preview tap.
    }
  });

  test('paywall copy has no guilt, urgency or science claims (report 5)', () {
    final forbidden = RegExp(
      r'kaybetme|değer veriyorsan|bitmek üzere|son \d+ saat|acele et|'
      r'%\s?\d|\d+\s?%|terapi|bilimsel olarak|kanıtlanmış|uyum skoru|'
      r'uzman onaylı|mutlu çiftler',
      caseSensitive: false,
    );
    for (final file in ['lib/l10n/app_tr.arb', 'lib/l10n/app_en.arb']) {
      final arb = jsonDecode(File(file).readAsStringSync()) as Map;
      final copy = {
        for (final e in arb.entries)
          if (e.key is String &&
              !(e.key as String).startsWith('@') &&
              RegExp(r'^(premium|paywall|lockedPremium)')
                  .hasMatch(e.key as String))
            e.key: e.value,
      };
      expect(copy, isNotEmpty, reason: file);
      for (final e in copy.entries) {
        expect(
          forbidden.hasMatch('${e.value}'),
          isFalse,
          reason: '$file ${e.key}: ${e.value}',
        );
      }
    }
  });
}
