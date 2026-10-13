import 'dart:io';

import 'package:atcha/features/home_widget/widget_snapshot.dart';
import 'package:atcha/l10n/generated/app_localizations.dart';
import 'package:atcha/l10n/locale_registry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Tokens the native widgets fill in; anything else in braces is a bug.
  const tokens = {'{a}', '{g}', '{s}', '{d}', '{n}', '{name}', '{action}'};

  for (final locale in atchaLocales) {
    test('${locale.code}: every widget word is there, tokens intact', () {
      final labels = widgetLabels(
        lookupAppLocalizations(locale.locale),
        days: 412,
      );
      for (final entry in labels.entries) {
        expect(entry.value.trim(), isNotEmpty, reason: entry.key);
        final braces = RegExp(r'\{[^}]*\}').allMatches(entry.value);
        for (final m in braces) {
          expect(tokens, contains(m[0]), reason: '${entry.key}: ${m[0]}');
        }
      }
      expect(labels['week'], allOf(contains('{a}'), contains('{g}')));
      expect(labels['week'], allOf(contains('{s}'), contains('{d}')));
      expect(labels['minutes_ago'], contains('{n}'));
      expect(
        labels['action_line'],
        allOf(contains('{name}'), contains('{action}')),
      );
      expect(labels['days'], contains('412'));
    });
  }

  test('the widget speaks the app language, not English everywhere', () {
    String q(String tag) => widgetLabels(l10nForTag(tag), days: 0)['partner']!;
    expect(q('tr'), 'Sıra sende');
    expect(q('uk'), 'Твоя черга');
    expect(q('pt-BR'), 'Sua vez');
    expect({for (final l in atchaLocales) q(l.code)}.length, greaterThan(5));
  });

  test('no days, no days line (the widget falls back to the week)', () {
    expect(widgetLabels(l10nForTag('de'), days: 0)['days'], '');
  });

  test('labels carry only interface words: no names, answers or messages', () {
    final labels = widgetLabels(l10nForTag('tr'), days: 3);
    expect(labels.keys, isNot(contains('partner_name')));
    expect(labels.values.join(' '), isNot(contains('Hilal')));
  });

  test('daily reminder copy exists in all seven languages', () {
    final bodies = {
      for (final l in atchaLocales) l10nForTag(l.code).localReminderBody,
    };
    expect(bodies.length, atchaLocales.length);
  });

  // What Android shows before the app first fills the widget, and in the
  // widget picker: string resources, one folder per app language.
  test('Android widget resources exist in all seven languages', () {
    const res = 'android/app/src/main/res';
    final names = RegExp(r'<string name="([a-z_]+)">');
    Set<String> keys(String dir) => names
        .allMatches(File('$res/$dir/widget_strings.xml').readAsStringSync())
        .map((m) => m[1]!)
        .toSet();
    final base = keys('values');
    expect(base, contains('widget_description_medium'));
    for (final dir in ['tr', 'es', 'pt-rBR', 'pt', 'de', 'fr', 'uk']) {
      expect(keys('values-$dir'), base, reason: dir);
    }
    for (final layout in ['atcha_widget_small', 'atcha_widget_medium']) {
      final xml = File('$res/layout/$layout.xml').readAsStringSync();
      final texts = RegExp(r'android:text="([^"]*)"').allMatches(xml);
      for (final t in texts) {
        expect(t[1], anyOf('Atcha HS', startsWith('@string/')), reason: layout);
      }
    }
  });
}
