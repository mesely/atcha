// 1.0.7 lock pass: Today's art, language wording and the other final
// refinements, each pinned by a focused check.
import 'dart:convert';
import 'dart:io';

import 'package:atcha/design/art/art.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/today/presentation/widgets/today_progress.dart';
import 'package:atcha/l10n/generated/app_localizations.dart';
import 'package:atcha/l10n/locale_registry.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every content pack in the 1.0.7 catalog (tool/v107/content/src).
const _packs = [
  'aile',
  'anilar',
  'birlikte_yasam',
  'bizim_evde',
  'derin',
  'dugun_nisan',
  'eglenceli',
  'evlilik',
  'flortoz',
  'gelecek',
  'gelenek_degerler',
  'gunluk',
  'iletisim',
  'iyi_haber',
  'kariyer',
  'kayin_aile',
  'kiskanclik',
  'onarim_baglanma',
  'para',
  'para_hayat',
  'romantik',
  'sinirlar',
  'sosyal_hayat',
  'takdir_minnet',
  'uzak_mesafe',
];

void main() {
  group("Today's art", () {
    test('every topic has three different looks, all built in both themes', () {
      for (final pack in _packs) {
        final looks = AtchaArtwork.topicVariants(pack);
        expect(looks, isNotNull, reason: pack);
        expect(looks!.toSet(), hasLength(3), reason: pack);
        for (final a in looks) {
          for (final v in AtchaThemeVariant.values) {
            expect(a.isBuilt(v), isTrue, reason: '$pack: ${a.key} $v');
          }
        }
      }
    });

    test('question, quiz and game from one topic show three images', () {
      for (final pack in _packs) {
        final art = AtchaArtwork.forToday([
          (packId: pack, fallback: AtchaArtwork.dailyQuestion),
          (packId: pack, fallback: AtchaArtwork.gameWhoMore),
          (packId: pack, fallback: AtchaArtwork.gameThisOrThat),
        ]);
        expect(art.nonNulls.toSet(), hasLength(3), reason: pack);
      }
    });

    test('never a repeat, whatever the mix of topics', () {
      for (final a in _packs) {
        for (final b in _packs) {
          for (final c in ['romantik', 'para', 'uzak_mesafe', 'nope']) {
            final art = AtchaArtwork.forToday([
              (packId: a, fallback: AtchaArtwork.dailyQuestion),
              (packId: b, fallback: AtchaArtwork.gameWhoMore),
              (packId: c, fallback: AtchaArtwork.gameThisOrThat),
            ]);
            expect(art.nonNulls.toSet(), hasLength(3), reason: '$a/$b/$c');
          }
        }
      }
    });

    test('deterministic: the same day always gives the same art', () {
      List<AtchaArtwork?> pick() => AtchaArtwork.forToday([
        (packId: 'gunluk', fallback: AtchaArtwork.dailyQuestion),
        (packId: 'gunluk', fallback: AtchaArtwork.gameWhoMore),
        (packId: 'romantik', fallback: AtchaArtwork.gameThisOrThat),
      ]);
      expect(pick(), pick());
    });

    test('the daily question shows its topic, not the generic bubble', () {
      for (final pack in _packs) {
        final art = AtchaArtwork.forToday([
          (packId: pack, fallback: AtchaArtwork.dailyQuestion),
        ]).single;
        expect(art, isNot(AtchaArtwork.dailyQuestion), reason: pack);
        // The question's own screen uses the same first look.
        expect(art, AtchaArtwork.forTopic(pack));
      }
    });
  });

  group('Today pre-completion line', () {
    test('a warm invitation before anything is done, in every language', () {
      const open = [TodayStep.open, TodayStep.open, TodayStep.open];
      for (final l in atchaLocales) {
        final text = todaySummary(open, language: l.code);
        expect(text, isNotNull, reason: l.code);
        expect(text, lookupAppLocalizations(l.locale).todayInviteStart);
      }
      // Without a quiz or a game there are not three things to promise.
      expect(todaySummary(open, complete: false), isNull);
      // Once something is done the line says what is left instead.
      expect(
        todaySummary([TodayStep.both, TodayStep.open, TodayStep.open]),
        isNot(
          lookupAppLocalizations(atchaLocales.first.locale).todayInviteStart,
        ),
      );
    });
  });

  group('language wording', () {
    test('Telefon Varsayılanı, and the platform word in every language', () {
      final expected = {
        'tr': 'Telefon Varsayılanı',
        'en': 'System default',
        'es': 'Predeterminado del sistema',
        'pt-BR': 'Padrão do sistema',
        'de': 'Systemstandard',
        'fr': 'Langue du système par défaut',
        'uk': 'Системна за замовчуванням',
      };
      for (final l in atchaLocales) {
        expect(
          lookupAppLocalizations(l.locale).settingsLanguageSystem,
          expected[l.code],
          reason: l.code,
        );
      }
    });

    test('no supported language is described as partial or coming soon', () {
      final weak = RegExp(
        r'core content|questions on the way|coming soon|temel içerik|'
        r'yeni sorular ekleniyor|contenido básico|conteúdo essencial|'
        r'grundinhalte|contenu de base|базовий вміст',
        caseSensitive: false,
      );
      for (final f in Directory('lib/l10n').listSync().whereType<File>()) {
        if (!f.path.endsWith('.arb')) continue;
        final arb = jsonDecode(f.readAsStringSync()) as Map<String, Object?>;
        for (final e in arb.entries) {
          if (e.value is! String) continue;
          expect(
            weak.hasMatch(e.value! as String),
            isFalse,
            reason: '${f.path}: ${e.key}',
          );
        }
      }
    });
  });
}
