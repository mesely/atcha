import 'package:atcha/features/dates/data/date_ideas_repository.dart';
import 'package:atcha/features/dates/domain/date_idea.dart';
import 'package:atcha/features/duel/duel_data.dart';
import 'package:atcha/features/memories/presentation/memory_suggestions.dart';
import 'package:atcha/features/play/domain/play_catalog.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:atcha/features/settings/domain/helplines.dart';
import 'package:atcha/features/settings/presentation/safety_screen.dart';
import 'package:atcha/features/settings/presentation/widgets/language_tile.dart';
import 'package:atcha/l10n/locale_registry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump.dart';
import '../settings/account_test.dart' show AccountKit;

Map<String, Object?> _match({Map<String, Object?>? i18n}) => {
  'week': '2026-10-12',
  'topic': {
    'id': 'cekici_huy',
    'title': {'tr': 'İlişkide en çekici huy?', 'en': 'The most attractive trait?'},
    'options': ['Güldürmek', 'Dinlemek', 'Sadakat', 'Dürüstlük'],
    'options_i18n': i18n,
  },
  'joined_me': true,
  'joined_partner': true,
};

void main() {
  group('Weekly Duel options per language', () {
    final i18n = {
      'en': ['Making me laugh', 'Listening', 'Loyalty', 'Honesty'],
      'es': ['Que me haga reír', 'Que escuche', 'La lealtad', 'La honestidad'],
      'pt-BR': ['Me fazer rir', 'Saber ouvir', 'Lealdade', 'Honestidade'],
      'uk': ['Вміння розсмішити', 'Вміння слухати', 'Вірність', 'Чесність'],
    };

    test('each partner reads the same bracket in their own language', () {
      final m = DuelMatch.fromJson(_match(i18n: i18n));
      expect(m.optionsIn('tr'), ['Güldürmek', 'Dinlemek', 'Sadakat', 'Dürüstlük']);
      expect(m.optionsIn('es')[2], 'La lealtad');
      expect(m.optionsIn('pt-BR')[1], 'Saber ouvir');
      expect(m.optionsIn('pt')[1], 'Saber ouvir');
      expect(m.optionsIn('uk')[0], 'Вміння розсмішити');
      // Same index, same meaning: picks stay indices across languages.
      for (final l in ['tr', 'en', 'es', 'pt-BR', 'uk']) {
        expect(m.optionsIn(l), hasLength(m.options.length));
      }
    });

    test('a language without a translation falls back to English, never to a mix', () {
      final m = DuelMatch.fromJson(_match(i18n: i18n));
      expect(m.optionsIn('de'), i18n['en']);
      expect(m.optionsIn('fr'), i18n['en']);
    });

    test('Turkish-only topics and old servers keep the Turkish source', () {
      final m = DuelMatch.fromJson(_match());
      expect(m.optionsIn('en'), m.options);
      expect(m.optionsIn('uk'), m.options);
    });

    test('a translation with the wrong number of options is ignored', () {
      final m = DuelMatch.fromJson(_match(i18n: {'es': ['Solo una']}));
      expect(m.optionsIn('es'), m.options);
    });
  });

  group('content fallback', () {
    test('reader language, then English, then Turkish', () {
      expect(resolveContent({'tr': 'a', 'en': 'b', 'uk': 'c'}, 'uk'), 'c');
      expect(resolveContent({'tr': 'a', 'en': 'b'}, 'de'), 'b');
      expect(resolveContent({'tr': 'a'}, 'fr'), 'a');
      expect(resolveContent({'tr': 'a', 'pt-BR': 'p'}, 'pt'), 'p');
    });
  });

  group('two partners, two languages, one activity', () {
    // The row get_session returns to both phones of a tr + en couple.
    final row = <String, Object?>{
      'id': 'item-1',
      'activity_id': 'act-1',
      'format': 'choice',
      'mode': 'match',
      'question_id': 'q_hafta_sonu',
      'prompt': {
        'tr': 'Hafta sonu için ideal sabah?',
        'en': 'The ideal weekend morning?',
      },
      'options': [
        {'id': 'o1', 'label': {'tr': 'Uzun kahvaltı', 'en': 'A long breakfast'}},
        {'id': 'o2', 'label': {'tr': 'Erken yürüyüş', 'en': 'An early walk'}},
      ],
    };

    test('both read the same item in their own language', () {
      final a = ActivityItem.fromJson(row);
      final b = ActivityItem.fromJson(Map.of(row));
      expect(a.id, b.id);
      expect(a.activityId, b.activityId);
      expect(a.questionId, b.questionId);
      expect(a.prompt.resolve('tr'), 'Hafta sonu için ideal sabah?');
      expect(b.prompt.resolve('en'), 'The ideal weekend morning?');
      // A Ukrainian third reader without a uk text gets English, not Turkish.
      expect(a.prompt.resolve('uk'), 'The ideal weekend morning?');
      expect(a.options.map((o) => o.id), b.options.map((o) => o.id));
    });

    test('answers are option ids, so a Turkish and an English pick compare', () {
      final a = ActivityItem.fromJson(row);
      final picks = [
        AnswerValue.fromJson({'choice': a.options[0].id}),
        AnswerValue.fromJson({'choice': 'o1'}),
      ];
      expect(picks[0], picks[1]);
      expect(picks[0]!.toJson(), {'choice': 'o1'});
      expect(a.option('o1')!.label.resolve('tr'), 'Uzun kahvaltı');
      expect(a.option('o1')!.label.resolve('en'), 'A long breakfast');
    });

    test('written answers stay exactly as written', () {
      const typed = 'Pazar sabahı simit + çay ☕️ — no translation';
      final v = AnswerValue.fromJson({'text': typed})! as TextAnswer;
      expect(v.text, typed);
      expect(v.toJson(), {'text': typed});
    });
  });

  group('language picker', () {
    test('only Ukrainian carries a flag, and only in the picker', () {
      for (final l in atchaLocales) {
        final name = pickerLanguageName(l);
        if (l.locale.languageCode == 'uk') {
          expect(name, '🇺🇦 Українська');
        } else {
          expect(name, l.nativeName);
          expect(name.runes.any((r) => r >= 0x1F1E6 && r <= 0x1F1FF), isFalse);
        }
        // The registry name used by settings summaries stays plain.
        expect(l.nativeName.runes.any((r) => r >= 0x1F1E6 && r <= 0x1F1FF), isFalse);
      }
    });
  });

  group('date ideas by language', () {
    test('global ideas are for everyone; culture-bound ones for their readers', () {
      expect(dateIdeaFits(null, 'es'), isTrue);
      expect(dateIdeaFits(const [], 'uk'), isTrue);
      expect(dateIdeaFits(const ['tr'], 'tr'), isTrue);
      expect(dateIdeaFits(const ['tr'], 'en'), isFalse);
      expect(dateIdeaFits(const ['pt-BR'], 'pt-BR'), isTrue);
      expect(dateIdeaFits(const ['pt-BR'], 'pt'), isTrue);
    });

    test('a title override keeps the catalog translations of other languages', () {
      final t = dateIdeaDisplayTitle(
        'di_iki_masalci',
        const LocalizedText({'tr': 'eski', 'en': 'old', 'es': 'Un cuento para dos'}),
      );
      expect(t.resolve('tr'), 'Birlikte kısa bir hikâye yazın');
      expect(t.resolve('en'), 'Write a short story together');
      expect(t.resolve('es'), 'Un cuento para dos');
    });
  });

  group('no Turkish leaks into other languages', () {
    const turkish = ['ı', 'ğ', 'ş', 'İ', 'Ş', 'Ğ'];
    bool looksTurkish(String s) => turkish.any(s.contains);

    test('memory suggestions speak the reader language', () {
      final now = DateTime(2026, 10, 13, 9);
      for (final lang in ['en', 'es', 'pt-BR', 'de', 'fr', 'uk']) {
        for (var h = 0; h < 12; h++) {
          final s = memorySuggestion(lang, now.add(Duration(hours: h)));
          expect(looksTurkish(s), isFalse, reason: '$lang: $s');
        }
      }
      expect(memorySuggestion('tr', now), startsWith('Belki'));
    });

    test('the self-answer quiz family is titled in every language', () {
      final f = GameFamily.fromJson(const {
        'id': 'predict',
        'mode': 'predict',
        'title': {'tr': 'Tahmin Et'},
        'packs': <Object?>[],
      });
      for (final lang in ['en', 'es', 'pt-BR', 'de', 'fr', 'uk']) {
        expect(looksTurkish(f.title.resolve(lang)), isFalse, reason: lang);
        expect(looksTurkish(f.subtitle.resolve(lang)), isFalse, reason: lang);
      }
    });
  });

  group('safety lines follow the phone region', () {
    test('Turkey keeps 112, ALO 183 and KADES', () {
      final tr = helplinesFor('TR', 'tr');
      expect(tr.map((l) => l.name), ['112', 'ALO 183', 'KADES']);
      // A Turkish phone without a region is taken to be in Turkey, as before.
      expect(helplinesFor(null, 'tr'), same(tr));
    });

    test('no one outside Turkey is shown Turkish lines', () {
      for (final c in helplinesByCountry.keys.where((c) => c != 'TR')) {
        for (final lang in ['tr', 'en', 'de', 'uk']) {
          final names = helplinesFor(c, lang).map((l) => l.name);
          expect(names, isNot(contains('ALO 183')), reason: c);
          expect(names, isNot(contains('KADES')), reason: c);
        }
      }
      // A Turkish speaker living in Germany sees German lines.
      expect(helplinesFor('DE', 'tr').map((l) => l.number), ['112', '110', '116016']);
    });

    test('an unknown region gets guidance, never a guessed number', () {
      expect(helplinesFor('JP', 'en'), isEmpty);
      expect(helplinesFor(null, 'en'), isEmpty);
      expect(helplinesFor(null, 'uk'), isEmpty);
    });

    test('every listed number is digits only', () {
      for (final lines in helplinesByCountry.values) {
        for (final l in lines) {
          if (l.number != null) expect(l.number, matches(RegExp(r'^\d{2,12}$')));
        }
      }
    });

    Future<void> pumpSafety(WidgetTester tester, String? region, Locale locale) async {
      final previous = SafetyScreen.region;
      SafetyScreen.region = () => region;
      addTearDown(() => SafetyScreen.region = previous);
      final kit = AccountKit();
      await pumpScreen(
        tester,
        ProviderScope(overrides: await kit.overrides(), child: const SafetyScreen()),
        device: AtchaDevice.standard.withHeight(2000),
        locale: locale,
      );
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    testWidgets('a Ukrainian phone in Ukraine sees Ukrainian lines', (tester) async {
      await pumpSafety(tester, 'UA', const Locale('uk'));
      expect(find.text('112 Екстрена допомога'), findsOneWidget);
      expect(find.text('102 Поліція'), findsOneWidget);
      expect(find.text('Національна гаряча лінія'), findsOneWidget);
      expect(find.textContaining('KADES'), findsNothing);
      expect(find.textContaining('183'), findsNothing);
    });

    testWidgets('an English phone with an unknown region gets general guidance', (tester) async {
      await pumpSafety(tester, 'JP', const Locale('en'));
      expect(find.text('Your local emergency number'), findsOneWidget);
      expect(find.textContaining('KADES'), findsNothing);
      expect(find.byKey(const ValueKey('helpline-112')), findsNothing);
    });

    testWidgets('a Turkish phone in Turkey is unchanged', (tester) async {
      await pumpSafety(tester, 'TR', const Locale('tr'));
      expect(find.text('112 Acil Çağrı'), findsOneWidget);
      expect(find.text('ALO 183'), findsOneWidget);
      expect(find.text('KADES'), findsOneWidget);
    });
  });
}
